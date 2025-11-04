// colors.dart
// Modern premium color scheme for messaging app
// Enhanced for better visual hierarchy and modern aesthetics
// Supports light and dark themes with orange accent

import 'package:flutter/material.dart';

/// Light theme colors - modern and vibrant
class LightThemeColors {
  // Primary colors - Modern vibrant orange (brand color)
  static const Color primary = Color(0xFFFF8C42); // Warm modern orange
  static const Color primaryDark = Color(
    0xFFD96E1F,
  ); // Darker orange for emphasis
  static const Color primaryLight = Color(
    0xFFFFE5CC,
  ); // Light orange for backgrounds

  // Secondary colors - Darker orange
  static const Color secondary = Color(0xFFFF6B35); // Dark orange secondary
  static const Color secondaryLight = Color(
    0xFFFFD9BE,
  ); // Light secondary background

  // Background colors - Light theme
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundAlt = Color(0xFFFFFAF5); // Slightly warm-tinted

  // Text colors - Light theme
  static const Color textPrimary = Color(
    0xFF0F172A,
  ); // Deep dark for primary text
  static const Color textSecondary = Color(
    0xFF64748B,
  ); // Better readable secondary
  static const Color textLight = Color(
    0xFFCBD5E1,
  ); // Light text for backgrounds

  // Message colors - Modern orange-inspired
  static const Color sentMessage = Color(0xFFFF8C42); // Modern orange bubbles
  static const Color sentMessageText = Color(
    0xFFFFFFFF,
  ); // White text on orange
  static const Color receivedMessage = Color(0xFFF1F5F9); // Subtle light gray
  static const Color receivedMessageText = Color(
    0xFF0F172A,
  ); // Dark text on light

  // UI elements
  static const Color border = Color(
    0xFFE2E8F0,
  ); // Slightly more visible borders
  static const Color borderLight = Color(0xFFF1F5F9); // Very light borders
  static const Color success = Color(0xFF10B981); // Green for success
  static const Color warning = Color(0xFFF59E0B); // Amber for warning
  static const Color error = Color(0xFFEF4444); // Red for errors
}

/// Dark theme colors - modern and sleek
class DarkThemeColors {
  // Primary colors - Vibrant orange that's brighter for dark mode
  static const Color primary = Color(
    0xFFFF9F5A,
  ); // Brighter orange for visibility
  static const Color primaryDark = Color(0xFFD96E1F); // Darker orange
  static const Color primaryLight = Color(0xFF4A2E1F); // Dark orange background

  // Secondary colors
  static const Color secondary = Color(0xFFFF7F47); // Bright orange secondary
  static const Color secondaryLight = Color(
    0xFF3D2619,
  ); // Dark secondary background

  // Background colors - Dark theme
  static const Color background = Color(0xFF0F172A); // Deep dark blue-gray
  static const Color backgroundAlt = Color(
    0xFF1E293B,
  ); // Lighter dark blue-gray

  // Text colors - Dark theme
  static const Color textPrimary = Color(
    0xFFF1F5F9,
  ); // Light gray for primary text
  static const Color textSecondary = Color(
    0xFF94A3B8,
  ); // Medium gray for secondary
  static const Color textLight = Color(
    0xFF475569,
  ); // Darker gray for subtle text

  // Message colors - Adjusted for dark mode
  static const Color sentMessage = Color(0xFFFF9F5A); // Brighter orange bubbles
  static const Color sentMessageText = Color(
    0xFF0F172A,
  ); // Dark text on bright orange
  static const Color receivedMessage = Color(0xFF1E293B); // Dark gray
  static const Color receivedMessageText = Color(
    0xFFF1F5F9,
  ); // Light text on dark

  // UI elements
  static const Color border = Color(0xFF334155); // Visible border in dark mode
  static const Color borderLight = Color(0xFF1E293B); // Subtle border
  static const Color success = Color(0xFF10B981); // Green for success
  static const Color warning = Color(0xFFF59E0B); // Amber for warning
  static const Color error = Color(0xFFEF4444); // Red for errors
}

/// Helper function to get theme colors based on dark mode state
class AppColors {
  static Color primary(bool isDark) =>
      isDark ? DarkThemeColors.primary : LightThemeColors.primary;
  static Color primaryDark(bool isDark) =>
      isDark ? DarkThemeColors.primaryDark : LightThemeColors.primaryDark;
  static Color primaryLight(bool isDark) =>
      isDark ? DarkThemeColors.primaryLight : LightThemeColors.primaryLight;

  static Color background(bool isDark) =>
      isDark ? DarkThemeColors.background : LightThemeColors.background;
  static Color backgroundAlt(bool isDark) =>
      isDark ? DarkThemeColors.backgroundAlt : LightThemeColors.backgroundAlt;

  static Color textPrimary(bool isDark) =>
      isDark ? DarkThemeColors.textPrimary : LightThemeColors.textPrimary;
  static Color textSecondary(bool isDark) =>
      isDark ? DarkThemeColors.textSecondary : LightThemeColors.textSecondary;
  static Color textLight(bool isDark) =>
      isDark ? DarkThemeColors.textLight : LightThemeColors.textLight;

  static Color sentMessage(bool isDark) =>
      isDark ? DarkThemeColors.sentMessage : LightThemeColors.sentMessage;
  static Color sentMessageText(bool isDark) => isDark
      ? DarkThemeColors.sentMessageText
      : LightThemeColors.sentMessageText;
  static Color receivedMessage(bool isDark) => isDark
      ? DarkThemeColors.receivedMessage
      : LightThemeColors.receivedMessage;
  static Color receivedMessageText(bool isDark) => isDark
      ? DarkThemeColors.receivedMessageText
      : LightThemeColors.receivedMessageText;

  static Color border(bool isDark) =>
      isDark ? DarkThemeColors.border : LightThemeColors.border;
  static Color borderLight(bool isDark) =>
      isDark ? DarkThemeColors.borderLight : LightThemeColors.borderLight;

  static Color success(bool isDark) =>
      isDark ? DarkThemeColors.success : LightThemeColors.success;
  static Color warning(bool isDark) =>
      isDark ? DarkThemeColors.warning : LightThemeColors.warning;
  static Color error(bool isDark) =>
      isDark ? DarkThemeColors.error : LightThemeColors.error;
}
