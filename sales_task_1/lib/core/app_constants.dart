// lib/core/app_constants.dart

/// A class to hold constant values used across the application.
/// This helps in avoiding the use of "magic strings" and provides a
/// single source of truth for such values.
class AppConstants {
  /// The static constant name for the Hive box where all sales data is stored.
  /// Using a constant ensures consistency when opening or accessing the box
  /// from different parts of the app (e.g., main.dart, SalesBloc).
  static const String salesBoxName = 'sales';
}
