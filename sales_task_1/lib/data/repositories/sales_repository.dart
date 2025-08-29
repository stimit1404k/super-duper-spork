// lib/data/repositories/sales_repository.dart

import 'package:hive/hive.dart';
import '../../core/app_constants.dart';
import '../models/sale.dart';

/// A repository class that abstracts the data layer for sales.
/// It acts as a mediator between the business logic (BLoC) and the
/// data source (Hive), providing a clean API for data operations.
class SalesRepository {
  /// A direct reference to the Hive box where Sale objects are stored.
  late final Box<Sale> _salesBox;

  /// The constructor initializes the repository by getting an instance
  /// of the opened 'sales' box from Hive.
  SalesRepository() {
    _salesBox = Hive.box<Sale>(AppConstants.salesBoxName);
  }

  /// Fetches all sales from the database.
  ///
  /// Returns a list of [Sale] objects.
  /// Throws an exception if the data cannot be fetched.
  List<Sale> getAllSales() {
    try {
      // The BLoC is now responsible for sorting, so the repository
      // simply returns the raw data from the box.
      return _salesBox.values.toList();
    } catch (e) {
      // In a real-world application, you might use a more sophisticated
      // logging and error handling mechanism.
      throw Exception('Could not fetch sales: $e');
    }
  }

  /// Adds a new sale to the database.
  ///
  /// [sale]: The [Sale] object to be added.
  /// Throws an exception if the operation fails.
  Future<void> addSale(Sale sale) async {
    try {
      // Uses the sale's unique ID as the key for storage in the Hive box.
      await _salesBox.put(sale.id, sale);
    } catch (e) {
      throw Exception('Could not add sale: $e');
    }
  }

  /// Deletes a sale from the database using its unique ID.
  ///
  /// [saleId]: The unique identifier of the sale to be deleted.
  /// Throws an exception if the operation fails.
  Future<void> deleteSale(String saleId) async {
    try {
      await _salesBox.delete(saleId);
    } catch (e) {
      throw Exception('Could not delete sale: $e');
    }
  }
}
