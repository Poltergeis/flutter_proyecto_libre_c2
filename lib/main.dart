import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/datasources/local_storage_datasource.dart';
import 'data/repositories/finance_repository_impl.dart';
import 'presentation/providers/finance_provider.dart';
import 'my_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final datasource = LocalStorageDatasource(prefs);
  final repository = FinanceRepositoryImpl(datasource);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FinanceProvider(repository)..loadData(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}