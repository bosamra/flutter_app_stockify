class SalesSummaryModel {
  const SalesSummaryModel({
    required this.totalSales,
    required this.growth,
    required this.transactionCount,
    required this.averageOrder,
    required this.dateLabel,
  });

  final String totalSales;
  final String growth;
  final String transactionCount;
  final String averageOrder;
  final String dateLabel;
}

class SaleDraftModel {
  const SaleDraftModel({
    required this.customer,
    required this.productSku,
    required this.quantity,
  });

  final String customer;
  final String productSku;
  final int quantity;
}

class TransactionModel {
  const TransactionModel({
    required this.customer,
    required this.reference,
    required this.time,
    required this.itemCount,
    required this.amount,
    this.occurredAt,
  });

  final String customer;
  final String reference;
  final String time;
  final int itemCount;
  final double amount;
  final DateTime? occurredAt;

  Map<String, Object?> toJson() => {
    'customer': customer,
    'reference': reference,
    'time': time,
    'itemCount': itemCount,
    'amount': amount,
    'occurredAt': occurredAt?.toIso8601String(),
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      customer: json['customer'] as String,
      reference: json['reference'] as String,
      time: json['time'] as String,
      itemCount: json['itemCount'] as int,
      amount: (json['amount'] as num).toDouble(),
      occurredAt: json['occurredAt'] == null
          ? null
          : DateTime.parse(json['occurredAt'] as String),
    );
  }
}
