import 'package:flutter/material.dart';

import '../const/app_colors.dart';
import '../controller/dashboard_controller.dart';
import '../controller/home_controller.dart';
import '../model/dashboard_model.dart';
import 'account_view.dart';
import 'products_view.dart';
import 'reports_view.dart';
import 'sales_view.dart';
import 'supply_restock_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final HomeController _controller = HomeController();
  final DashboardController _dashboardController = DashboardController();

  static const _metricIcons = [
    Icons.attach_money_rounded,
    Icons.shopping_bag_outlined,
    Icons.inventory_2_outlined,
    Icons.people_outline_rounded,
  ];
  static const _metricColors = [
    Color(0xFFFF6B24),
    Color(0xFF7442A6),
    Color(0xFF1983BE),
    Color(0xFF168C65),
  ];
  static const _metricBackgrounds = [
    Color(0xFFFFEFE5),
    Color(0xFFF1EAF8),
    Color(0xFFE5F4FB),
    Color(0xFFE5F6EF),
  ];
  static const _shortcutIcons = [
    Icons.shopping_cart_outlined,
    Icons.add_rounded,
    Icons.local_shipping_outlined,
    Icons.bar_chart_rounded,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        backgroundColor: const Color(0xFFFCFBFD),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: _buildSelectedTab()),
              _buildBottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedTab() {
    switch (_controller.selectedTabIndex) {
      case 1:
        return ProductsView(onNavigateHome: () => _controller.selectTab(0));
      case 2:
        return SupplyRestockView(
          onNavigateHome: () => _controller.selectTab(0),
          onNavigateProducts: () => _controller.selectTab(1),
        );
      case 3:
        return SalesView(
          onNavigateHome: () => _controller.selectTab(0),
          onNavigateProducts: () => _controller.selectTab(1),
          onNavigateSupply: () => _controller.selectTab(2),
        );
      case 4:
        return ReportsView(
          onNavigateHome: () => _controller.selectTab(0),
          onNavigateProducts: () => _controller.selectTab(1),
          onNavigateSupply: () => _controller.selectTab(2),
          onNavigateSales: () => _controller.selectTab(3),
          onNavigateAccount: () => _controller.selectTab(5),
        );
      case 5:
        return AccountView(
          onNavigateHome: () => _controller.selectTab(0),
          onNavigateProducts: () => _controller.selectTab(1),
          onNavigateSupply: () => _controller.selectTab(2),
          onNavigateSales: () => _controller.selectTab(3),
          onNavigateReports: () => _controller.selectTab(4),
          onSignOut: widget.onSignOut,
        );
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final metrics = _dashboardController.metrics;
    final shortcuts = _dashboardController.shortcuts;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildWelcomeCard()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          sliver: SliverToBoxAdapter(child: _buildSummaryHeading()),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _MetricCard(
                metric: metrics[index],
                icon: _metricIcons[index],
                color: _metricColors[index],
                backgroundColor: _metricBackgrounds[index],
              ),
              childCount: metrics.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 66,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _ShortcutCard(
                shortcut: shortcuts[index],
                icon: _shortcutIcons[index],
                onTap: () => _controller.selectTab(const [3, 1, 2, 4][index]),
              ),
              childCount: shortcuts.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 118,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          sliver: SliverToBoxAdapter(child: _buildQuickActionsHeading()),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      height: 185,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF32164B), Color(0xFF1F0D32), Color(0xFF1A0B2B)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -12,
            child: Container(
              width: 180,
              height: 180,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x99BC5728), Color(0x001A0B2B)],
                ),
              ),
            ),
          ),
          Positioned(
            right: -32,
            bottom: -92,
            child: Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.04),
                  width: 14,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF6B24),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Business overview',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Everything is running\nsmoothly.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.08,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your sales are up 18.2% from last week.',
                  style: TextStyle(color: Color(0xFFC9BED1), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AT A GLANCE',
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
                'Business summary',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _controller.selectTab(4),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF6840A0),
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                children: [
                  Text(
                    'View reports',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 17),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionsHeading() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SHORTCUTS',
          style: TextStyle(
            color: Color(0xFFFF6B24),
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Quick actions',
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

  Widget _buildBottomNavigation() {
    const icons = [
      Icons.home_outlined,
      Icons.inventory_2_outlined,
      Icons.hub_outlined,
      Icons.shopping_cart_outlined,
      Icons.bar_chart_rounded,
      Icons.person_outline_rounded,
    ];
    const labels = [
      'Home',
      'Products',
      'Supply',
      'Sales',
      'Analytics',
      'Account',
    ];

    return Container(
      height: 62,
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF2A153D),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(icons.length, (index) {
          final isSelected = _controller.selectedTabIndex == index;
          return IconButton(
            tooltip: labels[index],
            onPressed: () => _controller.selectTab(index),
            style: IconButton.styleFrom(
              backgroundColor: isSelected
                  ? const Color(0xFFFF6B24)
                  : Colors.transparent,
              foregroundColor: isSelected
                  ? Colors.white
                  : const Color(0xFF9C8BA9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              fixedSize: const Size(40, 42),
              padding: EdgeInsets.zero,
            ),
            icon: Icon(icons[index], size: 19),
          );
        }),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.metric,
    required this.icon,
    required this.color,
    required this.backgroundColor,
  });

  final DashboardMetric metric;
  final IconData icon;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF28153C).withValues(alpha: 0.04),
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
              color: backgroundColor,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF857C8D),
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  metric.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.shortcut,
    required this.icon,
    required this.onTap,
  });

  final DashboardShortcut shortcut;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFF0EDF2)),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: Colors.white, size: 19),
              ),
              const Spacer(),
              Text(
                shortcut.title,
                style: const TextStyle(
                  color: Color(0xFF241A2D),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                shortcut.subtitle,
                style: const TextStyle(color: Color(0xFF8A8291), fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
