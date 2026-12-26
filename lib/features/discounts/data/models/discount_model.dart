import '../../../../core/models/pb_model.dart';

class DiscountModel extends PbModel {
  final String partnerId;
  final String title;
  final String description;
  final String discountTerms;
  final String? image;
  final int? finalPriceCoins;
  final DateTime? expiresAt;
  final String status;

  const DiscountModel({
    required super.id,
    super.created,
    super.updated,
    required this.partnerId,
    required this.title,
    required this.description,
    required this.discountTerms,
    this.image,
    this.finalPriceCoins,
    this.expiresAt,
    required this.status,
  });

  factory DiscountModel.fromJson(Map<String, dynamic> json) {
    return DiscountModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      partnerId: PbModel.stringValue(json, 'partner_id'),
      title: PbModel.stringValue(json, 'title'),
      description: PbModel.stringValue(json, 'description'),
      discountTerms: PbModel.stringValue(json, 'discount_terms'),
      image: PbModel.nullableString(json, 'image'),
      finalPriceCoins: PbModel.nullableInt(json, 'final_price_coins'),
      expiresAt: PbModel.dateValue(json, 'expires_at'),
      status: PbModel.stringValue(json, 'status'),
    );
  }
}