import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/app_colors.dart';
import '../controller/account_controller.dart';
import '../controller/reports_controller.dart';
import '../model/report_model.dart';
import 'notifications_view.dart';
import '../widgets/profile_page_header.dart';

class ReportsView extends StatefulWidget {
  const ReportsView({
    super.key,
    required this.onNavigateHome,
    required this.onNavigateProducts,
    required this.onNavigateSupply,
    required this.onNavigateSales,
    required this.onNavigateAccount,
  });

  final VoidCallback onNavigateHome;
  final VoidCallback onNavigateProducts;
  final VoidCallback onNavigateSupply;
  final VoidCallback onNavigateSales;
  final VoidCallback onNavigateAccount;

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  final ReportsController _controller = ReportsController();
  final AccountController _accountController = AccountController();

  ReportPeriodModel get _data => _controller.selectedData;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _controller.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      await _accountController.loadProfile();
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          'Could not load account profile: ${error.message ?? error.code}',
        );
      }
    } on FormatException catch (error) {
      if (mounted) {
        _showMessage('Local account data is invalid: ${error.message}');
      }
    } on FileSystemException catch (error) {
      if (mounted) {
        _showMessage('Could not load profile photo: ${error.message}');
      }
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message.toString());
    }
  }

  void _openNotifications() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const NotificationsView()));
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
          SliverToBoxAdapter(
            child: AnimatedBuilder(
              animation: _accountController,
              builder: (context, _) => ProfilePageHeader(
                eyebrow: 'PERFORMANCE ANALYTICS',
                title: 'Reports & Insights',
                profile: _accountController.profile,
                onNotifications: _openNotifications,
                onProfileTap: widget.onNavigateAccount,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: _buildPeriodSelector(),
            ),
          ),
          SliverToBoxAdapter(child: _buildChartAndMetrics()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            sliver: SliverToBoxAdapter(child: _buildTopPerformersHeading()),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(child: _buildBestSellers()),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 76)),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFECEAF0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: ReportPeriod.values.map((period) {
          final selected = period == _controller.selectedPeriod;
          return Expanded(
            child: GestureDetector(
              onTap: () => _controller.selectPeriod(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.primaryDark.withValues(alpha: 0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  period.label,
                  style: TextStyle(
                    color: selected
                        ? AppColors.primaryDark
                        : const Color(0xFF807889),
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChartAndMetrics() {
    return SizedBox(
      height: 393,
      child: Stack(
        children: [
          Positioned(left: 16, right: 16, top: 0, child: _buildRevenueChart()),
          Positioned(
            left: 20,
            right: 20,
            top: 255,
            child: Row(
              children: [
                Expanded(
                  child: _PerformanceMetric(
                    label: 'Net sales',
                    value: _data.netSales,
                    change: _data.netSalesGrowth,
                    icon: Icons.shopping_bag_outlined,
                    iconColor: const Color(0xFFFF6B24),
                    iconBackground: const Color(0xFFFFEFE5),
                    positive: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PerformanceMetric(
                    label: 'Units sold',
                    value: _data.unitsSold,
                    change: _data.unitsGrowth,
                    icon: Icons.inventory_2_outlined,
                    iconColor: const Color(0xFF7442A6),
                    iconBackground: const Color(0xFFF1EAF8),
                    positive: false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    return Container(
      height: 270,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total revenue',
                      style: TextStyle(color: Color(0xFF857C8D), fontSize: 9),
                    ),
                    const SizedBox(height: 5),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        _data.revenue,
                        key: ValueKey(_controller.selectedPeriod),
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F6EF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.north_east_rounded,
                      color: Color(0xFF168C65),
                      size: 11,
                    ),
                    Text(
                      _data.growth,
                      style: const TextStyle(
                        color: Color(0xFF168C65),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(_data.values.length, (index) {
                final value = _data.values[index];
                final isHighlighted = index == _data.values.length - 2;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: double.infinity,
                              height: value * 1.42,
                              decoration: BoxDecoration(
                                color: isHighlighted
                                    ? const Color(0xFFFF6B0A)
                                    : const Color(0xFFE2DBEA),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          _data.labels[index],
                          style: const TextStyle(
                            color: Color(0xFF8A8291),
                            fontSize: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopPerformersHeading() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TOP PERFORMERS',
          style: TextStyle(
            color: Color(0xFFFF6B24),
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Best selling products',
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildBestSellers() {
    final sellers = _controller.bestSellers;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(sellers.length, (index) {
          final seller = sellers[index];
          return Column(
            children: [
              _BestSellerRow(seller: seller),
              if (index < sellers.length - 1)
                const Divider(height: 1, color: Color(0xFFF0EDF2)),
            ],
          );
        }),
      ),
    );
  }
}

class _PerformanceMetric extends StatelessWidget {
  const _PerformanceMetric({
    required this.label,
    required this.value,
    required this.change,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.positive,
  });

  final String label;
  final String value;
  final String change;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final trendColor = positive
        ? const Color(0xFF168C65)
        : const Color(0xFFE24A54);

    return Container(
      height: 138,
      padding: const EdgeInsets.fromLTRB(14, 13, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const Spacer(),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF857C8D), fontSize: 9),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(
                positive ? Icons.north_east_rounded : Icons.south_east_rounded,
                color: trendColor,
                size: 11,
              ),
              Text(
                ' $change',
                style: TextStyle(
                  color: trendColor,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BestSellerRow extends StatelessWidget {
  const _BestSellerRow({required this.seller});

  final BestSellerModel seller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          SizedBox(
            width: 18,
            child: Text(
              seller.rank,
              style: const TextStyle(
                color: Color(0xFF6D6477),
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.asset(
              seller.image,
              width: 36,
              height: 36,
              fit: BoxFit.cover,
              semanticLabel: seller.name,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seller.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF292130),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  seller.units,
                  style: const TextStyle(color: Color(0xFF8A8291), fontSize: 8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            seller.revenue,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
