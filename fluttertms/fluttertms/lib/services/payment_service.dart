import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tender_management/models/payment.dart';


class PaymentService {
  final String baseUrl = 'http://localhost:8080/api/payments';

  Future<Payment> makePayment(Payment payment) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payment.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Payment.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Payment failed');
    }
  }

  Future<Payment> getLatestPayment() async {
    final response = await http.get(Uri.parse('$baseUrl/latest'));

    if (response.statusCode == 200) {
      return Payment.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch latest payment');
    }
  }
}
