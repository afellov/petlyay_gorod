// Auth routes: /api/gulyai/auth/{code,confirm-code,register,reset}

routerAdd("POST", "/api/gulyai/auth/code", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const body = e.requestInfo().body || {};
  const contact = h.normalizeContact(body.contact);
  const type = String(body.type || "");
  if (!contact || (type !== "register" && type !== "reset_password")) {
    throw new BadRequestError("Укажите корректный email/телефон и тип кода.");
  }

  const existingUsers = e.app.findRecordsByFilter(
    "users",
    "login = {:login}",
    "",
    1,
    0,
    { login: contact }
  );
  if (type === "reset_password" && existingUsers.length === 0) {
    throw new BadRequestError("Пользователь с таким контактом не найден.");
  }
  if (type === "register" && existingUsers.length > 0) {
    throw new BadRequestError("Пользователь с таким контактом уже существует.");
  }

  const code = String(Math.floor(100000 + Math.random() * 900000));
  const expiresAt = new Date(Date.now() + 10 * 60 * 1000).toISOString();

  e.app.runInTransaction((txApp) => {
    const oldCodes = txApp.findRecordsByFilter(
      "verification_codes",
      "contact = {:contact} && type = {:type} && is_used = false",
      "",
      50,
      0,
      { contact, type }
    );
    for (const rec of oldCodes) {
      rec.set("is_used", true);
      txApp.save(rec);
    }

    const rec = new Record(txApp.findCollectionByNameOrId("verification_codes"));
    rec.set("contact", contact);
    if (existingUsers.length > 0) rec.set("user_id", existingUsers[0].id);
    rec.set("code_hash", h.sha256Hex(`${contact}:${code}`));
    rec.set("type", type);
    rec.set("expires_at", expiresAt);
    rec.set("is_used", false);
    rec.set("attempts", 0);
    txApp.save(rec);
  });

  // Delivery via SMTP/SMS provider should be configured in production.
  const isDevAuth = $os.getenv("GULYAI_DEV_AUTH") === "1";
  if (isDevAuth) {
    console.log(`[gulyai-dev] auth code (${type}) for ${contact}: ${code}`);
  }
  const resp = {
    ok: true,
    contact,
    type,
    expires_at: expiresAt,
    resend_after_sec: 60,
  };
  if (isDevAuth) resp.dev_code = code;
  return e.json(200, resp);
});

routerAdd("POST", "/api/gulyai/auth/confirm-code", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const body = e.requestInfo().body || {};
  const contact = h.normalizeContact(body.contact);
  const type = String(body.type || "");
  const code = String(body.code || "").trim();
  if (!contact || !code || (type !== "register" && type !== "reset_password")) {
    throw new BadRequestError("Неверные параметры подтверждения.");
  }

  let grantToken = "";
  e.app.runInTransaction((txApp) => {
    const list = txApp.findRecordsByFilter(
      "verification_codes",
      "contact = {:contact} && type = {:type} && is_used = false",
      "-created",
      1,
      0,
      { contact, type }
    );
    if (list.length === 0) {
      throw new BadRequestError("Код не найден или уже использован.");
    }
    const rec = list[0];
    if (Date.parse(rec.getString("expires_at")) <= Date.now()) {
      throw new BadRequestError("Срок действия кода истёк.");
    }
    const attempts = Number(rec.get("attempts")) || 0;
    if (attempts >= 5) {
      throw new BadRequestError("Превышен лимит попыток.");
    }
    if (rec.getString("code_hash") !== h.sha256Hex(`${contact}:${code}`)) {
      rec.set("attempts", attempts + 1);
      txApp.save(rec);
      throw new BadRequestError("Неверный код подтверждения.");
    }
    grantToken = h.randomToken(40);
    rec.set("verified_at", h.nowUtcIso());
    rec.set("grant_hash", h.sha256Hex(grantToken));
    txApp.save(rec);
  });

  return e.json(200, { ok: true, grant_token: grantToken });
});

routerAdd("POST", "/api/gulyai/auth/register", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const body = e.requestInfo().body || {};
  const contact = h.normalizeContact(body.contact);
  const password = String(body.password || "");
  const nickname = String(body.nickname || "").trim();
  const grantToken = String(body.grant_token || "");
  const agreementId = String(body.agreement_id || "");

  if (!contact || !nickname || !grantToken || !agreementId) {
    throw new BadRequestError("Заполните все обязательные поля регистрации.");
  }
  if (!h.isValidPassword(password)) {
    throw new BadRequestError("Пароль должен быть не короче 8 символов и содержать буквы и цифры.");
  }

  let createdUserId = "";
  e.app.runInTransaction((txApp) => {
    const grantHash = h.sha256Hex(grantToken);
    const grants = txApp.findRecordsByFilter(
      "verification_codes",
      "contact = {:contact} && type = 'register' && is_used = false && grant_hash = {:gh}",
      "-created",
      1,
      0,
      { contact, gh: grantHash }
    );
    if (grants.length === 0) {
      throw new ForbiddenError("Подтверждение контакта не найдено или уже использовано.");
    }
    const grant = grants[0];
    const agreement = txApp.findRecordById("legal_agreements", agreementId);
    if (agreement.getString("status") !== "published") {
      throw new BadRequestError("Указанная версия соглашения неактуальна.");
    }

    const user = new Record(txApp.findCollectionByNameOrId("users"));
    user.set("login", contact);
    if (contact.indexOf("@") !== -1) {
      user.set("email", contact);
      user.set("verified", true);
    } else {
      user.set("phone", contact);
    }
    user.set("nickname", nickname);
    user.set("password", password);
    user.set("passwordConfirm", password);
    user.set("role", "player");
    user.set("balance", 0);
    user.set("theme", "light");
    user.set("contact_verified", true);
    user.set("is_blocked", false);
    user.set("agreement_id", agreementId);
    user.set("agreement_accepted_at", h.nowUtcIso());
    txApp.save(user);

    grant.set("user_id", user.id);
    grant.set("is_used", true);
    txApp.save(grant);
    createdUserId = user.id;
  });

  return e.json(201, { ok: true, user_id: createdUserId, login: contact });
});

routerAdd("POST", "/api/gulyai/auth/reset", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const body = e.requestInfo().body || {};
  const contact = h.normalizeContact(body.contact);
  const newPassword = String(body.new_password || "");
  const grantToken = String(body.grant_token || "");
  if (!contact || !grantToken || !h.isValidPassword(newPassword)) {
    throw new BadRequestError("Проверьте контакт, код подтверждения и новый пароль (от 8 символов, буквы и цифры).");
  }

  e.app.runInTransaction((txApp) => {
    const grantHash = h.sha256Hex(grantToken);
    const grants = txApp.findRecordsByFilter(
      "verification_codes",
      "contact = {:contact} && type = 'reset_password' && is_used = false && grant_hash = {:gh}",
      "-created",
      1,
      0,
      { contact, gh: grantHash }
    );
    if (grants.length === 0) {
      throw new ForbiddenError("Подтверждение сброса недействительно.");
    }
    const grant = grants[0];
    const user = txApp.findRecordById("users", grant.getString("user_id"));
    user.set("password", newPassword);
    user.set("passwordConfirm", newPassword);
    user.refreshTokenKey();
    txApp.save(user);

    grant.set("is_used", true);
    txApp.save(grant);
  });

  return e.json(200, { ok: true });
});
