import 'package:pocketbase/pocketbase.dart';
import 'package:walk_city/core/network/gulyai_endpoints.dart';
import 'package:walk_city/core/network/pb_client.dart';

/// Thin typed wrapper around `/api/gulyai/*` server hooks.
class GulyaiApiService {
  GulyaiApiService({PocketBase? client}) : _pb = client ?? PbClient.instance;

  final PocketBase _pb;

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final res = await _pb.send(path, method: 'POST', body: body);
    if (res is Map<String, dynamic>) return res;
    if (res is Map) return Map<String, dynamic>.from(res);
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> requestAuthCode({
    required String contact,
    required String type,
  }) =>
      _post(GulyaiEndpoints.authCode, {'contact': contact, 'type': type});

  Future<Map<String, dynamic>> confirmAuthCode({
    required String contact,
    required String type,
    required String code,
  }) =>
      _post(GulyaiEndpoints.authConfirmCode, {
        'contact': contact,
        'type': type,
        'code': code,
      });

  Future<Map<String, dynamic>> register({
    required String contact,
    required String nickname,
    required String password,
    required String grantToken,
    required String agreementId,
  }) =>
      _post(GulyaiEndpoints.authRegister, {
        'contact': contact,
        'nickname': nickname,
        'password': password,
        'grant_token': grantToken,
        'agreement_id': agreementId,
      });

  Future<Map<String, dynamic>> resetPassword({
    required String contact,
    required String newPassword,
    required String grantToken,
  }) =>
      _post(GulyaiEndpoints.authReset, {
        'contact': contact,
        'new_password': newPassword,
        'grant_token': grantToken,
      });

  Future<Map<String, dynamic>> updateProfile({
    String? nickname,
    String? avatarId,
    String? theme,
  }) =>
      _post(GulyaiEndpoints.profileUpdate, {
        'nickname': ?nickname,
        'avatar_id': ?avatarId,
        'theme': ?theme,
      });

  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) =>
      _post(GulyaiEndpoints.profilePassword, {
        'old_password': oldPassword,
        'new_password': newPassword,
      });

  Future<Map<String, dynamic>> startProgress({
    required String entityType,
    String? routeId,
    String? missionId,
  }) =>
      _post(GulyaiEndpoints.progressStart, {
        'entity_type': entityType,
        'route_id': ?routeId,
        'mission_id': ?missionId,
      });

  Future<Map<String, dynamic>> checkIn({
    required String progressId,
    required double lat,
    required double lng,
  }) =>
      _post(GulyaiEndpoints.progressCheckIn, {
        'progress_id': progressId,
        'lat': lat,
        'lng': lng,
      });

  Future<Map<String, dynamic>> issueQr({required String discountId}) =>
      _post(GulyaiEndpoints.qrIssue, {'discount_id': discountId});

  Future<Map<String, dynamic>> redeemQr({
    required String qrToken,
    String? locationId,
  }) =>
      _post(GulyaiEndpoints.qrRedeem, {
        'qr_token': qrToken,
        'location_id': ?locationId,
      });
}
