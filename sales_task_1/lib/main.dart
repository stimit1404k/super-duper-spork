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
  // 1. Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Hive for Flutter
  await Hive.initFlutter();

  // 3. Register the TypeAdapter for your Sale model
  Hive.registerAdapter(SaleAdapter());

  // 4. Open the sales box using the constant name
  await Hive.openBox<Sale>(AppConstants.salesBoxName);

  // 5. Run the application
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 6. Provide the SalesBloc to the entire widget tree
    return BlocProvider(
      create: (context) =>
          SalesBloc()..add(LoadSales()), // Create and load initial data
      child: MaterialApp(
        title: 'Sales Reporter',
        theme: AppTheme.lightTheme, // 7. Apply your custom theme
        debugShowCheckedModeBanner: false,
        home: const HomeScreen(), // 8. Set the HomeScreen as the entry point
      ),
    );
  }
}
