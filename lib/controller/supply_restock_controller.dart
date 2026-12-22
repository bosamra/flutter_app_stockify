import 'package:flutter/foundation.dart';

import '../local_database/local_data_controller.dart';
import '../model/product_model.dart';
import '../model/purchase_order_model.dart';

class SupplyRestockController extends ChangeNotifier {
  SupplyRestockController({LocalDataController? store})
    : _store = store ?? LocalDataController.instance {
    _store.addListener(_onDataChanged);
  }

  final LocalDataController _store;

  String _selectedPeriod = 'This month';

  SupplySummaryModel get summary => SupplySummaryModel(
    pendingOrders: _store.pendingOrders.toString().padLeft(2, '0'),
    activeSuppliers: _store.activeSuppliers.toString(),
  );

  List<PurchaseOrderModel> get orders {
    final now = DateTime.now();
    return _store.orders.where((order) {
      final date = order.createdAt;
      if (date == null || _selectedPeriod == 'All time') return true;
      if (_selectedPeriod == 'This week') {
        return date.isAfter(now.subtract(const Duration(days: 7)));
      }
      return date.year == now.year && date.month == now.month;
    }).toList();
  }

  String get selectedPeriod => _selectedPeriod;
  List<ProductModel> get products => _store.products;

  Future<void> createOrder(PurchaseOrderDraftModel draft) =>
      _store.createPurchaseOrder(
        supplier: draft.supplier,
        productSku: draft.productSku,
        quantity: draft.quantity,
      );

  Future<void> receiveOrder(String number) =>
      _store.receivePurchaseOrder(number);

  void selectPeriod(String period) {
    if (!const ['This month', 'This week', 'All time'].contains(period)) {
      throw ArgumentError.value(period, 'period', 'Unsupported order period');
    }
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    notifyListeners();
  }

  void _onDataChanged() => notifyListeners();

  @override
  void dispose() {
    _store.removeListener(_onDataChanged);
    super.dispose();
  }
}
