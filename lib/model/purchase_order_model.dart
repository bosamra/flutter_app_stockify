class PurchaseOrderDraftModel {
  const PurchaseOrderDraftModel({
    required this.supplier,
    required this.productSku,
    required this.quantity,
  });

  final String supplier;
  final String productSku;
  final int quantity;
}

class PurchaseOrderModel {
  const PurchaseOrderModel({
    required this.supplier,
    required this.number,
    required this.status,
    required this.date,
    required this.itemCount,
    this.progress,
    this.productSku,
    this.createdAt,
  });

  final String supplier;
  final String number;
  final String status;
  final String date;
  final int itemCount;
  final double? progress;
  final String? productSku;
  final DateTime? createdAt;

  PurchaseOrderModel copyWith({
    String? supplier,
    String? number,
    String? status,
    String? date,
    int? itemCount,
    double? progress,
    String? productSku,
  }) {
    return PurchaseOrderModel(
      supplier: supplier ?? this.supplier,
      number: number ?? this.number,
      status: status ?? this.status,
      date: date ?? this.date,
      itemCount: itemCount ?? this.itemCount,
      progress: progress ?? this.progress,
      productSku: productSku ?? this.productSku,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toJson() => {
    'supplier': supplier,
    'number': number,
    'status': status,
    'date': date,
    'itemCount': itemCount,
    'progress': progress,
    'productSku': productSku,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderModel(
      supplier: json['supplier'] as String,
      number: json['number'] as String,
      status: json['status'] as String,
      date: json['date'] as String,
      itemCount: json['itemCount'] as int,
      progress: (json['progress'] as num?)?.toDouble(),
      productSku: json['productSku'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );
  }
}

class SupplySummaryModel {
  const SupplySummaryModel({
    required this.pendingOrders,
    required this.activeSuppliers,
  });

  final String pendingOrders;
  final String activeSuppliers;
}
