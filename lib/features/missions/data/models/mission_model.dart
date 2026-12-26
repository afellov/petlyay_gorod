import '../../../../core/models/pb_model.dart';

class MissionModel extends PbModel {
  final String? partnerId;
  final String? locationId;
  final String title;
  final String description;
  final String? cover;
  final int? rewardCoins;
  final double? lat;
  final double? lng;
  final int radiusM;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String status;
  final bool? isFeatured;

  const MissionModel({
    required super.id,
    super.created,
    super.updated,
    this.partnerId,
    this.locationId,
    required this.title,
    required this.description,
    this.cover,
    this.rewardCoins,
    this.lat,
    this.lng,
    required this.radiusM,
    this.startsAt,
    this.endsAt,
    required this.status,
    this.isFeatured,
  });

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    return MissionModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      partnerId: PbModel.nullableString(json, 'partner_id'),
      locationId: PbModel.nullableString(json, 'location_id'),
      title: PbModel.stringValue(json, 'title'),
      description: PbModel.stringValue(json, 'description'),
      cover: PbModel.nullableString(json, 'cover'),
      rewardCoins: PbModel.nullableInt(json, 'reward_coins'),
      lat: PbModel.nullableDouble(json, 'lat'),
      lng: PbModel.nullableDouble(json, 'lng'),
      radiusM: PbModel.nullableInt(json, 'radius_m') ?? 0,
      startsAt: PbModel.dateValue(json, 'starts_at'),
      endsAt: PbModel.dateValue(json, 'ends_at'),
      status: PbModel.stringValue(json, 'status'),
      isFeatured: PbModel.nullableBool(json, 'is_featured'),
    );
  }
}