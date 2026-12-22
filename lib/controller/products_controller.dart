import 'package:flutter/foundation.dart';

import '../local_database/local_data_controller.dart';
import '../model/product_model.dart';

enum ProductSort { newest, priceAscending, priceDescending }

class ProductsController extends ChangeNotifier {
  static const int lowStockThreshold = 10;

  ProductsController({LocalDataController? store})
    : _store = store ?? LocalDataController.instance {
    _store.addListener(_onDataChanged);
  }

  final LocalDataController _store;

  String _query = '';
  bool _lowStockOnly = false;
  ProductSort _sort = ProductSort.newest;

  String get query => _query;
  bool get lowStockOnly => _lowStockOnly;
  ProductSort get sort => _sort;
  List<ProductModel> get products => _store.products;

  String get sortLabel => switch (_sort) {
    ProductSort.newest => 'Newest',
    ProductSort.priceAscending => 'Price: low to high',
    ProductSort.priceDescending => 'Price: high to low',
  };

  List<ProductModel> get visibleProducts {
    final normalizedQuery = _query.toLowerCase();
    final products = _store.products.where((product) {
      final matchesQuery =
          product.name.toLowerCase().contains(normalizedQuery) ||
          product.category.toLowerCase().contains(normalizedQuery) ||
          product.sku.toLowerCase().contains(normalizedQuery);
      return matchesQuery &&
          (!_lowStockOnly || product.stock < lowStockThreshold);
    }).toList();

    switch (_sort) {
      case ProductSort.newest:
        break;
      case ProductSort.priceAscending:
        products.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDescending:
        products.sort((a, b) => b.price.compareTo(a.price));
    }
    return products;
  }

  void updateQuery(String value) {
    final query = value.trim();
    if (_query == query) return;
    _query = query;
    notifyListeners();
  }

  void toggleLowStockFilter() {
    _lowStockOnly = !_lowStockOnly;
    notifyListeners();
  }

  void setSort(ProductSort sort) {
    if (_sort == sort) return;
    _sort = sort;
    notifyListeners();
  }

  Future<void> saveProduct(ProductModel product, {String? originalSku}) =>
      _store.saveProduct(product, originalSku: originalSku);

  Future<void> deleteProduct(String sku) => _store.deleteProduct(sku);

  void _onDataChanged() => notifyListeners();

  @override
  void dispose() {
    _store.removeListener(_onDataChanged);
    super.dispose();
  }
}
