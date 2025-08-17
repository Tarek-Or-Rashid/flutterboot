import 'dart:io';
import 'package:flutter/material.dart';
import '../models/tender.dart';
import '../models/category_model.dart';
import '../models/location_model.dart';
import '../models/source_model.dart';
import '../services/tender_service.dart';

class TenderProvider with ChangeNotifier {
  final TenderService _service = TenderService();

  List<Tender> tenders = [];
  List<Category> categories = [];
  List<TenderLocation> locations = [];
  List<Source> sources = [];

  /// 📝 Fetch all data: tenders, categories, locations, sources
  Future<void> fetchAllData() async {
    try {
      categories = await _service.getCategories();
      locations = await _service.getLocations();
      sources = await _service.getSources();
      tenders = await _service.getAllTenders();
      notifyListeners();
    } catch (e) {
      print("Error fetching tender data: $e");
    }
  }

  /// ➕ Add tender with file uploads
  Future<void> addTender(Tender tender, List<File> files) async {
    try {
      await _service.createTenderWithDocuments(tender, files);
      await fetchAllData(); // refresh after adding
    } catch (e) {
      print("Error adding tender: $e");
    }
  }

  /// ⚡ Optional: Remove tender locally (if needed)
  void removeTender(Tender tender) {
    tenders.remove(tender);
    notifyListeners();
  }

  /// ⚡ Optional: Update tender locally
  void updateTender(Tender tender, Tender updatedTender) {
    final index = tenders.indexOf(tender);
    if (index != -1) {
      tenders[index] = updatedTender;
      notifyListeners();
    }
  }

  /// 🔹 Utility: Get tender status class for UI (like Angular)
  String getStatusClass(String? status) {
    if (status == null) return '';
    switch (status.toLowerCase()) {
      case 'open':
        return 'status-open';
      case 'closed':
        return 'status-closed';
      case 'pending':
        return 'status-pending';
      default:
        return '';
    }
  }
}
