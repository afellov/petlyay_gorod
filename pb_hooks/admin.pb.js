// Admin economy & moderation routes: /api/gulyai/admin/{balance-adjust,users/block}

routerAdd("POST", "/api/gulyai/admin/balance-adjust", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const admin = h.requireAdmin(e);
  const body = e.requestInfo().body || {};
  const targetUserId = String(body.user_id || "").trim();
  const amount = Math.round(Number(body.amount));
  const reason = String(body.reason || "").trim();
  const operationKey = String(body.operation_key || "").trim();

  if (!targetUserId || !isFinite(amount) || amount === 0 || !reason || !operationKey) {
    throw new BadRequestError("Обязательны user_id, ненулевой amount, reason и operation_key.");
  }

  let result = {};
  e.app.runInTransaction((txApp) => {
    const dup = txApp.findRecordsByFilter(
      "transactions",
      "operation_key = {:key}",
      "",
      1,
      0,
      { key: operationKey }
    );
    if (dup.length > 0) {
      const prev = dup[0];
      if (prev.getString("user_id") === targetUserId && Number(prev.get("amount")) === amount) {
        result = { idempotent: true, transaction_id: prev.id, amount };
        return;
      }
      throw new BadRequestError("operation_key уже использован с другими параметрами.");
    }

    const player = txApp.findRecordById("users", targetUserId);
    const nextBalance = (Number(player.get("balance")) || 0) + amount;
    if (nextBalance < 0) {
      throw new BadRequestError("Баланс не может стать отрицательным.");
    }

    const tx = new Record(txApp.findCollectionByNameOrId("transactions"));
    tx.set("user_id", targetUserId);
    tx.set("amount", amount);
    tx.set("type", "admin_adjust");
    tx.set("actor_id", admin.id);
    tx.set("reason", reason);
    tx.set("operation_key", operationKey);
    txApp.save(tx);

    player.set("balance", nextBalance);
    txApp.save(player);
    result = { idempotent: false, transaction_id: tx.id, balance: nextBalance };
  });

  return e.json(200, result);
});

routerAdd("POST", "/api/gulyai/admin/users/block", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const admin = h.requireAdmin(e);
  const body = e.requestInfo().body || {};
  const targetUserId = String(body.user_id || "").trim();
  const isBlocked = Boolean(body.is_blocked);
  const comment = String(body.comment || "").trim();
  if (!targetUserId) throw new BadRequestError("Укажите user_id.");

  e.app.runInTransaction((txApp) => {
    const target = txApp.findRecordById("users", targetUserId);
    target.set("is_blocked", isBlocked);
    target.refreshTokenKey();
    txApp.save(target);

    const log = new Record(txApp.findCollectionByNameOrId("moderation_logs"));
    log.set("moderator_id", admin.id);
    log.set("entity_type", "user");
    log.set("entity_id", targetUserId);
    log.set("action", isBlocked ? "blocked" : "unblocked");
    log.set("comment", comment);
    txApp.save(log);
  });

  return e.json(200, { user_id: targetUserId, is_blocked: isBlocked });
});
