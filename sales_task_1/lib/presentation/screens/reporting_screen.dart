// lib/presentation/screens/reporting_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../business_logic/sales_bloc/sales_bloc.dart';
// import '../../data/models/sale.dart';
import '../widgets/sales_list_item.dart';

class ReportingScreen extends StatefulWidget {
  const ReportingScreen({super.key});

  @override
  State<ReportingScreen> createState() => _ReportingScreenState();
}

class _ReportingScreenState extends State<ReportingScreen> {
  late DateTimeRange _customDateRange;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    // Default the date range to the last 7 days.
    _customDateRange = DateTimeRange(
      start: now.subtract(const Duration(days: 7)),
      end: now,
    );
  }

  /// Opens a date range picker dialog and updates the state with the selected range.
  Future<void> _pickDateRange() async {
    final newDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDateRange: _customDateRange,
    );
    if (newDateRange != null) {
      setState(() => _customDateRange = newDateRange);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Date Report')),
      body: BlocBuilder<SalesBloc, SalesState>(
        builder: (context, state) {
          if (state is! SalesLoaded) {
            return const Center(child: Text("Load data from the home screen first."));
          }

          // 1. Filter the master list of sales by the selected date range.
          final filteredSales = state.sales.where((sale) {
            final saleDate = sale.date;
            // Ensure the range is inclusive of the start and end dates.
            return saleDate.isAfter(_customDateRange.start.subtract(const Duration(days: 1))) &&
                saleDate.isBefore(_customDateRange.end.add(const Duration(days: 1)));
          }).toList();

          // 2. Aggregate the filtered data by day for the chart.
          final Map<String, double> chartData = {};
          for (var sale in filteredSales) {
            final key = DateFormat('d MMM').format(sale.date);
            chartData[key] = (chartData[key] ?? 0) + sale.totalCost;
          }
          // Sort the chart data chronologically.
          final sortedChartData = Map.fromEntries(
              chartData.entries.toList()
                ..sort((a, b) => DateFormat('d MMM').parse(a.key).compareTo(DateFormat('d MMM').parse(b.key)))
          );

          final spots = sortedChartData.entries.map((entry) {
            final index = sortedChartData.keys.toList().indexOf(entry.key);
            return FlSpot(index.toDouble(), entry.value);
          }).toList();

          // 3. Calculate the total sales for the period.
          final double totalSales = filteredSales.fold(0.0, (sum, sale) => sum + sale.totalCost);

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // DATE PICKER BUTTON
              Center(
                child: TextButton.icon(
                  onPressed: _pickDateRange,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    '${DateFormat.yMMMd().format(_customDateRange.start)} - ${DateFormat.yMMMd().format(_customDateRange.end)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // TOTAL SALES DISPLAY
              Text('Total Sales', style: Theme.of(context).textTheme.titleMedium),
              Text(
                '₹${totalSales.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.indigo,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // LINE CHART
              SizedBox(
                height: 200,
                child: spots.isEmpty
                    ? const Center(child: Text("No sales data for this period."))
                    : LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: Colors.indigo,
                        barWidth: 3,
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.indigo.withOpacity(0.2),
                        ),
                      ),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            final index = value.toInt();
                            if (index < sortedChartData.keys.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(sortedChartData.keys.elementAt(index), style: const TextStyle(fontSize: 10)),
                              );
                            }
                            return const Text('');
                          },
                          reservedSize: 30,
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // FILTERED SALES LIST
              Text("Entries in this Period", style: Theme.of(context).textTheme.titleLarge),
              const Divider(),
              if (filteredSales.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32.0),
                  child: Center(child: Text("No sales to display.")),
                ),
              ...filteredSales.map((sale) => SalesListItem(
                sale: sale,
                onDelete: () {
                  context.read<SalesBloc>().add(DeleteSale(sale.id));
                },
              )).toList(),
            ],
          );
        },
      ),
    );
  }
}
