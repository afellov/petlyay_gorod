// QR issuance & atomic cashier redemption: /api/gulyai/qr/{issue,redeem}

routerAdd("POST", "/api/gulyai/qr/issue", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const user = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};
  const discountId = String(body.discount_id || "").trim();
  if (!discountId) throw new BadRequestError("Укажите discount_id.");

  const rawToken = h.randomToken(32);
  const expiresAt = new Date(Date.now() + 120 * 1000).toISOString();
  let priceCoins = 0;

  e.app.runInTransaction((txApp) => {
    const freshUser = txApp.findRecordById("users", user.id);
    const discount = txApp.findRecordById("discounts", discountId);
    if (discount.getString("status") !== "published") {
      throw new BadRequestError("Скидка не опубликована.");
    }
    const partnerId = discount.getString("partner_id");
    if (!h.isPartnerActive(txApp, partnerId)) {
      throw new BadRequestError("Партнёр временно недоступен.");
    }
    const expStr = discount.getString("expires_at");
    if (expStr && Date.parse(expStr) <= Date.now()) {
      throw new BadRequestError("Срок действия скидки истёк.");
    }
    priceCoins = Number(discount.get("final_price_coins")) || 0;
    if (priceCoins <= 0) {
      throw new BadRequestError("Цена скидки не утверждена.");
    }
    if ((Number(freshUser.get("balance")) || 0) < priceCoins) {
      throw new BadRequestError("Недостаточно баллов.");
    }

    const oldActive = txApp.findRecordsByFilter(
      "discount_redemptions",
      "user_id = {:uid} && discount_id = {:did} && status = 'active'",
      "",
      20,
      0,
      { uid: user.id, did: discountId }
    );
    for (const old of oldActive) {
      old.set("status", "expired");
      txApp.save(old);
    }

    const rec = new Record(txApp.findCollectionByNameOrId("discount_redemptions"));
    rec.set("user_id", user.id);
    rec.set("discount_id", discountId);
    rec.set("partner_id", partnerId);
    rec.set("price_coins", priceCoins);
    rec.set("points_spent", 0);
    rec.set("qr_token_hash", h.sha256Hex(rawToken));
    rec.set("status", "active");
    rec.set("expires_at", expiresAt);
    txApp.save(rec);
  });

  return e.json(200, { qr_token: rawToken, price_coins: priceCoins, expires_at: expiresAt });
});

routerAdd("POST", "/api/gulyai/qr/redeem", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const cashier = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};
  const qrToken = String(body.qr_token || "").trim();
  const locationId = String(body.location_id || "").trim();
  if (!qrToken) throw new BadRequestError("Передайте qr_token.");

  let result = {};
  e.app.runInTransaction((txApp) => {
    const hash = h.sha256Hex(qrToken);
    const list = txApp.findRecordsByFilter(
      "discount_redemptions",
      "qr_token_hash = {:hash}",
      "",
      1,
      0,
      { hash }
    );
    if (list.length === 0) throw new BadRequestError("QR-код не найден.");

    const redemption = list[0];
    const partnerId = redemption.getString("partner_id");
    const membership = h.findPartnerMembership(txApp, cashier.id, partnerId, ["cashier", "owner", "manager"]);
    if (!membership || !h.isPartnerActive(txApp, partnerId)) {
      throw new ForbiddenError("Недостаточно прав для погашения QR этой компании.");
    }
    if (locationId) {
      const loc = txApp.findRecordById("partner_locations", locationId);
      if (loc.getString("partner_id") !== partnerId || !loc.getBool("is_active")) {
        throw new BadRequestError("Филиал не принадлежит этой компании или неактивен.");
      }
    }
    if (redemption.getString("status") !== "active") {
      throw new BadRequestError("QR-код уже использован или истёк.");
    }
    if (Date.parse(redemption.getString("expires_at")) <= Date.now()) {
      redemption.set("status", "expired");
      txApp.save(redemption);
      throw new BadRequestError("Срок действия QR-кода истёк.");
    }

    const discount = txApp.findRecordById("discounts", redemption.getString("discount_id"));
    if (discount.getString("status") !== "published") {
      throw new BadRequestError("Скидка больше не активна.");
    }
    const priceCoins = Number(redemption.get("price_coins")) || 0;
    if ((Number(discount.get("final_price_coins")) || 0) !== priceCoins) {
      throw new BadRequestError("Цена скидки изменилась. Выпустите новый QR-код.");
    }

    const player = txApp.findRecordById("users", redemption.getString("user_id"));
    if (player.getBool("is_blocked")) {
      throw new ForbiddenError("Аккаунт игрока заблокирован.");
    }
    const currentBalance = Number(player.get("balance")) || 0;
    if (currentBalance < priceCoins) {
      throw new BadRequestError("У игрока недостаточно баллов.");
    }

    redemption.set("status", "redeemed");
    redemption.set("scanned_by_user_id", cashier.id);
    if (locationId) redemption.set("location_id", locationId);
    redemption.set("points_spent", priceCoins);
    redemption.set("redeemed_at", h.nowUtcIso());
    txApp.save(redemption);

    const tx = new Record(txApp.findCollectionByNameOrId("transactions"));
    tx.set("user_id", player.id);
    tx.set("amount", -priceCoins);
    tx.set("type", "discount_redemption");
    tx.set("redemption_id", redemption.id);
    tx.set("actor_id", cashier.id);
    tx.set("reason", "Погашение скидки по QR");
    txApp.save(tx);

    player.set("balance", currentBalance - priceCoins);
    txApp.save(player);

    result = {
      redemption_id: redemption.id,
      discount_id: discount.id,
      points_spent: priceCoins,
      remaining_balance: currentBalance - priceCoins,
    };
  });

  return e.json(200, result);
});
