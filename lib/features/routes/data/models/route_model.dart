import '../../../../core/models/pb_model.dart';

class RouteModel extends PbModel {
  final String? partnerId;
  final String title;
  final String description;
  final String? cover;
  final int? rewardCoins;
  final int durationMin;
  final double? distanceKm;
  final String status;
  final bool? isFeatured;

  const RouteModel({
    required super.id,
    super.created,
    super.updated,
    this.partnerId,
    required this.title,
    required this.description,
    this.cover,
    this.rewardCoins,
    required this.durationMin,
    this.distanceKm,
    required this.status,
    this.isFeatured,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    return RouteModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      partnerId: PbModel.nullableString(json, 'partner_id'),
      title: PbModel.stringValue(json, 'title'),
      description: PbModel.stringValue(json, 'description'),
      cover: PbModel.nullableString(json, 'cover'),
      rewardCoins: PbModel.nullableInt(json, 'reward_coins'),
      durationMin: PbModel.nullableInt(json, 'duration_min') ?? 0,
      distanceKm: PbModel.nullableDouble(json, 'distance_km'),
      status: PbModel.stringValue(json, 'status'),
      isFeatured: PbModel.nullableBool(json, 'is_featured'),
    );
  }
}