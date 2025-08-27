// lib/data/repositories/sales_repository.dart

import 'package:hive/hive.dart';
import 'package:sales_task_1/core/app_constants.dart';
import 'package:sales_task_1/data/models/sale.dart';

class SalesRepository {
  late Box<Sale> _salesBox;

  SalesRepository() {
    _salesBox = Hive.box<Sale>(AppConstants.salesBoxName);
  }

  /// Fetches all sales from the database.
  List<Sale> getAllSales() {
    try {
      // Fetch all values and sort them with the newest first.
      final sales = _salesBox.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return sales;
    } catch (e) {
      // In a real app, you'd have more robust error handling.
      throw Exception('Could not fetch sales: $e');
    }
  }

  /// Adds a new sale to the database.
  Future<void> addSale(Sale sale) async {
    try {
      await _salesBox.put(sale.id, sale);
    } catch (e) {
      throw Exception('Could not add sale: $e');
    }
  }

  /// Deletes a sale from the database using its unique ID.
  Future<void> deleteSale(String saleId) async {
    try {
      await _salesBox.delete(saleId);
    } catch (e) {
      throw Exception('Could not delete sale: $e');
    }
  }
}
