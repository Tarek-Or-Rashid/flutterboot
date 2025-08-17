import 'package:flutter/material.dart';
import 'package:tender_management/models/payment.dart';
import 'package:tender_management/services/payment_service.dart';


class PaymentProvider extends ChangeNotifier {
  PaymentService _service = PaymentService();
  Payment? latestPayment;

  Future<void> fetchLatestPayment() async {
    try {
      latestPayment = await _service.getLatestPayment();
      notifyListeners();
    } catch (e) {
      print('Error fetching latest payment: $e');
    }
  }

  Future<void> submitPayment(Payment payment) async {
    try {
      await _service.makePayment(payment);
      await fetchLatestPayment();
    } catch (e) {
      print('Payment error: $e');
      rethrow;
    }
  }
}
