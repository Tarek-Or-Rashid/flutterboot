import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tender_management/providers/tender_provider.dart';
import 'package:tender_management/providers/work_progress_provider.dart';
import 'package:tender_management/screens/work_progress_screen.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final tenders = context.watch<TenderProvider>().tenders.length;
    final progress = context.watch<WorkProgressProvider>().progressList.length;
    const pending = 2;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.teal.shade400,
        title: const Text(
          "📊 Dashboard",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            FadeInDown(
              duration: const Duration(milliseconds: 700),
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                color: Colors.teal.shade400,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.handshake, color: Colors.white, size: 32),
                      SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          "Welcome to Tender Management System",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.1,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pie Chart Section
            BounceInDown(
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 260,
                    child: PieChart(
                      PieChartData(
                        sections: _getPieSections(tenders, progress, pending),
                        sectionsSpace: 3,
                        centerSpaceRadius: 55,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Quick Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statCard("Tenders", tenders, Colors.teal),
                _statCard("Progress", progress, Colors.purple),
                _statCard("Pending", pending, Colors.orange),
              ],
            ),
            const SizedBox(height: 25),

            // Dashboard Cards Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 800 ? 2 : 1,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 1.15,
              children: [
                _dashboardCard(
                  context,
                  icon: Icons.description,
                  title: "Available Tenders",
                  count: tenders,
                  color1: Colors.teal,
                  color2: Colors.teal.shade300,
                  onTap: () => Navigator.pushNamed(context, '/tenderList'),
                ),
                _dashboardCard(
                  context,
                  icon: Icons.assignment_turned_in,
                  title: "My Awards",
                  count: 5,
                  color1: Colors.green,
                  color2: Colors.green.shade400,
                  onTap: () => Navigator.pushNamed(context, '/workOrders'),
                ),
                _dashboardCard(
                  context,
                  icon: Icons.bar_chart,
                  title: "Work Progress",
                  count: progress,
                  color1: Colors.purple,
                  color2: Colors.purple.shade300,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WorkProgressScreen(),
                    ),
                  ),
                ),
                _dashboardCard(
                  context,
                  icon: Icons.pending_actions,
                  title: "Pending Submissions",
                  count: pending,
                  color1: Colors.orange,
                  color2: Colors.orange.shade400,
                  onTap: () => Navigator.pushNamed(context, '/bidding'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Pie sections
  List<PieChartSectionData> _getPieSections(
    int tenders,
    int progress,
    int pending,
  ) {
    return [
      PieChartSectionData(
        color: Colors.teal,
        value: tenders.toDouble(),
        title: "$tenders\nTenders",
        radius: 60,
        titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      PieChartSectionData(
        color: Colors.purple,
        value: progress.toDouble(),
        title: "$progress\nProgress",
        radius: 60,
        titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      PieChartSectionData(
        color: Colors.orange,
        value: pending.toDouble(),
        title: "$pending\nPending",
        radius: 60,
        titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    ];
  }

  // Stat small cards
  Widget _statCard(String title, int value, Color color) {
    return FadeInUp(
      child: Container(
        width: 90,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.85), color.withOpacity(0.65)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              "$value",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dashboard big cards
  Widget _dashboardCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required int count,
    required Color color1,
    required Color color2,
    VoidCallback? onTap,
  }) {
    return BounceInUp(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color1.withOpacity(0.9), color2.withOpacity(0.9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color1.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 44, color: Colors.white),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  "$count",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Drawer
  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: const Text("User"),
            accountEmail: const Text("user@example.com"),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal, Colors.green],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 43, color: Colors.teal),
            ),
          ),
          _drawerItem(
            context,
            icon: Icons.dashboard,
            title: "Dashboard",
            onTap: () => Navigator.pop(context),
          ),
          _drawerItem(
            context,
            icon: Icons.description,
            title: "Tender List",
            onTap: () => Navigator.pushNamed(context, '/tenderList'),
          ),
          _drawerItem(
            context,
            icon: Icons.pending_actions,
            title: "Bidding",
            onTap: () => Navigator.pushNamed(context, '/bidding'),
          ),
          _drawerItem(
            context,
            icon: Icons.assignment_turned_in,
            title: " Awards",
            onTap: () => Navigator.pushNamed(context, '/workOrders'),
          ),
          _drawerItem(
            context,
            icon: Icons.bar_chart,
            title: "Work Progress",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WorkProgressScreen()),
              );
            },
          ),
          const Divider(height: 12, thickness: 1.2),
          _drawerItem(
            context,
            icon: Icons.logout,
            title: "Logout",
            onTap: () {},
            color: Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.teal),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
