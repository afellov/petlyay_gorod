
import '../../../../core/models/pb_model.dart';

class UserModel extends PbModel {
  final String login;
  final String email;
  final String nickname;
  final String? phone;
  final String? avatarId;
  final int? balance;
  final String role;
  final String theme;
  final bool? contactVerified;
  final bool? isBlocked;
  final String? agreementId;
  final DateTime? agreementAcceptedAt;

  const UserModel({
    required super.id,
    super.created,
    super.updated,
    required this.login,
    required this.email,
    required this.nickname,
    this.phone,
    this.avatarId,
    this.balance,
    required this.role,
    required this.theme,
    this.contactVerified,
    this.isBlocked,
    this.agreementId,
    this.agreementAcceptedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      login: PbModel.stringValue(json, 'login'),
      email: PbModel.stringValue(json, 'email'),
      nickname: PbModel.stringValue(json, 'nickname'),
      phone: PbModel.nullableString(json, 'phone'),
      avatarId: PbModel.nullableString(json, 'avatar_id'),
      balance: PbModel.nullableInt(json, 'balance'),
      role: PbModel.stringValue(json, 'role'),
      theme: PbModel.stringValue(json, 'theme'),
      contactVerified: PbModel.nullableBool(json, 'contact_verified'),
      isBlocked: PbModel.nullableBool(json, 'is_blocked'),
      agreementId: PbModel.nullableString(json, 'agreement_id'),
      agreementAcceptedAt:
          PbModel.dateValue(json, 'agreement_accepted_at'),
    );
  }
}
