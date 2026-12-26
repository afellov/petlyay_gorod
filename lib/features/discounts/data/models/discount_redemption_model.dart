import '../../../../core/models/pb_model.dart';

class DiscountRedemptionModel extends PbModel {
  final String userId;
  final String discountId;
  final String partnerId;
  final String? locationId;
  final String? scannedByUserId;
  final int priceCoins;
  final int? pointsSpent;
  final String status;
  final DateTime? expiresAt;
  final DateTime? redeemedAt;

  const DiscountRedemptionModel({
    required super.id,
    super.created,
    super.updated,
    required this.userId,
    required this.discountId,
    required this.partnerId,
    this.locationId,
    this.scannedByUserId,
    required this.priceCoins,
    this.pointsSpent,
    required this.status,
    this.expiresAt,
    this.redeemedAt,
  });

  factory DiscountRedemptionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiscountRedemptionModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      userId: PbModel.stringValue(json, 'user_id'),
      discountId: PbModel.stringValue(json, 'discount_id'),
      partnerId: PbModel.stringValue(json, 'partner_id'),
      locationId: PbModel.nullableString(json, 'location_id'),
      scannedByUserId:
          PbModel.nullableString(json, 'scanned_by_user_id'),
      priceCoins: PbModel.nullableInt(json, 'price_coins') ?? 0,
      pointsSpent: PbModel.nullableInt(json, 'points_spent'),
      status: PbModel.stringValue(json, 'status'),
      expiresAt: PbModel.dateValue(json, 'expires_at'),
      redeemedAt: PbModel.dateValue(json, 'redeemed_at'),
    );
  }
}