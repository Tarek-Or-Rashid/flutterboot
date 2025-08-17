// bidding_criteria_info_screen.dart
import 'package:flutter/material.dart';
import 'package:tender_management/models/tender.dart';

class BiddingCriteriaScreen extends StatelessWidget {
  const BiddingCriteriaScreen({Key? key, required this.tender})
    : super(key: key);

  final Tender tender;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bidding Guidelines'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              title: 'Bidding Criteria Overview',
              content:
                  'All bids submitted for this tender must follow the defined evaluation criteria. '
                  'Each criterion has a specific weight, and the total weight must add up to 100%.',
            ),
            _buildSection(
              title: 'Security Money Requirement',
              content:
                  'Every bidder must deposit the required security money before the bid can be considered valid. '
                  'Without the security money, the bid will not be accepted.',
            ),
            _buildSection(
              title: 'Bid Submission Verification',
              content:
                  'Before a bid is finalized, all information will be verified for completeness and accuracy. '
                  'Incomplete or incorrect bids may be rejected.',
            ),
            _buildSection(
              title: 'Bid Evaluation by Admin',
              content:
                  'Once submitted, the bid will be evaluated by the admin according to the pre-defined criteria. '
                  'Technical proposals, financial proposals, past experience, and team expertise will be assessed.',
            ),
            _buildSection(
              title: 'Work Order Generation',
              content:
                  'After evaluation and approval, the successful bidder will receive a work order. '
                  'This confirms that the bid is accepted and work can commence.',
            ),
            _buildSection(
              title: 'Bid Cancellation',
              content:
                  'If any information provided is found to be incorrect, incomplete, or misleading, '
                  'the bid may be canceled. The security money may also be forfeited.',
            ),
            _buildSection(
              title: 'Important Notes',
              content:
                  '1. Ensure all required documents are submitted.\n'
                  '2. Check that the total weight of criteria is 100%.\n'
                  '3. Double-check all technical and financial information.\n'
                  '4. Only bids meeting all conditions will proceed to evaluation.\n'
                  '5. Admin reserves the right to reject any non-compliant bids.',
            ),
            const SizedBox(height: 30),
            Center(
              child: Icon(
                Icons.info_outline,
                size: 80,
                color: Colors.teal.shade200,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
