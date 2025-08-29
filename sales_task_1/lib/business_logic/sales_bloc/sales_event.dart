// lib/business_logic/sales_bloc/sales_event.dart

part of 'sales_bloc.dart';

/// The base class for all sales-related events.
/// Extending Equatable allows for easy comparison of event objects.
abstract class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object> get props => [];
}

/// Event dispatched to signal that all sales should be loaded from the database.
class LoadSales extends SalesEvent {}

/// Event dispatched when a new sale needs to be added to the database.
class AddSale extends SalesEvent {
  /// The new sale object to be saved.
  final Sale sale;

  const AddSale(this.sale);

  @override
  List<Object> get props => [sale];
}

/// Event dispatched when an existing sale needs to be deleted.
class DeleteSale extends SalesEvent {
  /// The unique ID of the sale to be deleted.
  final String saleId;

  const DeleteSale(this.saleId);

  @override
  List<Object> get props => [saleId];
}
