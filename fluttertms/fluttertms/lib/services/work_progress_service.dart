import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/work_progress.dart';

class WorkProgressService {
  final String baseUrl = "http://localhost:8080/api/workprogress";

  Future<List<WorkProgress>> getAllWorkProgress() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List jsonList = json.decode(response.body);
      return jsonList.map((e) => WorkProgress.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load work progress');
    }
  }

  Future<List<WorkProgress>> getProgressByTender(int tenderId) async {
    final response = await http.get(Uri.parse('$baseUrl/tender/$tenderId'));
    if (response.statusCode == 200) {
      List jsonList = json.decode(response.body);
      return jsonList.map((e) => WorkProgress.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load tender progress');
    }
  }

  Future<WorkProgress> getLatestProgress(int tenderId) async {
    final response = await http.get(Uri.parse('$baseUrl/latest/$tenderId'));
    if (response.statusCode == 200) {
      return WorkProgress.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load latest progress');
    }
  }

  Future<WorkProgress> createProgress(WorkProgress progress) async {
    final response = await http.post(Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(progress.toJson()));
    if (response.statusCode == 200 || response.statusCode == 201) {
      return WorkProgress.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create progress');
    }
  }
}
