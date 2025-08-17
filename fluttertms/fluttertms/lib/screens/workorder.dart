// workorder.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// WorkOrder Model
class WorkOrder {
  final int id;
  final int bidId;
  final int tenderId;
  final String bidderName;
  final String contactNumber;
  final String email;
  final DateTime workOrderDate;

  WorkOrder({
    required this.id,
    required this.bidId,
    required this.tenderId,
    required this.bidderName,
    required this.contactNumber,
    required this.email,
    required this.workOrderDate,
  });

  factory WorkOrder.fromJson(Map<String, dynamic> json) {
    return WorkOrder(
      id: json['id'],
      bidId: json['bidId'],
      tenderId: json['tenderId'],
      bidderName: json['bidderName'],
      contactNumber: json['contactNumber'],
      email: json['email'],
      workOrderDate: DateTime.parse(json['workOrderDate']),
    );
  }
}

// WorkOrder Screen
class WorkOrderScreen extends StatefulWidget {
  final int? bidId;
  final int? tenderId;

  const WorkOrderScreen({Key? key, this.bidId, this.tenderId})
    : super(key: key);

  @override
  State<WorkOrderScreen> createState() => _WorkOrderScreenState();
}

class _WorkOrderScreenState extends State<WorkOrderScreen>
    with SingleTickerProviderStateMixin {
  List<WorkOrder> workOrders = [];
  List<dynamic> acceptedBids = [];
  bool isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    if (widget.bidId != null) {
      createWorkOrderFromBid(widget.bidId!);
    } else {
      loadWorkOrders();
      loadAcceptedBids();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadWorkOrders() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8080/api/workorders/all'),
      );
      if (response.statusCode == 200) {
        setState(() {
          workOrders = (json.decode(response.body) as List)
              .map((wo) => WorkOrder.fromJson(wo))
              .toList();
        });
      } else {
        throw Exception('Failed to load work orders');
      }
    } catch (e) {
      _showSnackBar('Failed to load work orders: $e', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> loadAcceptedBids() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8080/api/bids'),
      );
      if (response.statusCode == 200) {
        final allBids = json.decode(response.body) as List;
        setState(() {
          acceptedBids = allBids
              .where((bid) => bid['status'] == 'ACCEPTED')
              .toList();
        });
      }
    } catch (e) {
      _showSnackBar('Error loading accepted bids: $e', Colors.red);
    }
  }

  Future<void> createWorkOrderFromBid(int bidId) async {
    setState(() => isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('http://localhost:8080/api/workorders/createFromBid/$bidId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        _showSnackBar('✅ Work order created successfully!', Colors.green);
        await loadWorkOrders();
        await loadAcceptedBids();
      } else {
        throw Exception('Failed to create work order');
      }
    } catch (e) {
      _showSnackBar('❌ Error creating work order: $e', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildAcceptedBidsSection() {
    if (acceptedBids.isEmpty) {
      return Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.info_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'No accepted bids found',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade700,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Accepted Bids (${acceptedBids.length})',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: acceptedBids.length,
              itemBuilder: (context, index) {
                final bid = acceptedBids[index];
                final hasWorkOrder = workOrders.any(
                  (wo) => wo.bidId == bid['id'],
                );

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: hasWorkOrder
                          ? Colors.blue.shade100
                          : Colors.green.shade100,
                      child: Icon(
                        hasWorkOrder ? Icons.work : Icons.person,
                        color: hasWorkOrder
                            ? Colors.blue.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                    title: Text(
                      bid['bidderName'] ?? 'Unknown Bidder',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tender ID: ${bid['tenderId']}'),
                        Text(
                          'Amount: \$${bid['amount']?.toStringAsFixed(2) ?? '0.00'}',
                        ),
                        Text('Email: ${bid['email'] ?? 'N/A'}'),
                        Text('Contact: ${bid['contactNumber'] ?? 'N/A'}'),
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: hasWorkOrder
                                ? Colors.blue.shade100
                                : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            hasWorkOrder
                                ? 'Work Order Created'
                                : 'Pending Work Order',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: hasWorkOrder
                                  ? Colors.blue.shade800
                                  : Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: hasWorkOrder
                        ? Icon(Icons.check_circle, color: Colors.green.shade600)
                        : ElevatedButton.icon(
                            icon: const Icon(Icons.work, size: 16),
                            label: const Text('Create Work Order'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () => createWorkOrderFromBid(bid['id']),
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkOrdersSection() {
    if (workOrders.isEmpty) {
      return Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.work_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'No work orders found',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.work, color: Colors.blue.shade700, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Work Orders (${workOrders.length})',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: workOrders.length,
              itemBuilder: (context, index) {
                final wo = workOrders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Icon(Icons.work, color: Colors.blue.shade700),
                    ),
                    title: Text(
                      wo.bidderName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tender ID: ${wo.tenderId}'),
                        Text('Bid ID: ${wo.bidId}'),
                        Text('Email: ${wo.email}'),
                        Text('Contact: ${wo.contactNumber}'),
                        Text(
                          'Date: ${wo.workOrderDate.toLocal().toIso8601String().split('T').first}',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Orders'),
        backgroundColor: Colors.teal,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    _buildAcceptedBidsSection(),
                    const SizedBox(height: 24),
                    _buildWorkOrdersSection(),
                  ],
                ),
              ),
            ),
    );
  }
}
