// lib/presentation/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../business_logic/sales_bloc/sales_bloc.dart';
import 'add_sale_screen.dart';
import 'reporting_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ReportingScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<SalesBloc, SalesState>(
        builder: (context, state) {
          if (state is SalesLoading || state is SalesInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SalesLoaded) {
            if (state.sales.isEmpty) {
              return const Center(
                child: Text("No sales recorded yet. Tap '+' to add one!"),
              );
            }
            return ListView.builder(
              itemCount: state.sales.length,
              itemBuilder: (context, index) {
                final sale = state.sales[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    title: Text(
                      '₹ ${sale.amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(DateFormat.yMMMMd().format(sale.date)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () {
                        // Dispatch the delete event
                        context.read<SalesBloc>().add(DeleteSale(sale.id));
                      },
                    ),
                  ),
                );
              },
            );
          }
          if (state is SalesError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text('Something went wrong.'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AddSaleScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
