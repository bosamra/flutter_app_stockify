import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/app_colors.dart';
import '../local_database/local_data_controller.dart';
import '../controller/sales_controller.dart';
import '../model/transaction_model.dart';
import 'sale_form_dialog.dart';

class SalesView extends StatefulWidget {
  const SalesView({
    super.key,
    required this.onNavigateHome,
    required this.onNavigateProducts,
    required this.onNavigateSupply,
  });

  final VoidCallback onNavigateHome;
  final VoidCallback onNavigateProducts;
  final VoidCallback onNavigateSupply;

  @override
  State<SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends State<SalesView> {
  final SalesController _controller = SalesController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _createSale() async {
    final products = _controller.products;
    if (products.isEmpty) {
      _showMessage('Add a product before recording a sale.');
      return;
    }
    final sale = await showDialog<SaleDraftModel>(
      context: context,
      builder: (context) => SaleFormDialog(products: products),
    );
    if (sale == null) return;
    try {
      await _controller.recordSale(sale);
      _showMessage('Sale recorded and inventory updated.');
    } on LocalDataException catch (error) {
      _showMessage(error.message);
    } on PlatformException catch (error) {
      _showMessage('Could not record sale: ${error.message ?? error.code}');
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
        final transactions = _controller.visibleTransactions;
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _SalesMetric(
                        label: 'Transactions',
                        value: _controller.summary.transactionCount,
                        icon: Icons.credit_card_outlined,
                        iconColor: Color(0xFF7442A6),
                        iconBackground: Color(0xFFF1EAF8),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _SalesMetric(
                        label: 'Avg. order',
                        value: _controller.summary.averageOrder,
                        icon: Icons.monetization_on_outlined,
                        iconColor: Color(0xFF168C65),
                        iconBackground: Color(0xFFE5F6EF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              sliver: SliverToBoxAdapter(child: _buildTransactionsHeading()),
            ),
            if (transactions.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'No transactions found',
                    style: TextStyle(color: Color(0xFF857C8D)),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: EdgeInsets.only(
                        bottom: index == transactions.length - 1 ? 0 : 10,
                      ),
                      child: _TransactionCard(transaction: transactions[index]),
                    ),
                    childCount: transactions.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 76)),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 310,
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
            left: 18,
            right: 4,
            top: 95,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 24,
            child: Text(
              'Sales',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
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
                if (value == 'supply') widget.onNavigateSupply();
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
                PopupMenuItem(value: 'sales', child: Text('Sales')),
              ],
            ),
          ),
          Positioned(
            left: 34,
            right: 20,
            top: 108,
            child: _buildSalesSummary(_controller.summary),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesSummary(SalesSummaryModel summary) {
    return Container(
      height: 181,
      padding: const EdgeInsets.fromLTRB(22, 20, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF792F), Color(0xFFF45A00)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF45A00).withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's total sales",
            style: TextStyle(color: Colors.white, fontSize: 10),
          ),
          const SizedBox(height: 7),
          Text(
            summary.totalSales,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.north_east_rounded,
                size: 12,
                color: Colors.white,
              ),
              const SizedBox(width: 3),
              Text(
                '${summary.growth} from yesterday',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            height: 39,
            child: ElevatedButton.icon(
              onPressed: _createSale,
              icon: const Icon(
                Icons.shopping_cart_outlined,
                size: 17,
                color: AppColors.primaryDark,
              ),
              label: const Text(
                'New sale',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _controller.summary.dateLabel,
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
                'Recent transactions',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            PopupMenuButton<bool>(
              tooltip: 'Filter transactions',
              initialValue: _controller.highValueOnly,
              onSelected: _controller.setHighValueOnly,
              padding: EdgeInsets.zero,
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_alt_outlined,
                    color: Color(0xFF6840A0),
                    size: 16,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _controller.highValueOnly ? '\$300+' : 'Filter',
                    style: const TextStyle(
                      color: Color(0xFF6840A0),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: false, child: Text('All transactions')),
                PopupMenuItem(value: true, child: Text('\$300 and above')),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _SalesMetric extends StatelessWidget {
  const _SalesMetric({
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
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFF0EDF2)),
        borderRadius: BorderRadius.circular(14),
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
          const SizedBox(width: 8),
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
                    fontSize: 14,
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

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF28153C).withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEFE5),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Color(0xFFFF6B24),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.customer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF292130),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '#${transaction.reference} · ${transaction.time} · '
                  '${transaction.itemCount} items',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF8A8291), fontSize: 8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '\$${transaction.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
