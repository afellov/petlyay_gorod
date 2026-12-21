// Discount lifecycle routes: /api/gulyai/discounts/{save,submit,moderate}

routerAdd("POST", "/api/gulyai/discounts/save", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const user = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};
  const partnerId = String(body.partner_id || "").trim();
  const discountId = String(body.id || "").trim();
  const proposedPrice = Number(body.partner_proposed_price);

  if (!partnerId || !isFinite(proposedPrice) || proposedPrice <= 0) {
    throw new BadRequestError("Укажите партнёра и положительную желаемую цену.");
  }
  const member = h.findPartnerMembership(e.app, user.id, partnerId, ["owner", "manager"]);
  if (!member && user.getString("role") !== "admin") {
    throw new ForbiddenError("Нет прав на управление скидками этой компании.");
  }

  let savedId = "";
  e.app.runInTransaction((txApp) => {
    const rec = discountId
      ? txApp.findRecordById("discounts", discountId)
      : new Record(txApp.findCollectionByNameOrId("discounts"));
    if (discountId && rec.getString("partner_id") !== partnerId) {
      throw new ForbiddenError("Скидка принадлежит другому партнёру.");
    }
    const prevStatus = rec.getString("status");
    rec.set("partner_id", partnerId);
    rec.set("title", String(body.title || "").trim());
    rec.set("description", String(body.description || "").trim());
    rec.set("discount_terms", String(body.discount_terms || "").trim());
    rec.set("partner_proposed_price", Math.round(proposedPrice));
    rec.set("status", "draft");
    if (body.expires_at !== undefined) rec.set("expires_at", String(body.expires_at || ""));
    txApp.save(rec);

    // If a published discount is edited, expire its active QR codes immediately.
    if (prevStatus === "published") {
      const activeQrs = txApp.findRecordsByFilter(
        "discount_redemptions",
        "discount_id = {:did} && status = 'active'",
        "",
        500,
        0,
        { did: rec.id }
      );
      for (const qr of activeQrs) {
        qr.set("status", "expired");
        txApp.save(qr);
      }
    }
    savedId = rec.id;
  });

  return e.json(200, { id: savedId, status: "draft" });
});

routerAdd("POST", "/api/gulyai/discounts/submit", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const user = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};
  const discountId = String(body.id || "").trim();
  const rec = e.app.findRecordById("discounts", discountId);
  const member = h.findPartnerMembership(e.app, user.id, rec.getString("partner_id"), ["owner", "manager"]);
  if (!member && user.getString("role") !== "admin") {
    throw new ForbiddenError("Нет прав на отправку заявки.");
  }
  const st = rec.getString("status");
  if (st !== "draft" && st !== "rejected") {
    throw new BadRequestError("Отправить на модерацию можно только draft или rejected.");
  }
  rec.set("status", "pending_moderation");
  e.app.save(rec);
  return e.json(200, { id: rec.id, status: "pending_moderation" });
});

routerAdd("POST", "/api/gulyai/discounts/moderate", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const admin = h.requireAdmin(e);
  const body = e.requestInfo().body || {};
  const discountId = String(body.id || "").trim();
  const action = String(body.action || "");
  const comment = String(body.comment || "").trim();
  const finalPrice = Number(body.final_price_coins);

  if (["approved", "rejected", "archived"].indexOf(action) === -1) {
    throw new BadRequestError("action должен быть approved, rejected или archived.");
  }

  let newStatus = "";
  e.app.runInTransaction((txApp) => {
    const rec = txApp.findRecordById("discounts", discountId);
    if (action === "approved") {
      if (!isFinite(finalPrice) || finalPrice <= 0) {
        throw new BadRequestError("Для публикации укажите положительную final_price_coins.");
      }
      rec.set("final_price_coins", Math.round(finalPrice));
      rec.set("status", "published");
      newStatus = "published";
    } else if (action === "rejected") {
      rec.set("status", "rejected");
      newStatus = "rejected";
    } else {
      rec.set("status", "archived");
      newStatus = "archived";
    }
    rec.set("moderation_comment", comment);
    txApp.save(rec);

    const log = new Record(txApp.findCollectionByNameOrId("moderation_logs"));
    log.set("moderator_id", admin.id);
    log.set("entity_type", "discount");
    log.set("entity_id", rec.id);
    log.set("action", action);
    log.set("comment", comment);
    txApp.save(log);
  });

  return e.json(200, { id: discountId, status: newStatus });
});
