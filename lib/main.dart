import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bursa_app/frontend/theme/app_theme.dart';
import 'package:bursa_app/frontend/screens/app_entry_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const BursaApp());
}

class BursaApp extends StatelessWidget {
  const BursaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BURSA - Bumi Karsa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AppEntryScreen(),
    );
  }
}
