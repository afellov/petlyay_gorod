import '../../../../core/models/pb_model.dart';

class PartnerFileModel extends PbModel {
  final String partnerId;
  final String uploadedBy;
  final String title;
  final String fileType;
  final String file;

  const PartnerFileModel({
    required super.id,
    super.created,
    super.updated,
    required this.partnerId,
    required this.uploadedBy,
    required this.title,
    required this.fileType,
    required this.file,
  });

  factory PartnerFileModel.fromJson(Map<String, dynamic> json) {
    return PartnerFileModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      partnerId: PbModel.stringValue(json, 'partner_id'),
      uploadedBy: PbModel.stringValue(json, 'uploaded_by'),
      title: PbModel.stringValue(json, 'title'),
      fileType: PbModel.stringValue(json, 'file_type'),
      file: PbModel.stringValue(json, 'file'),
    );
  }
}