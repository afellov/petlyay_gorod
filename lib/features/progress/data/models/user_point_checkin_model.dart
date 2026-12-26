import '../../../../core/models/pb_model.dart';

class UserPointCheckinModel extends PbModel {
  final String progressId;
  final String pointId;
  final DateTime checkedInAt;

  const UserPointCheckinModel({
    required super.id,
    super.created,
    super.updated,
    required this.progressId,
    required this.pointId,
    required this.checkedInAt,
  });

  factory UserPointCheckinModel.fromJson(Map<String, dynamic> json) {
    return UserPointCheckinModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      progressId: PbModel.stringValue(json, 'progress_id'),
      pointId: PbModel.stringValue(json, 'point_id'),
      checkedInAt:
          PbModel.dateValue(json, 'checked_in_at') ?? DateTime.now(),
    );
  }
}