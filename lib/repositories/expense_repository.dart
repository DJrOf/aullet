import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense.dart';

class ExpenseRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Expense>> fetchExpenses(String userId) async {
    final data = await _client
        .from('expenses')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);
    return (data as List)
        .map((e) => Expense.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<Expense> insertExpense(Expense expense) async {
    final data = await _client
        .from('expenses')
        .insert(expense.toInsertMap())
        .select()
        .single();
    return Expense.fromMap(data);
  }

  Future<Expense> updateExpense(Expense expense) async {
    final data = await _client
        .from('expenses')
        .update({
          'category_id': expense.categoryId,
          'amount': expense.amount,
          'date': expense.date.toIso8601String(),
          'description': expense.description,
        })
        .eq('id', expense.id)
        .eq('user_id', expense.userId)
        .select()
        .single();
    return Expense.fromMap(data);
  }

  Future<void> deleteExpense(String expenseId) async {
    await _client.from('expenses').delete().eq('id', expenseId);
  }
}
