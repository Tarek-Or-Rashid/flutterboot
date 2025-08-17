import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tender_management/models/bid_model.dart';
import 'package:tender_management/models/tender.dart';


class ApiService {
  static const String baseUrl = 'http://localhost:8080/api/bids'; // Change to your backend URL

  Future<List<Tender>> fetchTenders() async {
    final response = await http.get(Uri.parse('$baseUrl/tenders'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Tender.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tenders');
    }
  }

  Future<List<Bid>> fetchBids(int tenderId) async {
    final response = await http.get(Uri.parse('$baseUrl/bids?tenderId=$tenderId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Bid.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load bids');
    }
  }

  Future<bool> updateBidStatus(int bidId, String status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bids/$bidId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'status': status}),
    );
    return response.statusCode == 200;
  }
}
