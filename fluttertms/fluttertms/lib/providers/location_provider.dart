import 'package:flutter/material.dart';
import 'package:tender_management/models/location_model.dart';
import 'package:tender_management/services/location_service.dart';


class LocationProvider with ChangeNotifier {
  final LocationService service = LocationService();

  List<TenderLocation> locations = [];
  bool isLoading = false;

  Future<void> loadLocations() async {
    isLoading = true;
    notifyListeners();
    locations = await service.getAll();
    isLoading = false;
    notifyListeners();
  }

  Future<void> addLocation(TenderLocation loc) async {
    final newLoc = await service.create(loc);
    locations.insert(0, newLoc); // Animated insert at top
    notifyListeners();
  }

  Future<void> updateLocation(TenderLocation loc) async {
    final updated = await service.update(loc);
    final index = locations.indexWhere((l) => l.id == updated.id);
    if (index != -1) {
      locations[index] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteLocation(int id) async {
    await service.delete(id);
    locations.removeWhere((l) => l.id == id);
    notifyListeners();
  }
}
