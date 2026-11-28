import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../utils/color_utils.dart';
import '../../utils/icon_map.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/expense_viewmodel.dart';
import '../expenses/expense_form_page.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _didScheduleLoad = false;
  int _currentIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didScheduleLoad) {
      _didScheduleLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ExpenseViewModel>().loadExpenses();
        context.read<CategoryViewModel>().loadCategories();
      });
    }
  }

  Future<void> _confirmDelete(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elimina spesa'),
        content: const Text('Vuoi eliminare questa spesa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<ExpenseViewModel>().deleteExpense(expense.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseVm = context.watch<ExpenseViewModel>();
    final categoryVm = context.watch<CategoryViewModel>();
    final currency = NumberFormat.currency(locale: 'it_IT', symbol: '€');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aullet'),
        centerTitle: true,
      ),
      body: expenseVm.isLoading && expenseVm.expenses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : expenseVm.expenses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.receipt_long, size: 72),
                      const SizedBox(height: 16),
                      const Text('Nessuna spesa ancora'),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          '/expense/new',
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text('Aggiungi spesa'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => expenseVm.loadExpenses(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: expenseVm.expenses.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final expense = expenseVm.expenses[index];
                      final category =
                          categoryVm.findById(expense.categoryId);
                      final color = category?.color != null
                          ? parseHexColor(category!.color!)
                          : Colors.grey;

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.2),
                            child: Icon(
                              iconFromName(category?.icon),
                              color: color,
                            ),
                          ),
                          title: Text(
                            expense.description?.isNotEmpty == true
                                ? expense.description!
                                : (category?.name ?? 'Spesa'),
                          ),
                          subtitle: Text(
                            '${category?.name ?? ''} · ${DateFormat('dd/MM/yyyy').format(expense.date)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                currency.format(expense.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ExpenseFormPage(expense: expense),
                                      ),
                                    );
                                  } else if (value == 'delete') {
                                    _confirmDelete(expense);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Modifica'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Elimina'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/expense/new'),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              break;
            case 1:
              Navigator.pushNamed(context, '/statistics').then((_) {
                if (mounted) setState(() => _currentIndex = 0);
              });
              break;
            case 2:
              Navigator.pushNamed(context, '/profile').then((_) {
                if (mounted) setState(() => _currentIndex = 0);
              });
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Statistiche',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profilo',
          ),
        ],
      ),
    );
  }
}
