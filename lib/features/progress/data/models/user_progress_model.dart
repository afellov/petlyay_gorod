import '../../../../core/models/pb_model.dart';

class UserProgressModel extends PbModel {
  final String userId;
  final String entityType;
  final String? routeId;
  final String? missionId;
  final String status;
  final DateTime startedAt;
  final DateTime? completedAt;

  const UserProgressModel({
    required super.id,
    super.created,
    super.updated,
    required this.userId,
    required this.entityType,
    this.routeId,
    this.missionId,
    required this.status,
    required this.startedAt,
    this.completedAt,
  });

  factory UserProgressModel.fromJson(Map<String, dynamic> json) {
    return UserProgressModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      userId: PbModel.stringValue(json, 'user_id'),
      entityType: PbModel.stringValue(json, 'entity_type'),
      routeId: PbModel.nullableString(json, 'route_id'),
      missionId: PbModel.nullableString(json, 'mission_id'),
      status: PbModel.stringValue(json, 'status'),
      startedAt: PbModel.dateValue(json, 'started_at') ?? DateTime.now(),
      completedAt: PbModel.dateValue(json, 'completed_at'),
    );
  }
}