import '../../../../core/models/pb_model.dart';

class PartnerMemberModel extends PbModel {
  final String partnerId;
  final String userId;
  final String memberRole;

  const PartnerMemberModel({
    required super.id,
    super.created,
    super.updated,
    required this.partnerId,
    required this.userId,
    required this.memberRole,
  });

  factory PartnerMemberModel.fromJson(Map<String, dynamic> json) {
    return PartnerMemberModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      partnerId: PbModel.stringValue(json, 'partner_id'),
      userId: PbModel.stringValue(json, 'user_id'),
      memberRole: PbModel.stringValue(json, 'member_role'),
    );
  }
}