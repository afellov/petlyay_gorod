import '../../../../core/models/pb_model.dart';

class VerificationCodeModel extends PbModel {
  final String contact;
  final String? userId;
  final String type;
  final DateTime? expiresAt;
  final DateTime? verifiedAt;
  final bool? isUsed;
  final int? attempts;

  const VerificationCodeModel({
    required super.id,
    super.created,
    super.updated,
    required this.contact,
    this.userId,
    required this.type,
    this.expiresAt,
    this.verifiedAt,
    this.isUsed,
    this.attempts,
  });

  factory VerificationCodeModel.fromJson(Map<String, dynamic> json) {
    return VerificationCodeModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      contact: PbModel.stringValue(json, 'contact'),
      userId: PbModel.nullableString(json, 'user_id'),
      type: PbModel.stringValue(json, 'type'),
      expiresAt: PbModel.dateValue(json, 'expires_at'),
      verifiedAt: PbModel.dateValue(json, 'verified_at'),
      isUsed: PbModel.nullableBool(json, 'is_used'),
      attempts: PbModel.nullableInt(json, 'attempts'),
    );
  }
}