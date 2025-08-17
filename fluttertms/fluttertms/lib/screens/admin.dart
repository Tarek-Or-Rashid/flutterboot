import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:animate_do/animate_do.dart';
import 'package:tender_management/screens/AdminWalletScreen.dart';
import 'package:tender_management/screens/admin_work_report_screen.dart';
import 'package:tender_management/screens/bid_evaluation_screen.dart';
import 'package:tender_management/screens/category_screen.dart';
import 'package:tender_management/screens/create_tender_screen.dart';
import 'package:tender_management/screens/locationScreen.dart';
import 'package:tender_management/screens/report.dart';
import 'package:tender_management/screens/source_screen.dart';
import 'package:tender_management/screens/userlist.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // Category, Location, Source only in top bar
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Admin Panel"),
          backgroundColor: Colors.teal,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.category), text: "Category"),
              Tab(icon: Icon(Icons.location_on), text: "Location"),
              Tab(icon: Icon(Icons.source), text: "Source"),
            ],
          ),
        ),
        drawer: _buildDrawer(context),
        body: const TabBarView(
          children: [CategoryScreen(), LocationScreen(), SourceScreen()],
        ),
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: const Text("Admin"),
            accountEmail: const Text("admin@example.com"),
            decoration: const BoxDecoration(color: Colors.teal),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Colors.teal),
            ),
          ),
          _drawerItem(
            icon: Icons.dashboard_customize,
            text: "Dashboard",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            ),
          ),
          _drawerItem(
            icon: Icons.add_box,
            text: "Add Tender",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CreateTenderScreen()),
            ),
          ),
          _drawerItem(
            icon: Icons.assignment,
            text: "Submitted Bid",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BidEvaluationScreen()),
            ),
          ),
          _drawerItem(
            icon: Icons.analytics,
            text: "Progress Report",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AdminWorkReportScreen()),
            ),
          ),
          _drawerItem(
            icon: Icons.analytics,
            text: "wallet",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AdminWalletScreen()),
            ),
          ),
          _drawerItem(
            icon: Icons.people_alt, // different icon for User List
            text: "User List",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => UserListScreen()),
            ),
          ),
          _drawerItem(
            icon: Icons.bar_chart, // different icon for Final Report
            text: "Final Report",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FinalReportScreen()),
            ),
          ),

          const Divider(),
          _drawerItem(
            icon: Icons.logout,
            text: "Logout",
            onTap: () {
              // TODO: Implement logout
            },
          ),
        ],
      ),
    );
  }

  ListTile _drawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: onTap,
    );
  }
}

// DashboardScreen with Pie Chart + Stat Cards
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Map<String, double> dataMap = {
      "Users": 15,
      "Tenders": 10,
      "Awarded": 7,
      "Pending": 5,
      "Reports": 3,
    };

    Map<String, Color> colorMap = {
      "Users": Colors.orange,
      "Tenders": Colors.teal,
      "Awarded": Colors.green,
      "Pending": Colors.red,
      "Reports": Colors.purple,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: Colors.teal,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWide = constraints.maxWidth > 800;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  "Tender Management Summary",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),
                Center(
                  child: PieChart(
                    dataMap: dataMap,
                    animationDuration: const Duration(milliseconds: 800),
                    chartRadius: isWide
                        ? constraints.maxWidth / 4
                        : constraints.maxWidth / 2.2,
                    colorList: colorMap.values.toList(),
                    chartType: ChartType.ring,
                    ringStrokeWidth: 36,
                    legendOptions: const LegendOptions(
                      showLegends: true,
                      legendTextStyle: TextStyle(fontWeight: FontWeight.bold),
                      legendPosition: LegendPosition.right,
                    ),
                    chartValuesOptions: const ChartValuesOptions(
                      showChartValuesInPercentage: true,
                      showChartValuesOutside: true,
                      decimalPlaces: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: dataMap.keys.map((key) {
                    return ZoomIn(
                      duration: const Duration(milliseconds: 500),
                      child: _dashboardStatCard(
                        icon: _iconForKey(key),
                        title: key,
                        count: dataMap[key]!.toInt(),
                        color: colorMap[key]!,
                        width: isWide ? 180 : 140,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _iconForKey(String key) {
    switch (key) {
      case "Users":
        return Icons.people_alt;
      case "Tenders":
        return Icons.file_copy;
      case "Awarded":
        return Icons.emoji_events;
      case "Pending":
        return Icons.hourglass_bottom;
      case "Reports":
        return Icons.bar_chart_rounded;
      default:
        return Icons.info_outline;
    }
  }

  Widget _dashboardStatCard({
    required IconData icon,
    required String title,
    required int count,
    required Color color,
    required double width,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: color.withOpacity(0.9),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "$count",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
