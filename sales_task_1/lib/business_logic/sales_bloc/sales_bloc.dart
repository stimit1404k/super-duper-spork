// lib/business_logic/sales_bloc/sales_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

import '../../core/app_constants.dart';
import '../../data/models/sale.dart';

part 'sales_event.dart';
part 'sales_state.dart';

class SalesBloc extends Bloc<SalesEvent, SalesState> {
  // A direct reference to the Hive box for data operations.
  final Box<Sale> _salesBox;

  SalesBloc()
  // Initialize the BLoC with the Hive box instance.
      : _salesBox = Hive.box<Sale>(AppConstants.salesBoxName),
        super(SalesInitial()) {
    // Register the event handlers that map events to logic.
    on<LoadSales>(_onLoadSales);
    on<AddSale>(_onAddSale);
    on<DeleteSale>(_onDeleteSale);
  }

  /// Handles the event to load all sales from the database.
  void _onLoadSales(LoadSales event, Emitter<SalesState> emit) {
    try {
      emit(SalesLoading());

      // Fetch all sales from the box.
      final sales = _salesBox.values.toList();

      // Sort the sales list alphabetically by item name (case-insensitive).
      sales.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      // Emit the successful state with the sorted data.
      emit(SalesLoaded(sales));
    } catch (e) {
      // If an error occurs, emit the error state.
      emit(SalesError(e.toString()));
    }
  }

  /// Handles the event to add a new sale.
  Future<void> _onAddSale(AddSale event, Emitter<SalesState> emit) async {
    try {
      // Add the new sale object to the Hive box using its unique ID as the key.
      await _salesBox.put(event.sale.id, event.sale);

      // After adding, dispatch the LoadSales event to get the updated,
      // sorted list and refresh the UI.
      add(LoadSales());
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  /// Handles the event to delete an existing sale.
  Future<void> _onDeleteSale(DeleteSale event, Emitter<SalesState> emit) async {
    try {
      // Delete the sale from the Hive box using its ID.
      await _salesBox.delete(event.saleId);

      // After deleting, dispatch the LoadSales event to refresh the UI
      // with the updated list.
      add(LoadSales());
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }
}
