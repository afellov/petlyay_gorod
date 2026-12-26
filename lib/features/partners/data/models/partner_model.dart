import '../../../../core/models/pb_model.dart';

class PartnerModel extends PbModel {
  final String name;
  final String description;
  final String? logo;
  final String? cover;
  final String? websiteUrl;
  final String? contactPhone;
  final String? contactEmail;
  final String status;

  const PartnerModel({
    required super.id,
    super.created,
    super.updated,
    required this.name,
    required this.description,
    this.logo,
    this.cover,
    this.websiteUrl,
    this.contactPhone,
    this.contactEmail,
    required this.status,
  });

  factory PartnerModel.fromJson(Map<String, dynamic> json) {
    return PartnerModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      name: PbModel.stringValue(json, 'name'),
      description: PbModel.stringValue(json, 'description'),
      logo: PbModel.nullableString(json, 'logo'),
      cover: PbModel.nullableString(json, 'cover'),
      websiteUrl: PbModel.nullableString(json, 'website_url'),
      contactPhone: PbModel.nullableString(json, 'contact_phone'),
      contactEmail: PbModel.nullableString(json, 'contact_email'),
      status: PbModel.stringValue(json, 'status'),
    );
  }
}