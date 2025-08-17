import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tender_management/models/adminwallet.dart';

class AdminWalletService {
  final String baseUrl = 'http://localhost:8080/api/admin-wallet';
  final client = http.Client();

  Future<double> getTotalBalance() async {
    final response = await client.get(
      Uri.parse('$baseUrl/balance'),
    ); // <--- corrected
    if (response.statusCode == 200) {
      return double.parse(response.body);
    } else {
      throw Exception('Failed to load balance');
    }
  }

  Future<AdminWallet> addToWallet(double amount) async {
    final response = await client.post(
      Uri.parse('$baseUrl/credit'), // <--- already correct
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount}),
    );

    if (response.statusCode == 200) {
      return AdminWallet.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add amount');
    }
  }
}
