// lib/presentation/widgets/sales_list_item.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/sale.dart';

/// A reusable widget that displays the details of a single sale transaction.
///
/// It is designed to be used in a [ListView] and shows the item name,
/// quantity, price, total cost, and date of the sale.
class SalesListItem extends StatelessWidget {
  /// The [Sale] object containing the data to display.
  final Sale sale;

  /// A callback function that is triggered when the delete action is pressed.
  final VoidCallback onDelete;

  const SalesListItem({super.key, required this.sale, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        // The main title of the list item, showing the product name.
        title: Text(
          sale.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        // The subtitle shows the breakdown of the sale.
        subtitle: Text(
          '${sale.unitsSold} units × ₹${sale.pricePerUnit.toStringAsFixed(2)}',
        ),
        // The trailing section displays the calculated total cost and the date.
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${sale.totalCost.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat.yMMMd().format(sale.date),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        onLongPress: onDelete, // Allow deleting on long press
      ),
    );
  }
}
