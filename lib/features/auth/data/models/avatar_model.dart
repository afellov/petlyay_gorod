import '../../../../core/models/pb_model.dart';

class AvatarModel extends PbModel {
  final String image;
  final bool? isActive;

  const AvatarModel({
    required super.id,
    super.created,
    super.updated,
    required this.image,
    this.isActive,
  });

  factory AvatarModel.fromJson(Map<String, dynamic> json) {
    return AvatarModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      image: PbModel.stringValue(json, 'image'),
      isActive: PbModel.nullableBool(json, 'is_active'),
    );
  }
}