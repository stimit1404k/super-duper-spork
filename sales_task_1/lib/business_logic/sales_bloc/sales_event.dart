// lib/business_logic/sales_bloc/sales_event.dart

part of 'sales_bloc.dart';

abstract class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object> get props => [];
}

/// Event to load all sales from the database.
class LoadSales extends SalesEvent {}

/// Event to add a new sale to the database.
class AddSale extends SalesEvent {
  final Sale sale;

  const AddSale(this.sale);

  @override
  List<Object> get props => [sale];
}

/// Event to delete a sale from the database.
class DeleteSale extends SalesEvent {
  final String saleId;

  const DeleteSale(this.saleId);

  @override
  List<Object> get props => [saleId];
}