// Profile routes: /api/gulyai/profile/{update,password}

routerAdd("POST", "/api/gulyai/profile/update", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const user = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};

  if (body.nickname !== undefined) {
    const nick = String(body.nickname || "").trim();
    if (!nick) throw new BadRequestError("Имя не может быть пустым.");
    user.set("nickname", nick);
  }
  if (body.avatar_id !== undefined) {
    const avatarId = String(body.avatar_id || "").trim();
    if (avatarId) {
      const avatar = e.app.findRecordById("avatars", avatarId);
      if (!avatar.getBool("is_active")) {
        throw new BadRequestError("Выбранная аватарка недоступна.");
      }
    }
    user.set("avatar_id", avatarId);
  }
  if (body.theme !== undefined) {
    const theme = String(body.theme || "");
    if (theme !== "light" && theme !== "dark") {
      throw new BadRequestError("Тема должна быть light или dark.");
    }
    user.set("theme", theme);
  }

  e.app.save(user);
  return e.json(200, {
    id: user.id,
    nickname: user.getString("nickname"),
    avatar_id: user.getString("avatar_id"),
    theme: user.getString("theme"),
  });
});

routerAdd("POST", "/api/gulyai/profile/password", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const user = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};
  const oldPassword = String(body.old_password || "");
  const newPassword = String(body.new_password || "");

  if (!user.validatePassword(oldPassword)) {
    throw new BadRequestError("Текущий пароль указан неверно.");
  }
  if (!h.isValidPassword(newPassword)) {
    throw new BadRequestError("Новый пароль должен быть не короче 8 символов и содержать буквы и цифры.");
  }

  user.set("password", newPassword);
  user.set("passwordConfirm", newPassword);
  user.refreshTokenKey();
  e.app.save(user);
  return e.json(200, { ok: true });
});
