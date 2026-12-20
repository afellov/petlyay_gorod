/// Custom server POST routes exposed by `pb_hooks/*.pb.js`.
abstract final class GulyaiEndpoints {
  static const _prefix = '/api/gulyai';

  // Auth
  static const authCode = '$_prefix/auth/code';
  static const authConfirmCode = '$_prefix/auth/confirm-code';
  static const authRegister = '$_prefix/auth/register';
  static const authReset = '$_prefix/auth/reset';

  // Profile
  static const profileUpdate = '$_prefix/profile/update';
  static const profilePassword = '$_prefix/profile/password';

  // Progress & GPS
  static const progressStart = '$_prefix/progress/start';
  static const progressCheckIn = '$_prefix/progress/check-in';

  // Discounts
  static const discountsSave = '$_prefix/discounts/save';
  static const discountsSubmit = '$_prefix/discounts/submit';
  static const discountsModerate = '$_prefix/discounts/moderate';

  // QR
  static const qrIssue = '$_prefix/qr/issue';
  static const qrRedeem = '$_prefix/qr/redeem';

  // Admin
  static const adminBalanceAdjust = '$_prefix/admin/balance-adjust';
  static const adminUsersBlock = '$_prefix/admin/users/block';
}
