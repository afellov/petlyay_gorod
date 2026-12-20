// Shared helpers for /api/gulyai/* PocketBase 0.43.3 hooks.

function requireActiveAuth(e) {
  if (!e.auth) {
    throw new UnauthorizedError("Требуется авторизация.");
  }
  const freshUser = e.app.findRecordById("users", e.auth.id);
  if (freshUser.getBool("is_blocked")) {
    throw new ForbiddenError("Аккаунт заблокирован.");
  }
  return freshUser;
}

function requireAdmin(e) {
  const user = requireActiveAuth(e);
  if (user.getString("role") !== "admin") {
    throw new ForbiddenError("Доступ только для администратора.");
  }
  return user;
}

function findPartnerMembership(app, userId, partnerId, allowedRoles) {
  const records = app.findRecordsByFilter(
    "partner_members",
    "user_id = {:uid} && partner_id = {:pid}",
    "",
    1,
    0,
    { uid: userId, pid: partnerId }
  );
  if (records.length === 0) return null;
  const member = records[0];
  if (allowedRoles && allowedRoles.indexOf(member.getString("member_role")) === -1) {
    return null;
  }
  return member;
}

function isPartnerActive(app, partnerId) {
  if (!partnerId) return true;
  const partner = app.findRecordById("partners", partnerId);
  return partner.getString("status") === "active";
}

function distanceMeters(lat1, lon1, lat2, lon2) {
  const rad = (v) => (v * Math.PI) / 180;
  const dLat = rad(lat2 - lat1);
  const dLon = rad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(rad(lat1)) * Math.cos(rad(lat2)) * Math.sin(dLon / 2) * Math.sin(dLon / 2);
  return 6371000 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function normalizeContact(raw) {
  const val = String(raw || "").trim();
  if (!val) return "";
  if (val.indexOf("@") !== -1) return val.toLowerCase();
  const digits = val.replace(/[^\d+]/g, "");
  if (digits.startsWith("8") && digits.length === 11) {
    return "+7" + digits.slice(1);
  }
  if (!digits.startsWith("+") && digits.length === 11) {
    return "+" + digits;
  }
  return digits;
}

function isValidPassword(password) {
  const pw = String(password || "");
  if (pw.length < 8) return false;
  return /[A-Za-zА-Яа-я]/.test(pw) && /\d/.test(pw);
}

function isValidCoords(lat, lng) {
  return (
    isFinite(lat) &&
    isFinite(lng) &&
    lat >= -90 &&
    lat <= 90 &&
    lng >= -180 &&
    lng <= 180
  );
}

function nowUtcIso() {
  return new Date().toISOString();
}

function sha256Hex(value) {
  return $security.sha256(String(value));
}

function randomToken(length) {
  return $security.randomString(length || 32);
}

module.exports = {
  requireActiveAuth,
  requireAdmin,
  findPartnerMembership,
  isPartnerActive,
  distanceMeters,
  normalizeContact,
  isValidPassword,
  isValidCoords,
  nowUtcIso,
  sha256Hex,
  randomToken,
};
