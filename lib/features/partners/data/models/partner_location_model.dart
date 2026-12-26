import '../../../../core/models/pb_model.dart';

class PartnerLocationModel extends PbModel {
  final String partnerId;
  final String title;
  final String address;
  final double? lat;
  final double? lng;
  final Map<String, dynamic>? workingHours;
  final bool? isActive;

  const PartnerLocationModel({
    required super.id,
    super.created,
    super.updated,
    required this.partnerId,
    required this.title,
    required this.address,
    this.lat,
    this.lng,
    this.workingHours,
    this.isActive,
  });

  factory PartnerLocationModel.fromJson(Map<String, dynamic> json) {
    return PartnerLocationModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      partnerId: PbModel.stringValue(json, 'partner_id'),
      title: PbModel.stringValue(json, 'title'),
      address: PbModel.stringValue(json, 'address'),
      lat: PbModel.nullableDouble(json, 'lat'),
      lng: PbModel.nullableDouble(json, 'lng'),
      workingHours: PbModel.mapValue(json, 'working_hours'),
      isActive: PbModel.nullableBool(json, 'is_active'),
    );
  }
}