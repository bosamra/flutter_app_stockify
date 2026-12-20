enum ReportPeriod {
  week('Week'),
  month('Month'),
  quarter('Quarter'),
  year('Year');

  const ReportPeriod(this.label);

  final String label;
}

class ReportPeriodModel {
  const ReportPeriodModel({
    required this.revenue,
    required this.growth,
    required this.netSales,
    required this.netSalesGrowth,
    required this.unitsSold,
    required this.unitsGrowth,
    required this.labels,
    required this.values,
  });

  final String revenue;
  final String growth;
  final String netSales;
  final String netSalesGrowth;
  final String unitsSold;
  final String unitsGrowth;
  final List<String> labels;
  final List<double> values;
}

class BestSellerModel {
  const BestSellerModel({
    required this.rank,
    required this.name,
    required this.units,
    required this.revenue,
    required this.image,
  });

  final String rank;
  final String name;
  final String units;
  final String revenue;
  final String image;
}
