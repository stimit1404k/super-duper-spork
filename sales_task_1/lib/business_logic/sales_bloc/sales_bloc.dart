// lib/business_logic/sales_bloc/sales_bloc.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../../data/models/sale.dart';
import '../../core/app_constants.dart';

part 'sales_event.dart';
part 'sales_state.dart';

class SalesBloc extends Bloc<SalesEvent, SalesState> {
  final Box<Sale> _salesBox;

  SalesBloc()
    : _salesBox = Hive.box<Sale>(AppConstants.salesBoxName),
      super(SalesInitial()) {
    on<LoadSales>(_onLoadSales);
    on<AddSale>(_onAddSale);
    on<DeleteSale>(_onDeleteSale);
  }

  void _onLoadSales(LoadSales event, Emitter<SalesState> emit) {
    try {
      emit(SalesLoading());
      // Fetch all sales and sort them with the newest first.
      final sales = _salesBox.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(SalesLoaded(sales));
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  Future<void> _onAddSale(AddSale event, Emitter<SalesState> emit) async {
    try {
      // The state is not changed to loading here to provide a smoother user experience.
      // The list will update automatically once the data is reloaded.
      await _salesBox.put(event.sale.id, event.sale);
      // After adding, dispatch the LoadSales event to get the updated list.
      add(LoadSales());
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  Future<void> _onDeleteSale(DeleteSale event, Emitter<SalesState> emit) async {
    try {
      await _salesBox.delete(event.saleId);
      // After deleting, dispatch the LoadSales event to get the updated list.
      add(LoadSales());
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }
}
