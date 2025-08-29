// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'business_logic/sales_bloc/sales_bloc.dart';
import 'core/app_constants.dart';
import 'core/theme.dart';
import 'data/models/sale.dart';
import 'presentation/screens/home_screen.dart';

Future<void> main() async {
  // 1. Ensure Flutter bindings are initialized before any Flutter-specific
  // code is executed.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Hive for Flutter. This sets up the necessary platform
  // channels and finds a suitable directory for storing the database file.
  await Hive.initFlutter();

  // 3. Register the TypeAdapter for the Sale model. This tells Hive how to
  // serialize and deserialize the Sale object to and from binary format.
  // This must be done before opening any box that contains Sale objects.
  Hive.registerAdapter(SaleAdapter());

  // 4. Open the Hive box where sales data will be stored.
  // Using a constant from AppConstants ensures consistency.
  await Hive.openBox<Sale>(AppConstants.salesBoxName);

  // 5. Run the main application widget.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use BlocProvider to create and provide an instance of SalesBloc
    // to the entire widget tree below it.
    return BlocProvider(
      create: (context) => SalesBloc()
      // Immediately dispatch the LoadSales event after the BLoC is created
      // to fetch initial data as the app starts.
        ..add(LoadSales()),
      child: MaterialApp(
        title: 'Sales Reporter',
        // Apply the custom theme defined in the AppTheme class.
        theme: AppTheme.lightTheme,
        // Hide the debug banner in the top-right corner.
        debugShowCheckedModeBanner: false,
        // Set the HomeScreen as the initial screen of the application.
        home: const HomeScreen(),
      ),
    );
  }
}
