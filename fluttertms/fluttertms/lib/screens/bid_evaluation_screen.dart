import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:tender_management/screens/workorder.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TenderPro',
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Roboto'),
      home: BidEvaluationScreen(),
    );
  }
}

class Bid {
  final int? id;
  final int tenderId;
  final String bidderName;
  final String? contactNumber;
  final String? email;
  final double amount;
  final String? status;

  Bid({
    this.id,
    required this.tenderId,
    required this.bidderName,
    this.contactNumber,
    this.email,
    required this.amount,
    this.status,
  });

  factory Bid.fromJson(Map<String, dynamic> json) {
    return Bid(
      id: json['id'],
      tenderId: json['tenderId'],
      bidderName: json['bidderName'],
      contactNumber: json['contactNumber'],
      email: json['email'],
      amount: json['amount']?.toDouble() ?? 0.0,
      status: json['status'],
    );
  }
}

class Tender {
  final int id;
  final String title;

  Tender({required this.id, required this.title});

  factory Tender.fromJson(Map<String, dynamic> json) {
    return Tender(id: json['id'], title: json['title']);
  }
}

class BidEvaluationScreen extends StatefulWidget {
  @override
  _BidEvaluationScreenState createState() => _BidEvaluationScreenState();
}

class _BidEvaluationScreenState extends State<BidEvaluationScreen>
    with SingleTickerProviderStateMixin {
  List<Tender> tenders = [];
  List<Bid> bids = [];
  List<Bid> acceptedBids = [];
  List<Bid> rejectedBids = [];
  int? selectedTenderId;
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
    loadTenders();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadTenders() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8080/api/tenders'),
      );
      if (response.statusCode == 200) {
        setState(() {
          tenders = (json.decode(response.body) as List)
              .map((tender) => Tender.fromJson(tender))
              .toList();
        });
      } else {
        throw Exception('Failed to load tenders');
      }
    } catch (e) {
      _showSnackBar('Failed to load tenders: $e', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> onTenderChange(int? tenderId) async {
    setState(() {
      selectedTenderId = tenderId;
      bids = [];
      acceptedBids = [];
      rejectedBids = [];
      isLoading = true;
    });

    if (tenderId == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('http://localhost:8080/api/bids/tender/$tenderId'),
      );
      if (response.statusCode == 200) {
        final List<Bid> loadedBids = (json.decode(response.body) as List)
            .map((bid) => Bid.fromJson(bid))
            .toList();
        setState(() {
          bids = loadedBids;
          acceptedBids = loadedBids
              .where((bid) => bid.status == 'ACCEPTED')
              .toList();
          rejectedBids = loadedBids
              .where((bid) => bid.status == 'REJECTED')
              .toList();
        });
      } else {
        throw Exception('Failed to load bids');
      }
    } catch (e) {
      _showSnackBar('Failed to load bids: $e', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> acceptBid(int bidId) async {
    if (selectedTenderId == null) return;

    setState(() => isLoading = true);
    try {
      // Accept the selected bid
      final acceptResponse = await http.put(
        Uri.parse('http://localhost:8080/api/bids/$bidId/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': 'ACCEPTED'}),
      );

      if (acceptResponse.statusCode != 200) {
        throw Exception('Failed to accept bid');
      }

      // Reject all other bids
      final otherBids = bids
          .where((bid) => bid.id != bidId && bid.status != 'REJECTED')
          .toList();
      final rejectFutures = otherBids.map(
        (bid) => http.put(
          Uri.parse('http://localhost:8080/api/bids/${bid.id}/status'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'status': 'REJECTED'}),
        ),
      );

      await Future.wait(rejectFutures);
      await onTenderChange(selectedTenderId);
      _showSnackBar('✅ Bid accepted successfully!', Colors.green);
    } catch (e) {
      _showSnackBar('❌ Error accepting bid: $e', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> rejectBid(int bidId) async {
    setState(() => isLoading = true);
    try {
      final response = await http.put(
        Uri.parse('http://localhost:8080/api/bids/$bidId/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': 'REJECTED'}),
      );

      if (response.statusCode == 200) {
        await onTenderChange(selectedTenderId);
        _showSnackBar('✅ Bid rejected successfully!', Colors.orange);
      } else {
        throw Exception('Failed to reject bid');
      }
    } catch (e) {
      _showSnackBar('❌ Error rejecting bid: $e', Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void createWorkOrder(int bidId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => WorkOrderScreen(bidId: bidId)),
    );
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

  Color _getStatusColor(String? status) {
    switch (status?.toUpperCase()) {
      case 'ACCEPTED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toUpperCase()) {
      case 'ACCEPTED':
        return Icons.check_circle;
      case 'REJECTED':
        return Icons.cancel;
      default:
        return Icons.pending;
    }
  }

  Widget _buildTenderDropdown() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.blue.shade100],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assignment, color: Colors.blue.shade700, size: 28),
              const SizedBox(width: 12),
              Text(
                'Select Tender for Bid Evaluation',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: selectedTenderId,
            decoration: InputDecoration(
              labelText: 'Choose Tender',
              prefixIcon: Icon(Icons.folder_open, color: Colors.blue.shade600),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            items: [
              DropdownMenuItem(value: null, child: Text('-- Select Tender --')),
              ...tenders.map((tender) {
                return DropdownMenuItem(
                  value: tender.id,
                  child: Text(tender.title),
                );
              }).toList(),
            ],
            onChanged: (value) => onTenderChange(value),
          ),
        ],
      ),
    );
  }

  Widget _buildBidCard(Bid bid, int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOutBack,
      child: Card(
        elevation: 8,
        shadowColor: Colors.blue.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.blue.shade50.withOpacity(0.3)],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Icon(Icons.person, color: Colors.blue.shade700),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bid.bidderName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Bid #${bid.id}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(bid.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(bid.status),
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          bid.status ?? 'PENDING',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Amount
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.attach_money, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    Text(
                      'Amount: ',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '\$${bid.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Contact Info
              if (bid.email != null || bid.contactNumber != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      if (bid.email != null)
                        Row(
                          children: [
                            Icon(
                              Icons.email,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                bid.email!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (bid.contactNumber != null)
                        Row(
                          children: [
                            Icon(
                              Icons.phone,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              bid.contactNumber!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Accept'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: bid.status == 'ACCEPTED'
                          ? null
                          : () => acceptBid(bid.id!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: bid.status == 'REJECTED'
                          ? null
                          : () => rejectBid(bid.id!),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAcceptedBidsTable() {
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                headingRowColor: MaterialStateProperty.all(
                  Colors.green.shade100,
                ),
                columns: const [
                  DataColumn(
                    label: Text(
                      'ID',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Bidder Name',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Email',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Contact',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Amount',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Action',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: acceptedBids.map((bid) {
                  return DataRow(
                    cells: [
                      DataCell(Text(bid.id.toString())),
                      DataCell(Text(bid.bidderName)),
                      DataCell(Text(bid.email ?? 'N/A')),
                      DataCell(Text(bid.contactNumber ?? 'N/A')),
                      DataCell(Text('\$${bid.amount.toStringAsFixed(2)}')),
                      DataCell(
                        ElevatedButton.icon(
                          icon: const Icon(Icons.work, size: 16),
                          label: const Text('Create Work Order'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () => createWorkOrder(bid.id!),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectedBidsTable() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.red.shade50, Colors.white],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cancel, color: Colors.red.shade700, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Rejected Bids (${rejectedBids.length})',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                headingRowColor: MaterialStateProperty.all(Colors.red.shade100),
                columns: const [
                  DataColumn(
                    label: Text(
                      'ID',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Bidder Name',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Email',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Contact',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Amount',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: rejectedBids.map((bid) {
                  return DataRow(
                    cells: [
                      DataCell(Text(bid.id.toString())),
                      DataCell(Text(bid.bidderName)),
                      DataCell(Text(bid.email ?? 'N/A')),
                      DataCell(Text(bid.contactNumber ?? 'N/A')),
                      DataCell(Text('\$${bid.amount.toStringAsFixed(2)}')),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Bid Evaluation',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (selectedTenderId != null) {
                onTenderChange(selectedTenderId);
              } else {
                loadTenders();
              }
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.blue.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTenderDropdown(),
                    const SizedBox(height: 30),

                    if (bids.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'All Bids (${bids.length})',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Total: ${bids.length}',
                              style: TextStyle(
                                color: Colors.blue.shade800,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              MediaQuery.of(context).size.width > 1200
                              ? 3
                              : MediaQuery.of(context).size.width > 800
                              ? 2
                              : 1,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.1,
                        ),
                        itemCount: bids.length,
                        itemBuilder: (context, index) =>
                            _buildBidCard(bids[index], index),
                      ),
                    ],

                    if (acceptedBids.isNotEmpty) ...[
                      const SizedBox(height: 40),
                      _buildAcceptedBidsTable(),
                    ],

                    if (rejectedBids.isNotEmpty) ...[
                      const SizedBox(height: 30),
                      _buildRejectedBidsTable(),
                    ],

                    if (selectedTenderId != null && bids.isEmpty) ...[
                      const SizedBox(height: 40),
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 80,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No bids found for this tender',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

