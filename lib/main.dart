import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFD50000),
      brightness: Brightness.light,
    ).copyWith(
      primary: const Color(0xFFD50000),
      onPrimary: const Color(0xFFFFFF00),
      secondary: const Color(0xFFFFFF00),
      onSecondary: const Color(0xFF000000),
      surface: const Color(0xFFFFFF00),
      onSurface: const Color(0xFF000000),
    );

    return MaterialApp(
      title: 'Mis Videojuegos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF000000),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Color(0xFFD50000),
          foregroundColor: Color(0xFFFFFF00),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFFFF00),
          surfaceTintColor: const Color(0xFFFFFF00),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFD50000),
          foregroundColor: Color(0xFFFFFF00),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFFFFF00),
          labelStyle: TextStyle(color: Color(0xFF000000)),
          prefixIconColor: Color(0xFFD50000),
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFD50000)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF000000), width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD50000),
            foregroundColor: const Color(0xFFFFFF00),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}