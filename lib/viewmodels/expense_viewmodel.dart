import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense.dart';
import '../repositories/expense_repository.dart';

class ExpenseViewModel extends ChangeNotifier {
  final ExpenseRepository _repo = ExpenseRepository();

  List<Expense> expenses = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadExpenses() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Utente non autenticato');
      expenses = await _repo.fetchExpenses(user.id);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addExpense({
    required String categoryId,
    required double amount,
    required DateTime date,
    String? description,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Utente non autenticato');

      final expense = Expense(
        id: '',
        userId: user.id,
        categoryId: categoryId,
        amount: amount,
        date: date,
        description: description,
      );
      await _repo.insertExpense(expense);
      await loadExpenses();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateExpense(Expense expense) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _repo.updateExpense(expense);
      await loadExpenses();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExpense(String expenseId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _repo.deleteExpense(expenseId);
      expenses.removeWhere((e) => e.id == expenseId);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
