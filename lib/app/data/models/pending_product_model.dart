class PendingProductModel {
  final int? localId;
  final String type;
  final int? productId;
  final String payloadJson;
  final String createdAt;

  PendingProductModel({
    required this.localId,
    required this.type,
    required this.productId,
    required this.payloadJson,
    required this.createdAt,
  });

  Map<String, dynamic> toDb() => {
    'localId': localId,
    'type': type,
    'productId': productId,
    'payloadJson': payloadJson,
    'createdAt': createdAt,
  };

  factory PendingProductModel.fromDb(Map<String, dynamic> row) =>
      PendingProductModel(
        localId: (row['localId'] as num).toInt(),
        type: row['type'] as String,
        productId: row['productId'] == null
            ? null
            : (row['productId'] as num).toInt(),
        payloadJson: row['payloadJson'] as String,
        createdAt: row['createdAt'] as String,
      );
}
