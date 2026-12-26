import '../../../../core/models/pb_model.dart';

class RoutePointModel extends PbModel {
  final String routeId;
  final String? locationId;
  final int orderIndex;
  final String title;
  final String? description;
  final String? image;
  final double? lat;
  final double? lng;
  final int radiusM;

  const RoutePointModel({
    required super.id,
    super.created,
    super.updated,
    required this.routeId,
    this.locationId,
    required this.orderIndex,
    required this.title,
    this.description,
    this.image,
    this.lat,
    this.lng,
    required this.radiusM,
  });

  factory RoutePointModel.fromJson(Map<String, dynamic> json) {
    return RoutePointModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      routeId: PbModel.stringValue(json, 'route_id'),
      locationId: PbModel.nullableString(json, 'location_id'),
      orderIndex: PbModel.nullableInt(json, 'order_index') ?? 0,
      title: PbModel.stringValue(json, 'title'),
      description: PbModel.nullableString(json, 'description'),
      image: PbModel.nullableString(json, 'image'),
      lat: PbModel.nullableDouble(json, 'lat'),
      lng: PbModel.nullableDouble(json, 'lng'),
      radiusM: PbModel.nullableInt(json, 'radius_m') ?? 0,
    );
  }
}