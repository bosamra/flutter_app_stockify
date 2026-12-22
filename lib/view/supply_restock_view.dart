import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/app_colors.dart';
import '../local_database/local_data_controller.dart';
import '../controller/supply_restock_controller.dart';
import '../model/purchase_order_model.dart';
import 'purchase_order_form_dialog.dart';

class SupplyRestockView extends StatefulWidget {
  const SupplyRestockView({
    super.key,
    required this.onNavigateHome,
    required this.onNavigateProducts,
  });

  final VoidCallback onNavigateHome;
  final VoidCallback onNavigateProducts;

  @override
  State<SupplyRestockView> createState() => _SupplyRestockViewState();
}

class _SupplyRestockViewState extends State<SupplyRestockView> {
  final SupplyRestockController _controller = SupplyRestockController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _createOrder() async {
    final products = _controller.products;
    if (products.isEmpty) {
      _showMessage('Add a product before creating a purchase order.');
      return;
    }
    final draft = await showDialog<PurchaseOrderDraftModel>(
      context: context,
      builder: (context) => PurchaseOrderFormDialog(products: products),
    );
    if (draft == null) return;
    try {
      await _controller.createOrder(draft);
      _showMessage('Purchase order created.');
    } on LocalDataException catch (error) {
      _showMessage(error.message);
    } on StateError catch (error) {
      _showMessage(error.message.toString());
    } on PlatformException catch (error) {
      _showMessage('Could not create order: ${error.message ?? error.code}');
    }
  }

  Future<void> _receiveOrder(PurchaseOrderModel order) async {
    try {
      await _controller.receiveOrder(order.number);
      _showMessage('Stock updated from order ${order.number}.');
    } on LocalDataException catch (error) {
      _showMessage(error.message);
    } on StateError catch (error) {
      _showMessage(error.message.toString());
    } on PlatformException catch (error) {
      _showMessage('Could not receive order: ${error.message ?? error.code}');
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
      builder: (context, _) => CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 23, 16, 10),
            sliver: SliverToBoxAdapter(child: _buildOrdersHeading()),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final order = _controller.orders[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == _controller.orders.length - 1 ? 0 : 12,
                  ),
                  child: _PurchaseOrderCard(
                    order: order,
                    onReceive: order.status == 'Delivered'
                        ? null
                        : () => _receiveOrder(order),
                  ),
                );
              }, childCount: _controller.orders.length),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _createOrder,
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text(
                    'CREATE PURCHASE ORDER',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    elevation: 5,
                    shadowColor: AppColors.primaryDark.withValues(alpha: 0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 170,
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
            top: 24,
            child: Text(
              'Supply & Restock',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 16,
            child: PopupMenuButton<String>(
              tooltip: 'Open menu',
              onSelected: (value) {
                if (value == 'home') widget.onNavigateHome();
                if (value == 'products') widget.onNavigateProducts();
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
                PopupMenuItem(value: 'supply', child: Text('Supply & Restock')),
              ],
            ),
          ),
          Positioned(
            left: 4,
            right: 4,
            bottom: 0,
            child: Container(
              height: 75,
              padding: const EdgeInsets.fromLTRB(14, 15, 14, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SupplyMetric(
                      label: 'Pending orders',
                      value: _controller.summary.pendingOrders,
                      icon: Icons.schedule_rounded,
                      iconColor: Color(0xFFFF6B24),
                      iconBackground: Color(0xFFFFEFE5),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _SupplyMetric(
                      label: 'Active suppliers',
                      value: _controller.summary.activeSuppliers,
                      icon: Icons.local_shipping_outlined,
                      iconColor: Color(0xFF7442A6),
                      iconBackground: Color(0xFFF1EAF8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'LATEST ACTIVITY',
          style: TextStyle(
            color: Color(0xFFFF6B24),
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Purchase orders',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Filter purchase orders by date',
              initialValue: _controller.selectedPeriod,
              onSelected: _controller.selectPeriod,
              padding: EdgeInsets.zero,
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: Color(0xFF6840A0),
                    size: 15,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _controller.selectedPeriod,
                    style: const TextStyle(
                      color: Color(0xFF6840A0),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'This month', child: Text('This month')),
                PopupMenuItem(value: 'This week', child: Text('This week')),
                PopupMenuItem(value: 'All time', child: Text('All time')),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _SupplyMetric extends StatelessWidget {
  const _SupplyMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF28153C).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF857C8D), fontSize: 9),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseOrderCard extends StatelessWidget {
  const _PurchaseOrderCard({required this.order, this.onReceive});

  final PurchaseOrderModel order;
  final VoidCallback? onReceive;

  @override
  Widget build(BuildContext context) {
    final (statusColor, statusBackground) = switch (order.status) {
      'In Transit' => (const Color(0xFF6840A0), const Color(0xFFF1EAF8)),
      'Pending' => (const Color(0xFFE9530E), const Color(0xFFFFEFE5)),
      _ => (const Color(0xFF168C65), const Color(0xFFE5F6EF)),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF28153C).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1EAF8),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  color: Color(0xFF7442A6),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.supplier,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF292130),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '#${order.number}',
                      style: const TextStyle(
                        color: Color(0xFF8A8291),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const SizedBox(width: 46),
              const Icon(
                Icons.calendar_month_outlined,
                color: Color(0xFF8A8291),
                size: 13,
              ),
              const SizedBox(width: 5),
              Text(
                order.date,
                style: const TextStyle(color: Color(0xFF8A8291), fontSize: 9),
              ),
              const SizedBox(width: 13),
              const Icon(
                Icons.hub_outlined,
                color: Color(0xFF8A8291),
                size: 13,
              ),
              const SizedBox(width: 5),
              Text(
                '${order.itemCount} items',
                style: const TextStyle(color: Color(0xFF8A8291), fontSize: 9),
              ),
            ],
          ),
          if (order.progress case final progress?) ...[
            const SizedBox(height: 11),
            Padding(
              padding: const EdgeInsets.only(left: 46),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  backgroundColor: const Color(0xFFEDE8F0),
                  color: const Color(0xFFFF6B24),
                ),
              ),
            ),
          ],
          if (onReceive != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReceive,
                icon: const Icon(Icons.inventory_2_outlined, size: 15),
                label: const Text('Receive stock'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
