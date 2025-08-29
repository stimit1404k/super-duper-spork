// lib/presentation/screens/home_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sales_task_1/data/models/sale.dart';

import '../../business_logic/sales_bloc/sales_bloc.dart';
import '../widgets/sales_list_item.dart';
import 'add_sale_screen.dart';
import 'custom_report_screen.dart';

/// Enum to define the different types of reports available on the home screen.
enum ReportType { daily, weekly, monthly, yearly}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// The currently selected report type, defaulting to weekly.
  ReportType _selectedReportType = ReportType.weekly;

  /// Prepares and aggregates sales data for chart visualization.
  ///
  /// Filters sales based on the [_selectedReportType] and groups them
  /// by a specific time unit (hour, day of the week, or month).
  /// Returns a map where keys are time labels (e.g., "Mon", "Jan")
  /// and values are the total sales for that period.
  Map<String, double> _prepareChartData(List<Sale> sales) {
    Map<String, double> aggregatedData = {};
    final now = DateTime.now();

    final filteredSales = sales.where((sale) {
      switch (_selectedReportType) {
        case ReportType.daily:
          return sale.date.year == now.year &&
              sale.date.month == now.month &&
              sale.date.day == now.day;
        case ReportType.weekly:
          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          final endOfWeek = startOfWeek.add(const Duration(days: 6));
          return sale.date.isAfter(
                startOfWeek.subtract(const Duration(days: 1)),
              ) &&
              sale.date.isBefore(endOfWeek.add(const Duration(days: 1)));
        case ReportType.monthly:
          return sale.date.month == now.month && sale.date.year == now.year;
        case ReportType.yearly:
          return sale.date.year == now.year;
      }
    }).toList();

    for (var sale in filteredSales) {
      String key;
      switch (_selectedReportType) {
        case ReportType.daily:
          key = DateFormat('ha').format(sale.date); // Group by hour
          break;
        case ReportType.weekly:
          key = DateFormat('EEE').format(sale.date); // Group by day of the week
          break;
        case ReportType.monthly:
          key = DateFormat('MMM').format(sale.date); // Group by month
          break;
        case ReportType.yearly:
          key = DateFormat('yyyy').format(sale.date); // Group by year
          break;
      }
      aggregatedData[key] = (aggregatedData[key] ?? 0) + sale.totalCost;
    }

    // Sort the map to ensure a consistent order in the chart.
    if (_selectedReportType == ReportType.weekly) {
      const dayOrder = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      var sortedEntries = aggregatedData.entries.toList()
        ..sort(
          (a, b) => dayOrder.indexOf(a.key).compareTo(dayOrder.indexOf(b.key)),
        );
      return Map.fromEntries(sortedEntries);
    } else if (_selectedReportType == ReportType.monthly) {
      const monthOrder = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      var sortedEntries = aggregatedData.entries.toList()
        ..sort(
          (a, b) =>
              monthOrder.indexOf(a.key).compareTo(monthOrder.indexOf(b.key)),
        );
      return Map.fromEntries(sortedEntries);
    }

    return aggregatedData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Dashboard')),
      body: BlocBuilder<SalesBloc, SalesState>(
        builder: (context, state) {
          if (state is SalesLoading || state is SalesInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SalesError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is SalesLoaded) {
            if (state.sales.isEmpty) {
              return const Center(
                child: Text("No sales recorded yet. Tap '+' to add one!"),
              );
            }

            final chartData = _prepareChartData(state.sales);
            final spots = chartData.entries.map((entry) {
              final index = chartData.keys.toList().indexOf(entry.key);
              return FlSpot(index.toDouble(), entry.value);
            }).toList();

            final double totalSales = chartData.values.fold(
              0.0,
              (sum, element) => sum + element,
            );

            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // TOTAL SALES DISPLAY
                Text(
                  'Total Sales (${_selectedReportType.name})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '₹${totalSales.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.indigo,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // REPORT SELECTOR
                _buildReportSelector(context),
                const SizedBox(height: 20),

                // LINE CHART
                SizedBox(
                  height: 200,
                  child: spots.isEmpty
                      ? const Center(
                          child: Text("No sales data for this period."),
                        )
                      : LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                color: Colors.blueAccent,
                                barWidth: 4,
                                belowBarData: BarAreaData(
                                  show: false,
                                  // color: Colors.black,
                                ),
                              ),
                            ],
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget:
                                      (double value, TitleMeta meta) {
                                        final index = value.toInt();
                                        if (index >= 0 &&
                                            index < chartData.keys.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 2.0,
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
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: false,
                                  reservedSize: 60,
                                ),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 20),

                // FULL SALES LIST
                Text(
                  "All Sales Entries (Sorted by Name)",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.sales.length,
                  itemBuilder: (context, index) {
                    final sale = state.sales[index];
                    return SalesListItem(
                      sale: sale,
                      onDelete: () =>
                          context.read<SalesBloc>().add(DeleteSale(sale.id)),
                    );
                  },
                ),
              ],
            );
          }
          return const Center(child: Text('Something went wrong.'));
        },
      ),
      
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AddSaleScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Builds the row of buttons for selecting the report type.
  Widget _buildReportSelector(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SegmentedButton<ReportType>(
            segments: const [
              ButtonSegment(value: ReportType.daily, label: Text('Daily')),
              ButtonSegment(value: ReportType.weekly, label: Text('Weekly')),
              ButtonSegment(value: ReportType.monthly, label: Text('Monthly')),
            ],
            selected: {_selectedReportType},
            onSelectionChanged: (newSelection) =>
                setState(() => _selectedReportType = newSelection.first),
          ),
        ),
        const SizedBox(width: 8),
        // Button to navigate to the custom date range screen.
        IconButton.filled(
          icon: const Icon(Icons.date_range),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const CustomReportScreen())),
        ),
      ],
    );
  }
}
