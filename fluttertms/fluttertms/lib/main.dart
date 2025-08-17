import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tender_management/models/tender.dart';
import 'package:tender_management/providers/bid_provider.dart';
import 'package:tender_management/providers/category_provider.dart';
import 'package:tender_management/providers/location_provider.dart';
import 'package:tender_management/providers/payment_provider.dart';
import 'package:tender_management/providers/source_provider.dart';
import 'package:tender_management/providers/tender_provider.dart';
import 'package:tender_management/providers/work_order_provider.dart';
import 'package:tender_management/providers/work_progress_provider.dart';

import 'package:tender_management/screens/bidding.dart';
import 'package:tender_management/screens/tender_list.dart';
import 'package:tender_management/screens/user.dart';
import 'package:tender_management/screens/workorder.dart';

import 'providers/auth_provider.dart';
import 'screens/auth_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => SourceProvider()),
        ChangeNotifierProvider(create: (_) => TenderProvider()),
        ChangeNotifierProvider(create: (_) => BidProvider()),
        ChangeNotifierProvider(create: (_) => WorkOrderProvider()),
        ChangeNotifierProvider(create: (_) => WorkProgressProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tender Management System',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const AuthScreen(), // Start with AuthScreen
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/userDashboard':
            return MaterialPageRoute(builder: (_) => const UserDashboard());
          case '/tenderList':
            return MaterialPageRoute(builder: (_) => const TenderListScreen());
          case '/bidding':
            final tender = settings.arguments as Tender?;
            if (tender != null) {
              return MaterialPageRoute(
                builder: (_) => BiddingScreen(tender: tender),
              );
            }
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Error')),
                body: const Center(
                  child: Text('No Tender selected for bidding'),
                ),
              ),
            );
          case '/workOrders':
            return MaterialPageRoute(builder: (_) => const WorkOrderScreen());
          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Not Found')),
                body: const Center(child: Text('Page not found')),
              ),
            );
        }
      },
    );
  }
}
