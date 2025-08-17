import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tender_management/models/source_model.dart';
import 'package:tender_management/providers/source_provider.dart';


class SourceScreen extends StatefulWidget {
  const SourceScreen({super.key});

  @override
  State<SourceScreen> createState() => _SourceScreenState();
}

class _SourceScreenState extends State<SourceScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _sourceController = TextEditingController();
  bool isEditMode = false;
  Source? editingSource;

  @override
  void initState() {
    super.initState();
    Provider.of<SourceProvider>(context, listen: false).loadSources();
  }

  void _saveSource() {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<SourceProvider>(context, listen: false);
    final sourceText = _sourceController.text.trim();

    if (isEditMode && editingSource != null) {
      provider.updateSource(Source(id: editingSource!.id, source: sourceText));
    } else {
      provider.addSource(Source(source: sourceText));
    }

    _resetForm();
  }

  void _editSource(Source source) {
    setState(() {
      isEditMode = true;
      editingSource = source;
      _sourceController.text = source.source;
    });
  }

  void _deleteSource(int id) {
    final provider = Provider.of<SourceProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this source?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteSource(id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    setState(() {
      isEditMode = false;
      editingSource = null;
      _sourceController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SourceProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Form(
                key: _formKey,
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _sourceController,
                        decoration: const InputDecoration(
                          labelText: 'Source Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Source cannot be empty';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _saveSource,
                      child: Text(isEditMode ? 'Update' : 'Add'),
                    ),
                    if (isEditMode)
                      TextButton(
                        onPressed: _resetForm,
                        child: const Text('Cancel'),
                      )
                  ],
                ),
              ),
              const SizedBox(height: 20),
              provider.isLoading
                  ? const CircularProgressIndicator()
                  : Expanded(
                      child: ListView.builder(
                        itemCount: provider.sources.length,
                        itemBuilder: (_, index) {
                          final source = provider.sources[index];
                          return Card(
                            child: ListTile(
                              title: Text(source.source),
                              leading: Text(source.id.toString()),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editSource(source),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteSource(source.id!),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}
