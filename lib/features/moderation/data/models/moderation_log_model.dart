import '../../../../core/models/pb_model.dart';

class ModerationLogModel extends PbModel {
  final String moderatorId;
  final String entityType;
  final String entityId;
  final String action;
  final String? comment;

  const ModerationLogModel({
    required super.id,
    super.created,
    super.updated,
    required this.moderatorId,
    required this.entityType,
    required this.entityId,
    required this.action,
    this.comment,
  });

  factory ModerationLogModel.fromJson(Map<String, dynamic> json) {
    return ModerationLogModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      moderatorId: PbModel.stringValue(json, 'moderator_id'),
      entityType: PbModel.stringValue(json, 'entity_type'),
      entityId: PbModel.stringValue(json, 'entity_id'),
      action: PbModel.stringValue(json, 'action'),
      comment: PbModel.nullableString(json, 'comment'),
    );
  }
}