import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tender_management/models/source_model.dart';


class SourceService {
  final String apiUrl = 'http://localhost:8080/api/sources';

  Future<List<Source>> getSources() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => Source.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load sources');
    }
  }

  Future<Source> createSource(Source source) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(source.toJson()),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Source.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create source');
    }
  }

  Future<void> updateSource(int id, Source source) async {
    final response = await http.put(
      Uri.parse('$apiUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(source.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update source');
    }
  }

  Future<void> deleteSource(int id) async {
    final response = await http.delete(Uri.parse('$apiUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete source');
    }
  }
}
