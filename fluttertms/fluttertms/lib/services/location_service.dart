import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tender_management/models/location_model.dart';


class LocationService {
  final String apiUrl = 'http://localhost:8080/api/locations';

  Future<List<TenderLocation>> getAll() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => TenderLocation.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load locations');
    }
  }

  Future<TenderLocation> create(TenderLocation loc) async {
    final response = await http.post(Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(loc.toJson()));
    if (response.statusCode == 200 || response.statusCode == 201) {
      return TenderLocation.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create location');
    }
  }

  Future<TenderLocation> update(TenderLocation loc) async {
    if (loc.id == null) throw Exception('No ID provided for update');
    final response = await http.put(Uri.parse('$apiUrl/${loc.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(loc.toJson()));
    if (response.statusCode == 200) {
      return TenderLocation.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update location');
    }
  }

  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$apiUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete location');
    }
  }
}
