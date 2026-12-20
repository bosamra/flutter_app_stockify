class ProductModel {
  const ProductModel({
    required this.name,
    required this.price,
    required this.category,
    required this.sku,
    required this.stock,
    required this.image,
  });

  final String name;
  final double price;
  final String category;
  final String sku;
  final int stock;
  final String image;

  ProductModel copyWith({
    String? name,
    double? price,
    String? category,
    String? sku,
    int? stock,
    String? image,
  }) {
    return ProductModel(
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      sku: sku ?? this.sku,
      stock: stock ?? this.stock,
      image: image ?? this.image,
    );
  }

  Map<String, Object> toJson() => {
    'name': name,
    'price': price,
    'category': category,
    'sku': sku,
    'stock': stock,
    'image': image,
  };

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      sku: json['sku'] as String,
      stock: json['stock'] as int,
      image: json['image'] as String,
    );
  }
}
