import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:tender_management/models/category_model.dart';
import 'package:tender_management/models/location_model.dart';
import 'package:tender_management/models/source_model.dart';
import '../models/tender.dart';

class TenderService {
  final String baseUrl = "http://localhost:8080/api/tenders";

  Future<List<Tender>> getAllTenders() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Tender.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load tenders");
    }
  }

  Future<void> createTenderWithDocuments(Tender tender, List<File> files) async {
    var uri = Uri.parse(baseUrl);
    var request = http.MultipartRequest('POST', uri);

    request.fields['tender'] = jsonEncode(tender.toJson());

    for (var file in files) {
      request.files.add(await http.MultipartFile.fromPath('documents', file.path));
    }

    var response = await request.send();
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to create tender");
    }
  }

  Future<List<Category>> getCategories() async {
    final res = await http.get(Uri.parse('http://localhost:8080/api/categories'));
    if (res.statusCode == 200) {
      List data = jsonDecode(res.body);
      return data.map((e) => Category.fromJson(e)).toList();
    }
    throw Exception("Failed to fetch categories");
  }

  Future<List<TenderLocation>> getLocations() async {
    final res = await http.get(Uri.parse('http://localhost:8080/api/locations'));
    if (res.statusCode == 200) {
      List data = jsonDecode(res.body);
      return data.map((e) => TenderLocation.fromJson(e)).toList();
    }
    throw Exception("Failed to fetch locations");
  }

  Future<List<Source>> getSources() async {
    final res = await http.get(Uri.parse('http://localhost:8080/api/sources'));
    if (res.statusCode == 200) {
      List data = jsonDecode(res.body);
      return data.map((e) => Source.fromJson(e)).toList();
    }
    throw Exception("Failed to fetch sources");
  }
}
