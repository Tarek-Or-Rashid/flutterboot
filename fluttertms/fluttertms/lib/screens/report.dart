import 'dart:math';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Demo Tender Model
class Tender {
  final String name;
  final double budget;
  final double bid;

  Tender({required this.name, required this.budget, required this.bid});

  double get profit => bid - budget;
}

class FinalReportScreen extends StatelessWidget {
  FinalReportScreen({Key? key}) : super(key: key);

  final Random _random = Random();

  // ----------------
  // Generate Demo Data
  // ----------------
  late final List<Tender> tenders = List.generate(
    10,
    (index) {
      double budget = 500000;
      double profit = (2000 + _random.nextInt(8000)).toDouble(); // 2000–10000
      return Tender(name: 'Tender ${index + 1}', budget: budget, bid: budget + profit);
    },
  );

  double get totalBudget => tenders.fold(0, (sum, t) => sum + t.budget);
  double get totalBid => tenders.fold(0, (sum, t) => sum + t.bid);
  double get totalProfit => tenders.fold(0, (sum, t) => sum + t.profit);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tender Report'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ----------------
            // Total Summary Cards
            // ----------------
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: [
                  ReportCard(title: 'Total Budget', value: '\$${totalBudget.toStringAsFixed(0)}'),
                  ReportCard(title: 'Total Bid', value: '\$${totalBid.toStringAsFixed(0)}'),
                  ReportCard(title: 'Total Profit', value: '\$${totalProfit.toStringAsFixed(0)}'),
                ].animate().fadeIn(duration: 600.ms).slideY(begin: 0.3),
              ),
            ),
            const SizedBox(height: 30),

            // ----------------
            // Tender-wise Table
            // ----------------
            Center(
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Tender Details',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Tender')),
                            DataColumn(label: Text('Budget')),
                            DataColumn(label: Text('Bid')),
                            DataColumn(label: Text('Profit')),
                          ],
                          rows: tenders
                              .map(
                                (t) => DataRow(
                                  cells: [
                                    DataCell(Text(t.name)),
                                    DataCell(Text('\$${t.budget.toStringAsFixed(0)}')),
                                    DataCell(Text('\$${t.bid.toStringAsFixed(0)}')),
                                    DataCell(Text('\$${t.profit.toStringAsFixed(0)}')),
                                  ],
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // ----------------
            // Tender-wise Profit Chart
            // ----------------
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Tender-wise Profit',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: SfCartesianChart(
                        primaryXAxis: CategoryAxis(),
                        primaryYAxis: NumericAxis(title: AxisTitle(text: 'Profit Amount')),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <ColumnSeries<Tender, String>>[
                          ColumnSeries<Tender, String>(
                            dataSource: tenders,
                            xValueMapper: (Tender t, _) => t.name,
                            yValueMapper: (Tender t, _) => t.profit,
                            dataLabelSettings: const DataLabelSettings(isVisible: true),
                            color: Colors.deepOrange, // changed color
                            width: 0.5, // reduced column width
                            animationDuration: 1000,
                          ),
                        ],
                      ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------
// Reusable Card Widget
// -------------------
class ReportCard extends StatelessWidget {
  final String title;
  final String value;
  const ReportCard({Key? key, required this.title, required this.value}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        color: Colors.teal[50],
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
            ],
          ),
        ),
      ),
    );
  }
}
