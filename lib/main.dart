// main.dart
// Entry point for ChatHub - modern real-time messaging application
// Manages theme provider and navigation to UsernameScreen
// Provides theme context for dark/light mode support

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'screens/username_screen.dart';
import 'utils/colors.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          final isDark = themeProvider.isDarkMode;

          return MaterialApp(
            title: 'ChatHub',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              brightness: isDark ? Brightness.dark : Brightness.light,
              primaryColor: AppColors.primary(isDark),
              scaffoldBackgroundColor: AppColors.background(isDark),
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary(isDark),
                brightness: isDark ? Brightness.dark : Brightness.light,
                primary: AppColors.primary(isDark),
                secondary: LightThemeColors.secondary,
                surface: AppColors.background(isDark),
              ),
              appBarTheme: AppBarTheme(
                backgroundColor: AppColors.background(isDark),
                foregroundColor: AppColors.textPrimary(isDark),
                elevation: 0,
              ),
              textTheme: TextTheme(
                bodyLarge: TextStyle(color: AppColors.textPrimary(isDark)),
                bodyMedium: TextStyle(color: AppColors.textSecondary(isDark)),
              ),
              inputDecorationTheme: InputDecorationTheme(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border(isDark)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border(isDark)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.primary(isDark),
                    width: 2,
                  ),
                ),
              ),
            ),
            home: const UsernameScreen(),
          );
        },
      ),
    );
  }
}
