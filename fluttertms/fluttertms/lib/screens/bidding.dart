import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender_management/models/tender.dart';
import 'package:tender_management/screens/payment_screen.dart';

class BiddingScreen extends StatefulWidget {
  final Tender tender;
  const BiddingScreen({super.key, required this.tender});

  @override
  State<BiddingScreen> createState() => _BiddingScreenState();
}

class _BiddingScreenState extends State<BiddingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bidderNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _amountController = TextEditingController();
  final _remarksController = TextEditingController();

  bool _isSubmitting = false;

  Future<void> _submitBid() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      var uri = Uri.parse('http://localhost:8080/api/bids'); // Backend URL
      var request = http.MultipartRequest('POST', uri);

      // Add form fields
      request.fields['tenderId'] = widget.tender.id.toString();
      request.fields['bidderName'] = _bidderNameController.text;
      request.fields['contactNumber'] = _contactController.text;
      request.fields['email'] = _emailController.text;
      request.fields['amount'] = _amountController.text;
      request.fields['remarks'] = _remarksController.text;

      var response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        final respJson = jsonDecode(respStr);
        final bidId = respJson['id'];
        final bidAmount = double.tryParse(_amountController.text) ?? 0;
        final paymentAmount = bidAmount * 0.2; // 20% payment

        // Save bid/payment info to local storage
        final prefs = await SharedPreferences.getInstance();
        final paymentData = jsonEncode({
          'tenderId': widget.tender.id,
          'bidId': bidId,
          'bidderName': _bidderNameController.text,
          'bidAmount': bidAmount,
          'Amount': paymentAmount,
        });
        await prefs.setString('paymentData', paymentData);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Bid submitted successfully!")),
        );

        // Navigate to PaymentScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PaymentScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit bid: $respStr")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error submitting bid: $e")));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _bidderNameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _amountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bid for "${widget.tender.title}"'),
        backgroundColor: Colors.teal
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isSubmitting
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _bidderNameController,
                        decoration: const InputDecoration(
                          labelText: 'Bidder Name *',
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? 'Required' : null,
                      ),
                      TextFormField(
                        controller: _contactController,
                        decoration: const InputDecoration(
                          labelText: 'Contact Number',
                        ),
                      ),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        validator: (val) {
                          if (val != null && val.isNotEmpty) {
                            final emailRegex = RegExp(r'^\S+@\S+\.\S+$');
                            if (!emailRegex.hasMatch(val))
                              return 'Invalid email';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _amountController,
                        decoration: const InputDecoration(
                          labelText: 'Bid Amount *',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          if (double.tryParse(val) == null)
                            return 'Must be a number';
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _remarksController,
                        decoration: const InputDecoration(labelText: 'Remarks'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitBid,
                          child: const Text('Submit Bid'),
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
