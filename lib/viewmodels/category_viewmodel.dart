import 'package:flutter/foundation.dart' hide Category;
import '../models/category.dart';
import '../repositories/category_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  final CategoryRepository _repo = CategoryRepository();

  List<Category> categories = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadCategories() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      categories = await _repo.fetchCategories();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Category? findById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }
}
