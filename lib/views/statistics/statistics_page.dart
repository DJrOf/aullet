import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../utils/color_utils.dart';
import '../../viewmodels/statistics_viewmodel.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  bool _didScheduleLoad = false;
  late int _selectedYear;
  int? _selectedMonth;

  // Confronto periodi
  late int _yearA;
  int? _monthA;
  late int _yearB;
  int? _monthB;
  Map<String, double>? _compareResult;

  static const _monthNames = [
    'Gen',
    'Feb',
    'Mar',
    'Apr',
    'Mag',
    'Giu',
    'Lug',
    'Ago',
    'Set',
    'Ott',
    'Nov',
    'Dic',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _yearA = now.year;
    _yearB = now.year - 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didScheduleLoad) {
      _didScheduleLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<StatisticsViewModel>().loadExpenses();
      });
    }
  }

  void _doCompare() {
    final vm = context.read<StatisticsViewModel>();
    setState(() {
      _compareResult = vm.comparePeriods(
        yearA: _yearA,
        monthA: _monthA,
        yearB: _yearB,
        monthB: _monthB,
      );
    });
  }

  Widget _buildYearDropdown({
    required int value,
    required ValueChanged<int?> onChanged,
  }) {
    final years = List.generate(6, (i) => DateTime.now().year - i);
    return DropdownButton<int>(
      value: value,
      items: years
          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildMonthDropdown({
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    return DropdownButton<int?>(
      value: value,
      hint: const Text('Tutti i mesi'),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('Tutti')),
        ...List.generate(
          12,
          (i) => DropdownMenuItem<int?>(
            value: i + 1,
            child: Text(_monthNames[i]),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StatisticsViewModel>();
    final currency = NumberFormat.currency(locale: 'it_IT', symbol: '€');
    final monthly = vm.calculateMonthlyExpenses(_selectedYear);
    final byCategory = vm.calculateExpensesByCategory(_selectedYear);
    final maxY = monthly.values.fold<double>(0, (a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiche'),
        centerTitle: true,
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.errorMessage != null
              ? Center(child: Text(vm.errorMessage!))
              : RefreshIndicator(
                  onRefresh: () => vm.loadExpenses(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          const Text('Anno: '),
                          _buildYearDropdown(
                            value: _selectedYear,
                            onChanged: (y) {
                              if (y == null) return;
                              setState(() => _selectedYear = y);
                            },
                          ),
                          const SizedBox(width: 16),
                          const Text('Mese: '),
                          _buildMonthDropdown(
                            value: _selectedMonth,
                            onChanged: (m) {
                              setState(() {
                                _selectedMonth = m;
                                vm.setMonthFilter(m);
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Spese mensili $_selectedYear',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 240,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: maxY == 0 ? 100 : maxY * 1.2,
                            barTouchData: BarTouchData(enabled: true),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 40,
                                  getTitlesWidget: (value, _) => Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, _) {
                                    final i = value.toInt() - 1;
                                    if (i < 0 || i > 11) {
                                      return const SizedBox.shrink();
                                    }
                                    return Text(
                                      _monthNames[i],
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: List.generate(12, (i) {
                              final month = i + 1;
                              return BarChartGroupData(
                                x: month,
                                barRods: [
                                  BarChartRodData(
                                    toY: monthly[month] ?? 0,
                                    width: 14,
                                    borderRadius: BorderRadius.circular(4),
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Spese per categoria',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (byCategory.isEmpty)
                        const Text('Nessuna spesa in questo periodo')
                      else
                        SizedBox(
                          height: 240,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                              sections: byCategory.entries.map((entry) {
                                final cat = vm.categoryById(entry.key);
                                final color = cat?.color != null
                                    ? parseHexColor(cat!.color!)
                                    : Colors.grey;
                                final total = byCategory.values
                                    .fold<double>(0, (a, b) => a + b);
                                final pct =
                                    total == 0 ? 0.0 : (entry.value / total) * 100;
                                return PieChartSectionData(
                                  color: color,
                                  value: entry.value,
                                  title: '${pct.toStringAsFixed(0)}%',
                                  radius: 60,
                                  titleStyle: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      ...byCategory.entries.map((entry) {
                        final cat = vm.categoryById(entry.key);
                        final color = cat?.color != null
                            ? parseHexColor(cat!.color!)
                            : Colors.grey;
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 8,
                            backgroundColor: color,
                          ),
                          title: Text(cat?.name ?? 'Categoria'),
                          trailing: Text(currency.format(entry.value)),
                        );
                      }),
                      const SizedBox(height: 32),
                      Text(
                        'Confronto periodi',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Periodo A',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Row(
                                children: [
                                  _buildYearDropdown(
                                    value: _yearA,
                                    onChanged: (y) {
                                      if (y != null) {
                                        setState(() => _yearA = y);
                                      }
                                    },
                                  ),
                                  const SizedBox(width: 12),
                                  _buildMonthDropdown(
                                    value: _monthA,
                                    onChanged: (m) =>
                                        setState(() => _monthA = m),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Periodo B',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Row(
                                children: [
                                  _buildYearDropdown(
                                    value: _yearB,
                                    onChanged: (y) {
                                      if (y != null) {
                                        setState(() => _yearB = y);
                                      }
                                    },
                                  ),
                                  const SizedBox(width: 12),
                                  _buildMonthDropdown(
                                    value: _monthB,
                                    onChanged: (m) =>
                                        setState(() => _monthB = m),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: _doCompare,
                                child: const Text('Confronta'),
                              ),
                              if (_compareResult != null) ...[
                                const SizedBox(height: 16),
                                Text(
                                  'Periodo A: ${currency.format(_compareResult!['periodA'])}',
                                ),
                                Text(
                                  'Periodo B: ${currency.format(_compareResult!['periodB'])}',
                                ),
                                Text(
                                  'Differenza: ${currency.format(_compareResult!['difference'])}',
                                ),
                                Text(
                                  'Variazione: ${_compareResult!['percent']!.toStringAsFixed(1)}%',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }
}
