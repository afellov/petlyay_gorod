import '../../../../core/models/pb_model.dart';

class LegalAgreementModel extends PbModel {
  final String version;
  final String content;
  final String status;
  final DateTime? publishedAt;

  const LegalAgreementModel({
    required super.id,
    super.created,
    super.updated,
    required this.version,
    required this.content,
    required this.status,
    this.publishedAt,
  });

  factory LegalAgreementModel.fromJson(Map<String, dynamic> json) {
    return LegalAgreementModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      version: PbModel.stringValue(json, 'version'),
      content: PbModel.stringValue(json, 'content'),
      status: PbModel.stringValue(json, 'status'),
      publishedAt: PbModel.dateValue(json, 'published_at'),
    );
  }
}