// lib/business_logic/sales_bloc/sales_state.dart

part of 'sales_bloc.dart';

/// The base class for all sales-related states.
/// Extending Equatable allows the UI to efficiently compare states
/// and avoid unnecessary rebuilds.
abstract class SalesState extends Equatable {
  const SalesState();

  @override
  List<Object> get props => [];
}

/// The initial state of the bloc before any events have been processed.
class SalesInitial extends SalesState {}

/// The state indicating that sales data is currently being loaded or processed.
/// The UI can show a loading indicator, like a CircularProgressIndicator,
/// when this state is active.
class SalesLoading extends SalesState {}

/// The state indicating that sales data has been successfully loaded.
class SalesLoaded extends SalesState {
  /// The list of all sales fetched from the database.
  final List<Sale> sales;

  const SalesLoaded(this.sales);

  @override
  List<Object> get props => [sales];
}

/// The state indicating that an error occurred during data processing.
class SalesError extends SalesState {
  /// A message describing the error that occurred.
  final String message;

  const SalesError(this.message);

  @override
  List<Object> get props => [message];
}
