import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../const/app_images.dart';
import '../model/product_model.dart';
import '../model/purchase_order_model.dart';
import '../model/transaction_model.dart';

class LocalDataException implements Exception {
  const LocalDataException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalDataController extends ChangeNotifier {
  LocalDataController._();

  static final LocalDataController instance = LocalDataController._();
  static const _storageKey = 'stockify.local_data.v1';

  SharedPreferences? _preferences;
  Future<void>? _initialization;
  bool _initialized = false;
  List<ProductModel> _products = _seedProducts;
  List<PurchaseOrderModel> _orders = _seedOrders;
  List<TransactionModel> _transactions = _seedTransactions();
  bool _notificationsEnabled = true;

  List<ProductModel> get products => List.unmodifiable(_products);
  List<PurchaseOrderModel> get orders => List.unmodifiable(_orders);
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  bool get notificationsEnabled => _notificationsEnabled;

  int get customersCount =>
      _transactions.map((transaction) => transaction.customer).toSet().length;

  int get activeSuppliers =>
      _orders.map((order) => order.supplier).toSet().length;

  int get pendingOrders =>
      _orders.where((order) => order.status != 'Delivered').length;

  Future<void> initialize() => _initialization ??= _load();

  Future<void> retryInitialization() {
    _initialization = null;
    _initialized = false;
    return initialize();
  }

  Future<void> _load() async {
    _preferences = await SharedPreferences.getInstance();
    final savedData = _preferences!.getString(_storageKey);
    if (savedData == null) {
      _initialized = true;
      return;
    }

    final decoded = jsonDecode(savedData) as Map<String, dynamic>;
    if (decoded['version'] != 1) {
      throw const FormatException('Unsupported local data version.');
    }

    _products = (decoded['products'] as List<dynamic>)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
    _orders = (decoded['orders'] as List<dynamic>)
        .map(
          (item) => PurchaseOrderModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
    _transactions = (decoded['transactions'] as List<dynamic>)
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
    _notificationsEnabled = decoded['notificationsEnabled'] as bool? ?? true;
    _initialized = true;
  }

  Future<void> saveProduct(ProductModel product, {String? originalSku}) async {
    await initialize();
    _validateProduct(product);
    final oldProducts = _products;
    final existingIndex = originalSku == null
        ? -1
        : _products.indexWhere((item) => item.sku == originalSku);
    if (originalSku != null && existingIndex < 0) {
      throw const LocalDataException(
        'The product being edited no longer exists.',
      );
    }
    if (_products.any(
      (item) => item.sku == product.sku && item.sku != originalSku,
    )) {
      throw const LocalDataException('A product with this SKU already exists.');
    }

    final updated = List<ProductModel>.of(_products);
    if (existingIndex < 0) {
      updated.insert(0, product);
    } else {
      updated[existingIndex] = product;
    }
    _products = updated;
    await _persistOrRestore(() => _products = oldProducts);
  }

  Future<void> deleteProduct(String sku) async {
    await initialize();
    final oldProducts = _products;
    final updated = List<ProductModel>.of(_products)
      ..removeWhere((product) => product.sku == sku);
    if (updated.length == oldProducts.length) {
      throw const LocalDataException('The product no longer exists.');
    }
    _products = updated;
    await _persistOrRestore(() => _products = oldProducts);
  }

  Future<void> recordSale({
    required String customer,
    required String productSku,
    required int quantity,
  }) async {
    await initialize();
    if (customer.trim().isEmpty) {
      throw const LocalDataException('Customer is required.');
    }
    if (quantity <= 0) {
      throw const LocalDataException('Quantity must be greater than zero.');
    }

    final productIndex = _products.indexWhere(
      (product) => product.sku == productSku,
    );
    if (productIndex < 0) {
      throw const LocalDataException('Selected product was not found.');
    }
    final product = _products[productIndex];
    if (product.stock < quantity) {
      throw LocalDataException(
        'Not enough stock. Only ${product.stock} remain.',
      );
    }

    final oldProducts = _products;
    final oldTransactions = _transactions;
    final now = DateTime.now();
    final updatedProducts = List<ProductModel>.of(_products);
    updatedProducts[productIndex] = product.copyWith(
      stock: product.stock - quantity,
    );
    _products = updatedProducts;
    _transactions = [
      TransactionModel(
        customer: customer.trim(),
        reference: _nextTransactionReference(),
        time: _formatTime(now),
        itemCount: quantity,
        amount: product.price * quantity,
        occurredAt: now,
      ),
      ..._transactions,
    ];
    await _persistOrRestore(() {
      _products = oldProducts;
      _transactions = oldTransactions;
    });
  }

  Future<void> createPurchaseOrder({
    required String supplier,
    required String productSku,
    required int quantity,
  }) async {
    await initialize();
    if (supplier.trim().isEmpty) {
      throw const LocalDataException('Supplier is required.');
    }
    if (quantity <= 0) {
      throw const LocalDataException('Quantity must be greater than zero.');
    }
    if (!_products.any((product) => product.sku == productSku)) {
      throw const LocalDataException('Selected product was not found.');
    }

    final oldOrders = _orders;
    final now = DateTime.now();
    _orders = [
      PurchaseOrderModel(
        supplier: supplier.trim(),
        number: _nextOrderNumber(),
        status: 'Pending',
        date: _formatDate(now),
        itemCount: quantity,
        productSku: productSku,
        createdAt: now,
      ),
      ..._orders,
    ];
    await _persistOrRestore(() => _orders = oldOrders);
  }

  Future<void> receivePurchaseOrder(String number) async {
    await initialize();
    final orderIndex = _orders.indexWhere((order) => order.number == number);
    if (orderIndex < 0) {
      throw const LocalDataException('Purchase order was not found.');
    }
    final order = _orders[orderIndex];
    if (order.status == 'Delivered') {
      throw const LocalDataException(
        'This purchase order has already been received.',
      );
    }
    final sku = order.productSku;
    if (sku == null) {
      throw const LocalDataException(
        'This order is not linked to an inventory product.',
      );
    }
    final productIndex = _products.indexWhere((product) => product.sku == sku);
    if (productIndex < 0) {
      throw const LocalDataException(
        'The product linked to this order no longer exists.',
      );
    }

    final oldProducts = _products;
    final oldOrders = _orders;
    final updatedProducts = List<ProductModel>.of(_products);
    updatedProducts[productIndex] = updatedProducts[productIndex].copyWith(
      stock: updatedProducts[productIndex].stock + order.itemCount,
    );
    final updatedOrders = List<PurchaseOrderModel>.of(_orders);
    updatedOrders[orderIndex] = order.copyWith(
      status: 'Delivered',
      progress: 1,
    );
    _products = updatedProducts;
    _orders = updatedOrders;
    await _persistOrRestore(() {
      _products = oldProducts;
      _orders = oldOrders;
    });
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (!_initialized) await initialize();
    if (_notificationsEnabled == enabled) return;
    final previous = _notificationsEnabled;
    _notificationsEnabled = enabled;
    await _persistOrRestore(() => _notificationsEnabled = previous);
  }

  Future<void> resetDemoData() async {
    await initialize();
    final oldProducts = _products;
    final oldOrders = _orders;
    final oldTransactions = _transactions;
    final oldNotificationsEnabled = _notificationsEnabled;
    _products = _seedProducts;
    _orders = _seedOrders;
    _transactions = _seedTransactions();
    _notificationsEnabled = true;
    await _persistOrRestore(() {
      _products = oldProducts;
      _orders = oldOrders;
      _transactions = oldTransactions;
      _notificationsEnabled = oldNotificationsEnabled;
    });
  }

  Future<void> _persistOrRestore(VoidCallback restore) async {
    try {
      await _persist();
    } on Exception {
      restore();
      rethrow;
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final preferences = _preferences;
    if (preferences == null) {
      throw StateError('Local data has not been initialized.');
    }
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode({
        'version': 1,
        'products': _products.map((product) => product.toJson()).toList(),
        'orders': _orders.map((order) => order.toJson()).toList(),
        'transactions': _transactions
            .map((transaction) => transaction.toJson())
            .toList(),
        'notificationsEnabled': _notificationsEnabled,
      }),
    );
    if (!saved) {
      throw const LocalDataException('Could not save local app data.');
    }
  }

  void _validateProduct(ProductModel product) {
    if (product.name.trim().isEmpty) {
      throw const LocalDataException('Product name is required.');
    }
    if (product.category.trim().isEmpty) {
      throw const LocalDataException('Category is required.');
    }
    if (product.sku.trim().isEmpty) {
      throw const LocalDataException('SKU is required.');
    }
    if (!product.price.isFinite || product.price <= 0) {
      throw const LocalDataException('Price must be greater than zero.');
    }
    if (product.stock < 0) {
      throw const LocalDataException('Stock cannot be negative.');
    }
  }

  String _nextTransactionReference() {
    var highest = 8492;
    for (final transaction in _transactions) {
      final value = int.tryParse(transaction.reference.split('-').last);
      if (value != null && value > highest) highest = value;
    }
    return 'TRX-${highest + 1}';
  }

  String _nextOrderNumber() {
    var highest = 2048;
    for (final order in _orders) {
      final value = int.tryParse(order.number.split('-').last);
      if (value != null && value > highest) highest = value;
    }
    return 'PO-${highest + 1}';
  }

  static String _formatDate(DateTime date) =>
      '${_monthNames[date.month - 1]} ${date.day}';

  static String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${date.hour >= 12 ? 'PM' : 'AM'}';
  }

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _seedProducts = [
    ProductModel(
      name: 'Studio Headphones',
      price: 129.99,
      category: 'Electronics',
      sku: 'ST-2201',
      stock: 120,
      image: AppImages.studioHeadphones,
    ),
    ProductModel(
      name: 'Smartphone Pro',
      price: 849,
      category: 'Electronics',
      sku: 'SP-8410',
      stock: 4,
      image: AppImages.smartphoneBag,
    ),
    ProductModel(
      name: 'Active Bottle',
      price: 32.50,
      category: 'Lifestyle',
      sku: 'AB-1072',
      stock: 46,
      image: AppImages.activeBottle,
    ),
  ];

  static const _seedOrders = [
    PurchaseOrderModel(
      supplier: 'Nova Wholesale',
      number: 'PO-2048',
      status: 'In Transit',
      date: 'Jun 18',
      itemCount: 28,
      progress: 0.68,
      productSku: 'ST-2201',
    ),
    PurchaseOrderModel(
      supplier: 'Urban Goods Co.',
      number: 'PO-2042',
      status: 'Pending',
      date: 'Jun 16',
      itemCount: 12,
      productSku: 'SP-8410',
    ),
    PurchaseOrderModel(
      supplier: 'CoreTech Supply',
      number: 'PO-2039',
      status: 'Delivered',
      date: 'Jun 14',
      itemCount: 36,
      productSku: 'AB-1072',
    ),
  ];

  static List<TransactionModel> _seedTransactions() {
    final now = DateTime.now();
    return [
      TransactionModel(
        customer: 'Olivia Martin',
        reference: 'TRX-8492',
        time: '10:42 AM',
        itemCount: 3,
        amount: 286.48,
        occurredAt: now,
      ),
      TransactionModel(
        customer: 'Noah Williams',
        reference: 'TRX-8491',
        time: '10:18 AM',
        itemCount: 1,
        amount: 129.99,
        occurredAt: now,
      ),
      TransactionModel(
        customer: 'Walk-in customer',
        reference: 'TRX-8490',
        time: '9:54 AM',
        itemCount: 4,
        amount: 412.25,
        occurredAt: now,
      ),
    ];
  }
}
