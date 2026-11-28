import 'package:flutter/foundation.dart' hide Category;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../repositories/category_repository.dart';
import '../repositories/expense_repository.dart';

class StatisticsViewModel extends ChangeNotifier {
  final ExpenseRepository _repo = ExpenseRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();

  List<Expense> _allExpenses = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _monthFilter;

  List<Expense> get allExpenses => _allExpenses;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get monthFilter => _monthFilter;

  Future<void> loadExpenses() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Utente non autenticato');
      _allExpenses = await _repo.fetchExpenses(user.id);
      _categories = await _categoryRepo.fetchCategories();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void setMonthFilter(int? month) {
    _monthFilter = month;
    notifyListeners();
  }

  /// Calcola totale spese per mese per l'anno selezionato
  Map<int, double> calculateMonthlyExpenses(int year) {
    final Map<int, double> totals = {for (var m = 1; m <= 12; m++) m: 0.0};
    for (final exp in _allExpenses) {
      if (exp.date.year == year) {
        if (_monthFilter == null || exp.date.month == _monthFilter) {
          totals[exp.date.month] = totals[exp.date.month]! + exp.amount;
        }
      }
    }
    return totals;
  }

  /// Totale spese per categoria nell'anno (e mese se filtrato)
  Map<String, double> calculateExpensesByCategory(int year) {
    final Map<String, double> totals = {};
    for (final exp in _allExpenses) {
      if (exp.date.year != year) continue;
      if (_monthFilter != null && exp.date.month != _monthFilter) continue;
      totals[exp.categoryId] = (totals[exp.categoryId] ?? 0) + exp.amount;
    }
    return totals;
  }

  Category? categoryById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  double calculateTotalForPeriod({
    required int year,
    int? month,
  }) {
    double total = 0;
    for (final exp in _allExpenses) {
      if (exp.date.year != year) continue;
      if (month != null && exp.date.month != month) continue;
      total += exp.amount;
    }
    return total;
  }

  Map<String, double> comparePeriods({
    required int yearA,
    int? monthA,
    required int yearB,
    int? monthB,
  }) {
    final a = calculateTotalForPeriod(year: yearA, month: monthA);
    final b = calculateTotalForPeriod(year: yearB, month: monthB);
    final diff = a - b;
    final pct = b == 0 ? (a == 0 ? 0.0 : 100.0) : (diff / b) * 100;
    return {
      'periodA': a,
      'periodB': b,
      'difference': diff,
      'percent': pct,
    };
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
