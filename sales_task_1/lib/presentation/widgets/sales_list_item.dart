// lib/presentation/widgets/sales_list_item.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/sale.dart';

class SalesListItem extends StatelessWidget {
  final Sale sale;
  final VoidCallback onDelete;

  const SalesListItem({super.key, required this.sale, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        title: Text(
          '₹ ${sale.amount.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(DateFormat.yMMMMd().format(sale.date)),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.redAccent),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
