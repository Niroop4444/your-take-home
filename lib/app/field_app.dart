import 'package:flutter/material.dart';
import 'colors.dart';
import '../ui/dashboard/dashboard_view.dart';

class FieldApp extends StatelessWidget {
  const FieldApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Field Visits',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: ink, primary: ink),
      scaffoldBackgroundColor: const Color(0xfff5f7f4),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    ),
    home: const Dashboard(),
  );
}
