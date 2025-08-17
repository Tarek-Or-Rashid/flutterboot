import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../models/tender.dart';
import '../providers/tender_provider.dart';

class CreateTenderScreen extends StatefulWidget {
  const CreateTenderScreen({super.key});

  @override
  _CreateTenderScreenState createState() => _CreateTenderScreenState();
}

class _CreateTenderScreenState extends State<CreateTenderScreen> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  String description = '';
  String deadline = '';
  double totalAmount = 0;
  double budget = 0;
  String status = 'Open';

  List<File> selectedFiles = [];
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    Provider.of<TenderProvider>(context, listen: false).fetchAllData();
  }

  void pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      setState(() {
        selectedFiles = result.paths.map((path) => File(path!)).toList();
      });
    }
  }

  void submitTender() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() {
      isSubmitting = true;
    });

    Tender tender = Tender(
      title: title,
      totalAmount: totalAmount,
      deadline: deadline,
      description: description,
      budget: budget,
      status: status,
    );

    await Provider.of<TenderProvider>(context, listen: false)
        .addTender(tender, selectedFiles);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Tender created successfully")),
    );

    _formKey.currentState!.reset();
    setState(() {
      selectedFiles = [];
      isSubmitting = false;
    });
  }

  Future<void> downloadDocument(String base64Data, String fileName) async {
    try {
      Uint8List fileBytes = base64Decode(base64Data);

      Directory? downloadsDir;
      if (Platform.isAndroid) {
        downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) downloadsDir = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        downloadsDir = await getApplicationDocumentsDirectory();
      }

      String filePath = "${downloadsDir!.path}/$fileName";
      File file = File(filePath);
      await file.writeAsBytes(fileBytes);
      await OpenFile.open(file.path);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("File saved to: $filePath")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving file: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TenderProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Tender"),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// 📋 Tender Form
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        "New Tender",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Title",
                          prefixIcon: Icon(Icons.title),
                        ),
                        onSaved: (v) => title = v!,
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Description",
                          prefixIcon: Icon(Icons.description),
                        ),
                        onSaved: (v) => description = v ?? '',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Deadline (YYYY-MM-DD)",
                          prefixIcon: Icon(Icons.date_range),
                        ),
                        onSaved: (v) => deadline = v!,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Total Amount",
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: TextInputType.number,
                        onSaved: (v) => totalAmount = double.tryParse(v!) ?? 0,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Budget",
                          prefixIcon: Icon(Icons.account_balance_wallet),
                        ),
                        keyboardType: TextInputType.number,
                        onSaved: (v) => budget = double.tryParse(v!) ?? 0,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField(
                        value: status,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.info),
                        ),
                        items: ["Open", "Closed", "Pending"]
                            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (val) => setState(() => status = val!),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: pickFiles,
                        icon: const Icon(Icons.attach_file),
                        label: Text(selectedFiles.isEmpty
                            ? "Pick Files"
                            : "${selectedFiles.length} files selected"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          minimumSize: const Size.fromHeight(45),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: isSubmitting ? null : submitTender,
                        child: isSubmitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text("Submit Tender"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          minimumSize: const Size.fromHeight(45),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            /// 📜 Tender List
            Text(
              "All Tenders",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.teal.shade800,
              ),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.tenders.length,
              itemBuilder: (context, index) {
                final t = provider.tenders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("${t.deadline} | ${t.status}"),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("\$${t.totalAmount}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (t.documents != null)
                          Wrap(
                            spacing: 4,
                            children: t.documents!.map((doc) {
                              return TextButton.icon(
                                onPressed: () {
                                  if (doc.data != null) downloadDocument(doc.data!, doc.fileName);
                                },
                                icon: const Icon(Icons.download, size: 16),
                                label: Text(doc.fileName, style: const TextStyle(fontSize: 12)),
                              );
                            }).toList(),
                          )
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
}
