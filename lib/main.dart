import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/care_log_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/foster_stay_provider.dart';
import 'providers/pet_place_provider.dart';
import 'providers/pet_provider.dart';
import 'providers/profile_vet_provider.dart';
import 'providers/reminder_provider.dart';
import 'screens/main_screen.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PetProvider()),
        ChangeNotifierProvider(create: (_) => ReminderProvider()),
        ChangeNotifierProvider(create: (_) => ProfileVetProvider()),
        ChangeNotifierProvider(create: (_) => CareLogProvider()),
        ChangeNotifierProvider(create: (_) => PetPlaceProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => FosterStayProvider()),
      ],
      child: const PawPulseApp(),
    ),
  );
}

class PawPulseApp extends StatelessWidget {
  const PawPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
    );
  }
}