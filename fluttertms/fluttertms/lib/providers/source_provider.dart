import 'package:flutter/material.dart';
import 'package:tender_management/models/source_model.dart';
import 'package:tender_management/services/source_service.dart';


class SourceProvider extends ChangeNotifier {
  final SourceService _service = SourceService();
  List<Source> sources = [];
  bool isLoading = false;

  Future<void> loadSources() async {
    isLoading = true;
    notifyListeners();
    try {
      sources = await _service.getSources();
    } catch (e) {
      debugPrint(e.toString());
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> addSource(Source source) async {
    await _service.createSource(source);
    await loadSources();
  }

  Future<void> updateSource(Source source) async {
    if (source.id != null) {
      await _service.updateSource(source.id!, source);
      await loadSources();
    }
  }

  Future<void> deleteSource(int id) async {
    await _service.deleteSource(id);
    await loadSources();
  }
}
