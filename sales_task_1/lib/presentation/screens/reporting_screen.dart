// lib/presentation/screens/reporting_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../business_logic/sales_bloc/sales_bloc.dart';
import '../../data/models/sale.dart';

enum ReportType { daily, weekly, yearly, custom }

class ReportingScreen extends StatefulWidget {
  const ReportingScreen({super.key});

  @override
  State<ReportingScreen> createState() => _ReportingScreenState();
}

class _ReportingScreenState extends State<ReportingScreen> {
  ReportType _selectedReportType = ReportType.weekly;
  DateTimeRange? _customDateRange;

  @override
  void initState() {
    super.initState();
    _customDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 7)),
      end: DateTime.now(),
    );
  }

  // This method contains the core logic for filtering and aggregating data
  Map<String, double> _prepareChartData(List<Sale> sales) {
    Map<String, double> aggregatedData = {};
    DateTime now = DateTime.now();

    // Filter sales based on the selected report type
    List<Sale> filteredSales = sales.where((sale) {
      switch (_selectedReportType) {
        case ReportType.daily:
          return sale.date.year == now.year &&
              sale.date.month == now.month &&
              sale.date.day == now.day;
        case ReportType.weekly:
          DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          DateTime endOfWeek = startOfWeek.add(const Duration(days: 6));
          return sale.date.isAfter(
                startOfWeek.subtract(const Duration(seconds: 1)),
              ) &&
              sale.date.isBefore(endOfWeek.add(const Duration(days: 1)));
        case ReportType.yearly:
          return sale.date.year == now.year;
        case ReportType.custom:
          if (_customDateRange == null) return false;
          return sale.date.isAfter(
                _customDateRange!.start.subtract(const Duration(seconds: 1)),
              ) &&
              sale.date.isBefore(
                _customDateRange!.end.add(const Duration(days: 1)),
              );
      }
    }).toList();

    // Aggregate the filtered sales data
    for (var sale in filteredSales) {
      String key;
      switch (_selectedReportType) {
        case ReportType.daily:
          key = DateFormat('ha').format(sale.date); // Group by hour
          break;
        case ReportType.weekly:
          key = DateFormat('EEE').format(sale.date); // Mon, Tue, etc.
          break;
        case ReportType.yearly:
          key = DateFormat('MMM').format(sale.date); // Jan, Feb, etc.
          break;
        case ReportType.custom:
          key = DateFormat('d MMM').format(sale.date); // 1 Aug, 2 Aug etc.
          break;
      }
      aggregatedData[key] = (aggregatedData[key] ?? 0) + sale.amount;
    }

    return aggregatedData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Report')),
      body: BlocBuilder<SalesBloc, SalesState>(
        builder: (context, state) {
          if (state is! SalesLoaded) {
            return const Center(
              child: Text("Load sales data from the home screen first."),
            );
          }
          if (state.sales.isEmpty) {
            return const Center(
              child: Text("No sales data to generate a report."),
            );
          }

          final chartData = _prepareChartData(state.sales);
          final barGroups = chartData.entries.map((entry) {
            final index = chartData.keys.toList().indexOf(entry.key);
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: entry.value,
                  color: Colors.indigo,
                  width: 16,
                ),
              ],
            );
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildReportSelector(),
                if (_selectedReportType == ReportType.custom)
                  _buildCustomDateSelector(),
                const SizedBox(height: 20),
                Expanded(
                  child: chartData.isEmpty
                      ? const Center(
                          child: Text("No data for the selected period."),
                        )
                      : BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY:
                                (chartData.values.isEmpty
                                    ? 0
                                    : chartData.values.reduce(
                                        (a, b) => a > b ? a : b,
                                      )) *
                                1.2,
                            barGroups: barGroups,
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget:
                                      (double value, TitleMeta meta) {
                                        final index = value.toInt();
                                        if (index < chartData.keys.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8.0,
                                            ),
                                            child: Text(
                                              chartData.keys.elementAt(index),
                                              style: const TextStyle(
                                                fontSize: 10,
                                              ),
                                            ),
                                          );
                                        }
                                        return const Text('');
                                      },
                                  reservedSize: 30,
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 40,
                                ),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(
                              show: true,
                              drawVerticalLine: true,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportSelector() {
    return SegmentedButton<ReportType>(
      segments: const [
        ButtonSegment(value: ReportType.daily, label: Text('Daily')),
        ButtonSegment(value: ReportType.weekly, label: Text('Weekly')),
        ButtonSegment(value: ReportType.yearly, label: Text('Yearly')),
        ButtonSegment(value: ReportType.custom, label: Text('Custom')),
      ],
      selected: {_selectedReportType},
      onSelectionChanged: (Set<ReportType> newSelection) {
        setState(() {
          _selectedReportType = newSelection.first;
        });
      },
    );
  }

  Widget _buildCustomDateSelector() {
    if (_selectedReportType != ReportType.custom)
      return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _customDateRange == null
                ? 'Select date range'
                : '${DateFormat.yMMMd().format(_customDateRange!.start)} - ${DateFormat.yMMMd().format(_customDateRange!.end)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _pickDateRange,
            icon: const Icon(Icons.date_range),
            label: const Text('Pick Range'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final newDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDateRange: _customDateRange,
    );
    if (newDateRange != null) {
      setState(() {
        _customDateRange = newDateRange;
      });
    }
  }
}
