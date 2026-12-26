import '../../../../core/models/pb_model.dart';

class TransactionModel extends PbModel {
  final String userId;
  final int amount;
  final String type;
  final String? progressId;
  final String? redemptionId;
  final String? actorId;
  final String? reason;
  final String? operationKey;
  final String? refundOfId;

  const TransactionModel({
    required super.id,
    super.created,
    super.updated,
    required this.userId,
    required this.amount,
    required this.type,
    this.progressId,
    this.redemptionId,
    this.actorId,
    this.reason,
    this.operationKey,
    this.refundOfId,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: PbModel.stringValue(json, 'id'),
      created: PbModel.dateValue(json, 'created'),
      updated: PbModel.dateValue(json, 'updated'),
      userId: PbModel.stringValue(json, 'user_id'),
      amount: PbModel.nullableInt(json, 'amount') ?? 0,
      type: PbModel.stringValue(json, 'type'),
      progressId: PbModel.nullableString(json, 'progress_id'),
      redemptionId: PbModel.nullableString(json, 'redemption_id'),
      actorId: PbModel.nullableString(json, 'actor_id'),
      reason: PbModel.nullableString(json, 'reason'),
      operationKey: PbModel.nullableString(json, 'operation_key'),
      refundOfId: PbModel.nullableString(json, 'refund_of_id'),
    );
  }
}