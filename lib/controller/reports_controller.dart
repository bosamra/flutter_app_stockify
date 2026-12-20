import 'package:flutter/foundation.dart';

import '../const/app_images.dart';
import '../model/report_model.dart';

class ReportsController extends ChangeNotifier {
  static const Map<ReportPeriod, ReportPeriodModel> periodData = {
    ReportPeriod.week: ReportPeriodModel(
      revenue: '\$24,860.40',
      growth: '18.2%',
      netSales: '\$18,240',
      netSalesGrowth: '8.4%',
      unitsSold: '684',
      unitsGrowth: '2.1%',
      labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      values: [48, 65, 54, 82, 72, 100, 89],
    ),
    ReportPeriod.month: ReportPeriodModel(
      revenue: '\$96,840.20',
      growth: '12.6%',
      netSales: '\$72,460',
      netSalesGrowth: '6.8%',
      unitsSold: '2,418',
      unitsGrowth: '4.3%',
      labels: ['W1', 'W2', 'W3', 'W4'],
      values: [55, 76, 64, 100],
    ),
    ReportPeriod.quarter: ReportPeriodModel(
      revenue: '\$284,520.80',
      growth: '21.4%',
      netSales: '\$211,380',
      netSalesGrowth: '11.2%',
      unitsSold: '7,204',
      unitsGrowth: '8.1%',
      labels: ['Apr', 'May', 'Jun'],
      values: [62, 78, 100],
    ),
    ReportPeriod.year: ReportPeriodModel(
      revenue: '\$1,084,260.00',
      growth: '16.8%',
      netSales: '\$812,440',
      netSalesGrowth: '9.6%',
      unitsSold: '28,640',
      unitsGrowth: '7.5%',
      labels: ['Q1', 'Q2', 'Q3', 'Q4'],
      values: [62, 85, 74, 100],
    ),
  };

  static const List<BestSellerModel> _bestSellers = [
    BestSellerModel(
      rank: '1',
      name: 'Studio Headphones',
      units: '184 units sold',
      revenue: '\$12,040',
      image: AppImages.studioHeadphones,
    ),
    BestSellerModel(
      rank: '2',
      name: 'Smartphone Pro',
      units: '142 units sold',
      revenue: '\$8,420',
      image: AppImages.smartphoneBag,
    ),
    BestSellerModel(
      rank: '3',
      name: 'Active Bottle',
      units: '96 units sold',
      revenue: '\$3,280',
      image: AppImages.activeBottle,
    ),
  ];

  ReportPeriod _selectedPeriod = ReportPeriod.week;

  List<BestSellerModel> get bestSellers => _bestSellers;
  ReportPeriod get selectedPeriod => _selectedPeriod;
  ReportPeriodModel get selectedData => periodData[_selectedPeriod]!;

  void selectPeriod(ReportPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    notifyListeners();
  }
}
