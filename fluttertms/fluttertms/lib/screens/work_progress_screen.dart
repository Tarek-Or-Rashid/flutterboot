import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/work_progress.dart';
import '../providers/work_progress_provider.dart';

class WorkProgressScreen extends StatefulWidget {
  const WorkProgressScreen({super.key});

  @override
  State<WorkProgressScreen> createState() => _WorkProgressScreenState();
}

class _WorkProgressScreenState extends State<WorkProgressScreen> {
  final tenderIdController = TextEditingController();
  final descriptionController = TextEditingController();
  final progressController = TextEditingController();
  final payableController = TextEditingController();
  final updatedByController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WorkProgressProvider(),
      child: Consumer<WorkProgressProvider>(
        builder: (context, provider, _) => Scaffold(
          appBar: AppBar(
            title: const Text('📊 Work Progress'),
            centerTitle: true,
            backgroundColor: Colors.teal,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// ➕ Add Progress Section
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "➕ Add New Progress",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: tenderIdController,
                          label: "Tender ID",
                          icon: Icons.confirmation_number,
                          keyboardType: TextInputType.number,
                        ),
                        _buildTextField(
                          controller: descriptionController,
                          label: "Description",
                          icon: Icons.description,
                        ),
                        _buildTextField(
                          controller: progressController,
                          label: "Progress %",
                          icon: Icons.percent,
                          keyboardType: TextInputType.number,
                        ),
                        _buildTextField(
                          controller: payableController,
                          label: "Payable Amount",
                          icon: Icons.attach_money,
                          keyboardType: TextInputType.number,
                        ),
                        _buildTextField(
                          controller: updatedByController,
                          label: "Updated By",
                          icon: Icons.person,
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.save),
                            onPressed: () async {
                              final progress = WorkProgress(
                                tenderId:
                                    int.tryParse(tenderIdController.text) ?? 0,
                                description: descriptionController.text,
                                progressPercentage:
                                    int.tryParse(progressController.text) ?? 0,
                                updatedDate: DateTime.now().toIso8601String(),
                                payableAmount: int.tryParse(
                                  payableController.text,
                                ),
                                updatedBy: updatedByController.text,
                              );
                              await provider.addProgress(progress);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✅ Progress Added'),
                                ),
                              );
                            },
                            label: const Text("Save Progress"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// 🔍 Fetch Progress Section
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          "🔍 Check Progress by Tender ID",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: tenderIdController,
                          label: "Enter Tender ID",
                          icon: Icons.search,
                          keyboardType: TextInputType.number,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.list),
                              onPressed: () {
                                provider.fetchProgressByTender(
                                  int.tryParse(tenderIdController.text) ?? 0,
                                );
                              },
                              label: const Text('Load All'),
                            ),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.update),
                              onPressed: () {
                                provider.fetchLatestProgress(
                                  int.tryParse(tenderIdController.text) ?? 0,
                                );
                              },
                              label: const Text('Latest Only'),
                            ),
                          ],
                        ),

                        /// ⭐ Latest Progress Card
                        if (provider.latestProgress != null) ...[
                          const SizedBox(height: 16),
                          Card(
                            color: Colors.teal.shade50,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "⭐ Latest Progress",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Progress: ${provider.latestProgress!.progressPercentage}%",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  LinearProgressIndicator(
                                    value:
                                        provider
                                            .latestProgress!
                                            .progressPercentage /
                                        100,
                                    minHeight: 10,
                                    borderRadius: BorderRadius.circular(8),
                                    backgroundColor: Colors.grey.shade300,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Colors.teal,
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Payable: ${provider.latestProgress!.payableAmount ?? 0}",
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  Text(
                                    "Updated By: ${provider.latestProgress!.updatedBy ?? "-"}",
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// 📋 Progress List
                const Text(
                  "📋 All Progress Updates",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.progressList.length,
                  itemBuilder: (context, index) {
                    final p = provider.progressList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal,
                          child: Text(
                            "${p.progressPercentage}%",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text("Tender ${p.tenderId}"),
                        subtitle: Text(
                          "${p.description}\nPayable: ${p.payableAmount ?? 0}\nBy: ${p.updatedBy ?? "-"}",
                        ),
                        trailing: Text(
                          p.updatedDate.toString().split("T").first,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔧 Custom TextField Widget
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
