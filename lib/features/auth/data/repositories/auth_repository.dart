import 'dart:io';

import 'package:pocketbase/pocketbase.dart';
import 'package:walk_city/core/network/gulyai_api_service.dart';
import 'package:walk_city/core/network/gulyai_collections.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/features/auth/data/models/user_model.dart';

class AuthCodeResponse {
  const AuthCodeResponse({
    required this.contact,
    required this.resendAfterSec,
    this.devCode,
  });

  final String contact;
  final int resendAfterSec;
  final String? devCode;
}

class AuthRepository {
  AuthRepository({PocketBase? client, GulyaiApiService? api})
    : _pb = client ?? PbClient.instance,
      _api = api ?? GulyaiApiService(client: client ?? PbClient.instance);

  final PocketBase _pb;
  final GulyaiApiService _api;

  /// Matches `pb_hooks/lib/helpers.js` `normalizeContact`.
  static String normalizeIdentity(String value) {
    final identity = value.trim();
    if (identity.isEmpty) return '';
    if (identity.contains('@')) return identity.toLowerCase();
    final digits = identity.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.startsWith('8') && digits.length == 11) {
      return '+7${digits.substring(1)}';
    }
    if (!digits.startsWith('+') && digits.length == 11) {
      return '+$digits';
    }
    return digits;
  }

  Future<String> fetchPublishedAgreementId() async {
    final records = await _pb
        .collection(GulyaiCollections.legalAgreements)
        .getList(page: 1, perPage: 1, filter: 'status = "published"');
    if (records.items.isEmpty) {
      throw StateError(
        'На сервере нет опубликованного пользовательского соглашения.',
      );
    }
    return records.items.first.id;
  }

  Future<AuthCodeResponse> requestAuthCode({
    required String contact,
    required String type,
  }) async {
    final normalized = normalizeIdentity(contact);
    final res = await _api.requestAuthCode(contact: normalized, type: type);
    return AuthCodeResponse(
      contact: res['contact']?.toString() ?? normalized,
      resendAfterSec: (res['resend_after_sec'] as num?)?.toInt() ?? 60,
      devCode: res['dev_code']?.toString(),
    );
  }

  Future<String> confirmAuthCode({
    required String contact,
    required String type,
    required String code,
  }) async {
    final res = await _api.confirmAuthCode(
      contact: normalizeIdentity(contact),
      type: type,
      code: code.trim(),
    );
    final token = res['grant_token']?.toString() ?? '';
    if (token.isEmpty) {
      throw StateError('Сервер не вернул ключ подтверждения.');
    }
    return token;
  }

  Future<UserModel> registerWithCode({
    required String email,
    required String password,
    required String name,
    required String grantToken,
    String? agreementId,
  }) async {
    final identity = normalizeIdentity(email);
    final resolvedAgreementId =
        agreementId ?? await fetchPublishedAgreementId();
    await _api.register(
      contact: identity,
      nickname: name.trim(),
      password: password,
      grantToken: grantToken,
      agreementId: resolvedAgreementId,
    );
    return login(email: identity, password: password);
  }

  /// Convenience fallback for callers without a separate code screen.
  Future<UserModel> register({
    required String email,
    required String password,
    required String name,
    required String grantToken,
  }) => registerWithCode(
    email: email,
    password: password,
    name: name,
    grantToken: grantToken,
  );

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final authData = await _pb
        .collection(GulyaiCollections.users)
        .authWithPassword(normalizeIdentity(email), password);
    return UserModel.fromJson(authData.record.toJson());
  }

  Future<void> resetPasswordWithCode({
    required String contact,
    required String newPassword,
    required String grantToken,
  }) async {
    await _api.resetPassword(
      contact: normalizeIdentity(contact),
      newPassword: newPassword,
      grantToken: grantToken,
    );
  }

  Future<UserModel> updateProfile({
    String? name,
    String? avatarId,
    String? theme,
  }) async {
    final user = _pb.authStore.record;
    if (user == null) throw StateError('Пользователь не авторизован.');
    final res = await _api.updateProfile(
      nickname: name?.trim(),
      avatarId: avatarId,
      theme: theme,
    );
    final refreshed = RecordModel({
      ...user.toJson(),
      if (res['nickname'] != null) 'nickname': res['nickname'],
      if (res['avatar_id'] != null) 'avatar_id': res['avatar_id'],
      if (res['theme'] != null) 'theme': res['theme'],
    });
    _pb.authStore.save(_pb.authStore.token, refreshed);
    return UserModel.fromJson(refreshed.toJson());
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final user = _pb.authStore.record;
    if (user == null) throw StateError('Пользователь не авторизован.');
    await _api.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
    final loginId = user.getStringValue('login').isNotEmpty
        ? user.getStringValue('login')
        : (user.getStringValue('email').isNotEmpty
              ? user.getStringValue('email')
              : user.getStringValue('phone'));
    if (loginId.isNotEmpty) {
      await _pb
          .collection(GulyaiCollections.users)
          .authWithPassword(loginId, newPassword);
    }
  }

  Future<void> uploadAvatar(File imageFile) async {
    throw UnsupportedError(
      'Прямая загрузка файла аватара отключена правилами API 0.43.3. Выберите аватар из коллекции avatars.',
    );
  }

  Future<void> deleteAccount() async {
    await PbClient.clearAuthSession();
  }
}
