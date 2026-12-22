import 'package:flutter/foundation.dart';

import '../local_database/local_data_controller.dart';
import '../model/product_model.dart';
import '../model/transaction_model.dart';

class SalesController extends ChangeNotifier {
  SalesController({LocalDataController? store})
    : _store = store ?? LocalDataController.instance {
    _store.addListener(_onDataChanged);
  }

  final LocalDataController _store;

  bool _highValueOnly = false;

  SalesSummaryModel get summary {
    final now = DateTime.now();
    final todayTransactions = _store.transactions.where((transaction) {
      final date = transaction.occurredAt;
      return date != null &&
          date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).toList();
    final total = todayTransactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.amount,
    );
    final previousDay = now.subtract(const Duration(days: 1));
    final previousTotal = _store.transactions
        .where((transaction) {
          final date = transaction.occurredAt;
          return date != null &&
              date.year == previousDay.year &&
              date.month == previousDay.month &&
              date.day == previousDay.day;
        })
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);
    final growth = previousTotal == 0
        ? '0.0%'
        : '${((total - previousTotal) / previousTotal * 100).toStringAsFixed(1)}%';
    return SalesSummaryModel(
      totalSales: _formatCurrency(total),
      growth: growth,
      transactionCount: todayTransactions.length.toString(),
      averageOrder: _formatCurrency(
        todayTransactions.isEmpty ? 0 : total / todayTransactions.length,
      ),
      dateLabel: _formatDate(now).toUpperCase(),
    );
  }

  List<TransactionModel> get transactions => _store.transactions;
  List<ProductModel> get products => _store.products;
  bool get highValueOnly => _highValueOnly;

  List<TransactionModel> get visibleTransactions => _highValueOnly
      ? transactions.where((transaction) => transaction.amount >= 300).toList()
      : transactions;

  Future<void> recordSale(SaleDraftModel sale) => _store.recordSale(
    customer: sale.customer,
    productSku: sale.productSku,
    quantity: sale.quantity,
  );

  void setHighValueOnly(bool enabled) {
    if (_highValueOnly == enabled) return;
    _highValueOnly = enabled;
    notifyListeners();
  }

  void _onDataChanged() => notifyListeners();

  static String _formatCurrency(double amount) =>
      '\$${amount.toStringAsFixed(2)}';

  static String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  void dispose() {
    _store.removeListener(_onDataChanged);
    super.dispose();
  }
}
