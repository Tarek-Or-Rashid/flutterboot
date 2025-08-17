import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:tender_management/screens/bidding_criteria_screen.dart';
import '../models/tender_document.dart';
import '../providers/tender_provider.dart';
import 'dart:html' as html; // For web downloads

class TenderListScreen extends StatefulWidget {
  const TenderListScreen({Key? key}) : super(key: key);

  @override
  State<TenderListScreen> createState() => _TenderListScreenState();
}

class _TenderListScreenState extends State<TenderListScreen> {
  bool _loading = true;
  int _hoveredIndex = -1; // Track hovered card

  final String demoCriteria = """
1. Submit all required documents.
2. Ensure bid amount matches tender specifications.
3. Follow submission deadline strictly.
4. Include company profile and references.
5. Only eligible vendors can participate.
""";

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<TenderProvider>(context, listen: false);
    provider.fetchAllData().then((_) {
      setState(() {
        _loading = false;
      });
    });
  }

  void _downloadDocument(TenderDocument doc) {
    if (doc.data != null) {
      final bytes = html.window.atob(doc.data!);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..download = doc.fileName
        ..click();
      html.Url.revokeObjectUrl(url);
    }
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'open':
        return Colors.green;
      case 'closed':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TenderProvider>(context);
    if (_loading) return const Center(child: CircularProgressIndicator());

    final tenders = provider.tenders;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Available Tenders"),
        backgroundColor: Colors.teal,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: tenders.length,
          itemBuilder: (context, index) {
            final tender = tenders[index];
            bool isHovered = _hoveredIndex == index;

            return FadeInUp(
              duration: Duration(milliseconds: 400 + index * 100),
              child: MouseRegion(
                onEnter: (_) {
                  setState(() {
                    _hoveredIndex = index;
                  });
                },
                onExit: (_) {
                  setState(() {
                    _hoveredIndex = -1;
                  });
                },
                cursor: SystemMouseCursors.click,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.identity()..scale(isHovered ? 1.03 : 1.0),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.tealAccent.withOpacity(
                          isHovered ? 0.4 : 0.2,
                        ),
                        blurRadius: isHovered ? 20 : 12,
                        spreadRadius: isHovered ? 2 : 1,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title & Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  tender.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusColor(tender.status)
                                      .withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  tender.status ?? '',
                                  style: TextStyle(
                                    color: _statusColor(tender.status),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Details
                          Text(
                            "Category: ${tender.category?.name ?? 'N/A'}",
                            style: const TextStyle(fontSize: 16),
                          ),
                          Text(
                            "Location: ${tender.location?.state ?? ''}, ${tender.location?.district ?? ''}",
                            style: const TextStyle(fontSize: 16),
                          ),
                          Text(
                            "Deadline: ${tender.deadline}",
                            style: const TextStyle(fontSize: 16),
                          ),
                          Text(
                            "Total Amount: \$${tender.totalAmount.toStringAsFixed(2)}",
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 12),

                          // Description
                          Text(
                            "Description: ${tender.description ?? 'No description'}",
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 12),

                          // Documents
                          if (tender.documents != null &&
                              tender.documents!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Documents:",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 40,
                                  child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: tender.documents!
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      int docIndex = entry.key;
                                      TenderDocument doc = entry.value;
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: FadeInLeft(
                                          duration: Duration(
                                              milliseconds:
                                                  200 + docIndex * 100),
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.teal[800],
                                              side: const BorderSide(
                                                  color: Colors.teal),
                                            ),
                                            onPressed: () =>
                                                _downloadDocument(doc),
                                            icon: const Icon(
                                              Icons.download,
                                              size: 16,
                                            ),
                                            label: Text(doc.fileName),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),

                          const SizedBox(height: 16),

                          // Bottom Buttons
                          Align(
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Bidding Criteria Button
                             ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.orange[700],
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    shadowColor: Colors.orangeAccent,
    elevation: 6,
  ),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BiddingCriteriaScreen(tender: tender),
      ),
    );
  },
  child: const Text("Bidding Criteria"),
),

                                const SizedBox(width: 10),

                                // Bid Now Button
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal[700],
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    shadowColor: Colors.tealAccent,
                                    elevation: 8,
                                  ),
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/bidding',
                                      arguments: tender,
                                    );
                                  },
                                  child: const Text("Bid Now"),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
