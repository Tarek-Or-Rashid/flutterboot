import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender_management/models/work_order.dart';
import 'package:tender_management/services/workorder.service.dart';

class WorkOrderProvider with ChangeNotifier {
  final WorkOrderService _workOrderService = WorkOrderService();
  
  int? _bidId;
  String _successMessage = '';
  String _errorMessage = '';
  List<WorkOrder> _workOrders = [];
  bool _isLoading = false;

  // Getters
  int? get bidId => _bidId;
  String get successMessage => _successMessage;
  String get errorMessage => _errorMessage;
  List<WorkOrder> get workOrders => _workOrders;
  bool get isLoading => _isLoading;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setSuccessMessage(String message) {
    _successMessage = message;
    _errorMessage = '';
    notifyListeners();
  }

  void _setErrorMessage(String message) {
    _errorMessage = message;
    _successMessage = '';
    notifyListeners();
  }

  void clearMessages() {
    _successMessage = '';
    _errorMessage = '';
    notifyListeners();
  }

  // Load bidId from SharedPreferences and create work order
  Future<void> loadBidIdAndCreateWorkOrder() async {
    _setLoading(true);
    clearMessages();

    try {
      final prefs = await SharedPreferences.getInstance();
      final storedBidId = prefs.getInt('selectedBidId');
      
      if (storedBidId == null) {
        _setErrorMessage('❌ No Bid ID found in storage.');
        _setLoading(false);
        return;
      }

      _bidId = storedBidId;
      print('Loaded Bid ID from storage: $_bidId');

      // Create work order from stored bid ID
      await createWorkOrder();
      
    } catch (e) {
      _setErrorMessage('❌ Error loading bid ID: $e');
      print('Error in loadBidIdAndCreateWorkOrder: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Create work order from bidId
  Future<void> createWorkOrder() async {
    if (_bidId == null || _bidId! <= 0) {
      _setErrorMessage('❌ Invalid Bid ID.');
      return;
    }

    try {
      print('Creating work order for bid ID: $_bidId');
      
      final result = await _workOrderService.createWorkOrderFromBid(_bidId!);
      
      _setSuccessMessage('✅ Work order created successfully!');
      print('Created work order: $result');
      
      // Clear the selectedBidId after success
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('selectedBidId');
      
      // Load all work orders to refresh the list
      await loadAllWorkOrders();
      
    } catch (e) {
      _setErrorMessage('❌ Failed to create work order: $e');
      print('Error creating work order: $e');
      // Still load existing work orders even if creation fails
      await loadAllWorkOrders();
    }
  }

  // Load all work orders
  Future<void> loadAllWorkOrders() async {
    if (!_isLoading) {
      _setLoading(true);
    }
    
    try {
      print('Loading all work orders...');
      final orders = await _workOrderService.getAllWorkOrders();
      _workOrders = orders;
      print('Loaded ${orders.length} work orders');
      
    } catch (e) {
      _setErrorMessage('❌ Failed to load work orders: $e');
      print('Error loading work orders: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load work orders by tender ID
  Future<void> getWorkOrdersByTender(int tenderId) async {
    _setLoading(true);
    try {
      final orders = await _workOrderService.getWorkOrdersByTender(tenderId);
      _workOrders = orders;
    } catch (e) {
      _setErrorMessage('❌ Failed to load work orders for tender: $e');
      print('Error loading work orders for tender: $e');
    } finally {
      _setLoading(false);
    }
  }
}