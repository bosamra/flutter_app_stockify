import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/app_colors.dart';
import '../local_database/local_data_controller.dart';
import '../controller/products_controller.dart';
import '../model/product_model.dart';
import 'product_form_dialog.dart';

class ProductsView extends StatefulWidget {
  const ProductsView({super.key, required this.onNavigateHome});

  final VoidCallback onNavigateHome;

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  final ProductsController _controller = ProductsController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addProduct() => _editProduct();

  Future<void> _editProduct([ProductModel? product]) async {
    final editedProduct = await showDialog<ProductModel>(
      context: context,
      builder: (context) => ProductFormDialog(product: product),
    );
    if (editedProduct == null) return;
    try {
      await _controller.saveProduct(editedProduct, originalSku: product?.sku);
      _showMessage(product == null ? 'Product added.' : 'Product updated.');
    } on LocalDataException catch (error) {
      _showMessage(error.message);
    } on PlatformException catch (error) {
      _showMessage('Could not save product: ${error.message ?? error.code}');
    }
  }

  Future<void> _showProductDetails(ProductModel product) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SKU: ${product.sku}'),
            Text('Category: ${product.category}'),
            Text('Price: \$${product.price.toStringAsFixed(2)}'),
            Text('In stock: ${product.stock}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'delete'),
            child: const Text('Delete'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'edit'),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      await _editProduct(product);
    } else if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete product?'),
          content: Text('Remove ${product.name} from your inventory?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      try {
        await _controller.deleteProduct(product.sku);
        _showMessage('Product deleted.');
      } on LocalDataException catch (error) {
        _showMessage(error.message);
      } on PlatformException catch (error) {
        _showMessage(
          'Could not delete product: ${error.message ?? error.code}',
        );
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final products = _controller.visibleProducts;
        final screenWidth = MediaQuery.sizeOf(context).width;
        final crossAxisCount = screenWidth >= 960
            ? 4
            : screenWidth >= 700
            ? 3
            : 2;
        final cardWidth =
            (screenWidth - 16 - (crossAxisCount - 1) * 12) / crossAxisCount;
        final cardHeight = ((cardWidth - 16) / 1.2 + 112).ceilToDouble();
        return Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 23, 16, 10),
                  sliver: SliverToBoxAdapter(
                    child: _buildProductsHeading(products),
                  ),
                ),
                if (products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'No products found',
                        style: TextStyle(color: Color(0xFF857C8D)),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 20),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _ProductCard(
                          product: products[index],
                          onTap: () => _showProductDetails(products[index]),
                        ),
                        childCount: products.length,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisExtent: cardHeight,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 76)),
              ],
            ),
            Positioned(
              right: 12,
              bottom: 0,
              child: FloatingActionButton(
                heroTag: 'add-product',
                tooltip: 'Add product',
                backgroundColor: const Color(0xFFFF6B0A),
                foregroundColor: Colors.white,
                elevation: 5,
                onPressed: _addProduct,
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 158,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 136,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF32164B),
                  Color(0xFF24113B),
                  Color(0xFF1A0B2B),
                ],
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 20,
            child: Text(
              'Products',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 14,
            child: PopupMenuButton<String>(
              tooltip: 'Open menu',
              onSelected: (value) {
                if (value == 'home') widget.onNavigateHome();
              },
              color: Colors.white,
              icon: const Icon(Icons.menu_rounded, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'home', child: Text('Home')),
                PopupMenuItem(value: 'products', child: Text('Products')),
              ],
            ),
          ),
          Positioned(left: 24, right: 24, top: 115, child: _buildSearchField()),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Material(
      elevation: 3,
      shadowColor: const Color(0xFF211332).withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: TextField(
        controller: _searchController,
        onChanged: _controller.updateQuery,
        decoration: InputDecoration(
          hintText: 'Search Products',
          hintStyle: const TextStyle(color: Color(0xFF96909D), fontSize: 12),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF9A93A1),
            size: 19,
          ),
          suffixIcon: IconButton(
            tooltip: _controller.lowStockOnly
                ? 'Show all products'
                : 'Show low stock',
            onPressed: _controller.toggleLowStockFilter,
            icon: Icon(
              _controller.lowStockOnly
                  ? Icons.filter_alt_rounded
                  : Icons.tune_rounded,
              color: AppColors.primaryDark,
              size: 19,
            ),
          ),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildProductsHeading(List<ProductModel> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${products.length} ${products.length == 1 ? 'ITEM' : 'ITEMS'}',
          style: const TextStyle(
            color: Color(0xFFFF6B24),
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            const Expanded(
              child: Text(
                'All products',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const Icon(
              Icons.filter_alt_outlined,
              color: Color(0xFF6840A0),
              size: 16,
            ),
            PopupMenuButton<ProductSort>(
              tooltip: 'Sort products',
              initialValue: _controller.sort,
              onSelected: _controller.setSort,
              padding: const EdgeInsets.only(left: 4),
              constraints: const BoxConstraints(minWidth: 165),
              itemBuilder: (context) => const [
                PopupMenuItem(value: ProductSort.newest, child: Text('Newest')),
                PopupMenuItem(
                  value: ProductSort.priceAscending,
                  child: Text('Price: low to high'),
                ),
                PopupMenuItem(
                  value: ProductSort.priceDescending,
                  child: Text('Price: high to low'),
                ),
              ],
              child: Text(
                _controller.sortLabel,
                style: const TextStyle(
                  color: Color(0xFF6840A0),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.stock < ProductsController.lowStockThreshold;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF26153A).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Image.asset(
                    product.image,
                    fit: BoxFit.cover,
                    semanticLabel: product.name,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF27202E),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      product.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8A8291),
                        fontSize: 8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'SKU ${product.sku}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8A8291),
                        fontSize: 8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: isLowStock
                      ? const Color(0xFFFFEFE5)
                      : const Color(0xFFE5F6EF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${isLowStock ? 'Low Stock' : 'In Stock'}: ${product.stock}',
                  style: TextStyle(
                    color: isLowStock
                        ? const Color(0xFFE9530E)
                        : const Color(0xFF168C65),
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
