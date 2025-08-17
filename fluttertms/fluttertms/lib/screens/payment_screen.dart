import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int? tenderId;
  int? bidId;
  String? bidderName;
  double? amount;

  bool _isLoading = true;
  bool _isSubmitting = false;

  String paymentMethod = 'bank';
  String? mobilePaymentMethod;

  final _accountController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _mobileNumberController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  Future<void> _loadBidInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final paymentDataStr = prefs.getString('paymentData');

    if (paymentDataStr != null) {
      final paymentData = jsonDecode(paymentDataStr);
      setState(() {
        tenderId = paymentData['tenderId'];
        bidId = paymentData['bidId'];
        bidderName = paymentData['bidderName'];
        amount = paymentData['Amount'];
        _isLoading = false;
      });
    }
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final payment = {
      "tenderId": tenderId,
      "bidId": bidId,
      "bidderName": bidderName,
      "amount": amount,
      "paymentMethod": paymentMethod,
      "mobilePaymentMethod": paymentMethod == 'mobile'
          ? mobilePaymentMethod
          : null,
      "accountNumber": paymentMethod == 'bank' ? _accountController.text : null,
      "cardNumber": paymentMethod == 'card' ? _cardNumberController.text : null,
      "expiryDate": paymentMethod == 'card' ? _expiryController.text : null,
      "cvv": paymentMethod == 'card' ? _cvvController.text : null,
      "mobileNumber": paymentMethod == 'mobile'
          ? _mobileNumberController.text
          : null,
    };

    try {
      var uri = Uri.parse('http://localhost:8080/api/payments');
      var response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payment),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Payment successful!")));

        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('paymentData');

        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Payment failed: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadBidInfo();
  }

  @override
  void dispose() {
    _accountController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _mobileNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: Colors.green.shade700,
      ),
      body: _isLoading || _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pay 20% for bid: \$${amount?.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 20),
                      const Text('Select Payment Method'),
                      ListTile(
                        title: const Text('Bank Transfer'),
                        leading: Radio<String>(
                          value: 'bank',
                          groupValue: paymentMethod,
                          onChanged: (val) {
                            setState(() => paymentMethod = val!);
                          },
                        ),
                      ),
                      ListTile(
                        title: const Text('Credit/Debit Card'),
                        leading: Radio<String>(
                          value: 'card',
                          groupValue: paymentMethod,
                          onChanged: (val) {
                            setState(() => paymentMethod = val!);
                          },
                        ),
                      ),
                      ListTile(
                        title: const Text('Mobile Payment'),
                        leading: Radio<String>(
                          value: 'mobile',
                          groupValue: paymentMethod,
                          onChanged: (val) {
                            setState(() => paymentMethod = val!);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (paymentMethod == 'bank')
                        TextFormField(
                          controller: _accountController,
                          decoration: const InputDecoration(
                            labelText: 'Bank Account Number *',
                          ),
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                      if (paymentMethod == 'card') ...[
                        TextFormField(
                          controller: _cardNumberController,
                          decoration: const InputDecoration(
                            labelText: 'Card Number *',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                        TextFormField(
                          controller: _expiryController,
                          decoration: const InputDecoration(
                            labelText: 'Expiry Date *',
                          ),
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                        TextFormField(
                          controller: _cvvController,
                          decoration: const InputDecoration(labelText: 'CVV *'),
                          keyboardType: TextInputType.number,
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                      ],
                      if (paymentMethod == 'mobile') ...[
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Select Mobile Payment Method *',
                          ),
                          value: mobilePaymentMethod,
                          items: const [
                            DropdownMenuItem(
                              value: 'bKash',
                              child: Text('bKash'),
                            ),
                            DropdownMenuItem(
                              value: 'Nagad',
                              child: Text('Nagad'),
                            ),
                            DropdownMenuItem(
                              value: 'Rocket',
                              child: Text('Rocket'),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() => mobilePaymentMethod = val);
                          },
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                        TextFormField(
                          controller: _mobileNumberController,
                          decoration: const InputDecoration(
                            labelText: 'Mobile Number *',
                          ),
                          keyboardType: TextInputType.phone,
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submitPayment,
                          child: const Text('Submit Payment'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
