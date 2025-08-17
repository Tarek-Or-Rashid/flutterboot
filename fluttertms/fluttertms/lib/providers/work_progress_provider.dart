import 'package:flutter/material.dart';
import '../models/work_progress.dart';
import '../services/work_progress_service.dart';

class WorkProgressProvider with ChangeNotifier {
  List<WorkProgress> progressList = [];
  WorkProgress? latestProgress;
  final service = WorkProgressService();

  bool loading = false;

  Future<void> fetchProgressByTender(int tenderId) async {
    loading = true;
    notifyListeners();
    try {
      progressList = await service.getProgressByTender(tenderId);
    } catch (e) {
      progressList = [];
      debugPrint(e.toString());
    }
    loading = false;
    notifyListeners();
  }

  Future<void> fetchLatestProgress(int tenderId) async {
    loading = true;
    notifyListeners();
    try {
      latestProgress = await service.getLatestProgress(tenderId);
    } catch (e) {
      latestProgress = null;
      debugPrint(e.toString());
    }
    loading = false;
    notifyListeners();
  }

  Future<void> addProgress(WorkProgress progress) async {
    loading = true;
    notifyListeners();
    try {
      final newProgress = await service.createProgress(progress);
      progressList.add(newProgress);
    } catch (e) {
      debugPrint(e.toString());
    }
    loading = false;
    notifyListeners();
  }
}
