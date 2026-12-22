import '../local_database/local_data_controller.dart';
import '../model/dashboard_model.dart';

class DashboardController {
  DashboardController({LocalDataController? store})
    : _store = store ?? LocalDataController.instance;

  final LocalDataController _store;

  List<DashboardMetric> get metrics {
    final today = DateTime.now();
    final sales = _store.transactions
        .where((transaction) {
          final date = transaction.occurredAt;
          return date != null &&
              date.year == today.year &&
              date.month == today.month &&
              date.day == today.day;
        })
        .fold<double>(0, (total, transaction) => total + transaction.amount);
    return [
      DashboardMetric(
        title: 'Total sales',
        value: '\$${sales.toStringAsFixed(2)}',
      ),
      DashboardMetric(title: 'Orders', value: _store.orders.length.toString()),
      DashboardMetric(
        title: 'Products',
        value: _store.products.length.toString(),
      ),
      DashboardMetric(
        title: 'Customers',
        value: _store.customersCount.toString(),
      ),
    ];
  }

  List<DashboardShortcut> get shortcuts => const [
    DashboardShortcut(title: 'New sale', subtitle: 'Open POS'),
    DashboardShortcut(title: 'Add product', subtitle: 'Grow catalog'),
    DashboardShortcut(title: 'Restock', subtitle: 'New order'),
    DashboardShortcut(title: 'Analytics', subtitle: 'View trends'),
  ];
}
