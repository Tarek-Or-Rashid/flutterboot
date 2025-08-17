import 'package:flutter/material.dart';
import 'package:tender_management/models/category_model.dart';
import 'package:tender_management/services/category_service.dart';



class CategoryProvider extends ChangeNotifier {
  final CategoryService service = CategoryService();

  List<Category> categories = [];
  bool isLoading = false;

  Future<void> fetchCategories() async {
    isLoading = true;
    notifyListeners();
    categories = await service.getAll();
    isLoading = false;
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    await service.create(category);
    await fetchCategories();
  }

  Future<void> updateCategory(Category category) async {
    if (category.id != null) {
      await service.update(category.id!, category);
      await fetchCategories();
    }
  }

  Future<void> deleteCategory(int id) async {
    await service.delete(id);
    await fetchCategories();
  }
}
