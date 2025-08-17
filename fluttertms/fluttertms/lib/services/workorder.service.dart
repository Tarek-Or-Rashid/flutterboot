import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tender_management/models/work_order.dart';

class WorkOrderService {
  //static const String baseUrl = 'http://10.0.2.2:8080/api/workorders'; // Android emulator এর জন্য
  static const String baseUrl = 'http://localhost:8080/api/workorders'; // iOS simulator এর জন্য

  // Create work order from bid
  Future<WorkOrder> createWorkOrderFromBid(int bidId) async {
    try {
      print('Creating work order for bid ID: $bidId');
      
      final response = await http.post(
        Uri.parse('$baseUrl/createFromBid/$bidId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return WorkOrder.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('Bid not found with ID: $bidId');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Failed to create work order');
      }
    } catch (e) {
      print('Error in createWorkOrderFromBid: $e');
      throw Exception('Network error: $e');
    }
  }

  // Get all work orders
  Future<List<WorkOrder>> getAllWorkOrders() async {
    try {
      print('Fetching all work orders');
      
      final response = await http.get(
        Uri.parse('$baseUrl/all'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => WorkOrder.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load work orders: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getAllWorkOrders: $e');
      throw Exception('Network error: $e');
    }
  }

  // Get work orders by tender ID
  Future<List<WorkOrder>> getWorkOrdersByTender(int tenderId) async {
    try {
      print('Fetching work orders for tender ID: $tenderId');
      
      final response = await http.get(
        Uri.parse('$baseUrl/tender/$tenderId/workorders'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => WorkOrder.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load work orders for tender: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getWorkOrdersByTender: $e');
      throw Exception('Network error: $e');
    }
  }
}