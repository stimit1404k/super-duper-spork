// lib/business_logic/sales_bloc/sales_state.dart

part of 'sales_bloc.dart';

abstract class SalesState extends Equatable {
  const SalesState();

  @override
  List<Object> get props => [];
}

/// The initial state before any action has been taken.
class SalesInitial extends SalesState {}

/// The state when data is being fetched or processed.
class SalesLoading extends SalesState {}

/// The state when sales data has been successfully loaded.
class SalesLoaded extends SalesState {
  final List<Sale> sales;

  const SalesLoaded(this.sales);

  @override
  List<Object> get props => [sales];
}

/// The state when an error has occurred.
class SalesError extends SalesState {
  final String message;

  const SalesError(this.message);

  @override
  List<Object> get props => [message];
}