import '../../../../core/models/pb_model.dart';

class PartnerDetailsModel extends PbModel {
  final String partnerId;
  final String legalName;
  final String inn;

  const PartnerDetailsModel({
    required super.id,
    super.created,
    super.updated,
    required this.partnerId,
    required this.legalName,
    required this.inn,
  });

  factory PartnerDetailsModel.fromJson(Map<String, dynamic> json) {
    return PartnerDetailsModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      partnerId: PbModel.stringValue(json, 'partner_id'),
      legalName: PbModel.stringValue(json, 'legal_name'),
      inn: PbModel.stringValue(json, 'inn'),
    );
  }
}