// avatar_utils.dart
// Utility functions for generating avatars and managing avatar colors
// Provides consistent color assignments and initials extraction

import 'package:flutter/material.dart';

/// Color palette for avatar backgrounds - ensures consistent colors per user
const List<Color> colorPalette = [
  Color(0xFFFF6B6B), // Red
  Color(0xFF4ECDC4), // Turquoise
  Color(0xFF45B7D1), // Blue
  Color(0xFFFFA07A), // Light Salmon
  Color(0xFF98D8C8), // Mint
  Color(0xFFF7DC6F), // Yellow
  Color(0xFFBB8FCE), // Purple
  Color(0xFF85C1E2), // Light Blue
  Color(0xFFF8B88B), // Peach
  Color(0xFF82E0AA), // Green
];

/// Generate consistent color for username
/// Same username will always get the same color
Color getColorForUser(String username) {
  int hash = 0;
  for (int i = 0; i < username.length; i++) {
    hash = username.codeUnitAt(i) + ((hash << 5) - hash);
  }
  final colorIndex = hash.abs() % colorPalette.length;
  return colorPalette[colorIndex];
}

/// Generate avatar initials from username
/// Takes first letter from first and last word, or first two letters if single word
String getInitials(String username) {
  final parts = username.trim().split(' ');
  if (parts.length >= 2) {
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }
  return username
      .substring(0, username.length < 2 ? username.length : 2)
      .toUpperCase();
}

/// Get text color (white or dark) based on background brightness
Color getTextColorForBackground(Color backgroundColor) {
  // Calculate brightness from color using modern API
  final r = ((backgroundColor.r * 255.0).round() & 0xff);
  final g = ((backgroundColor.g * 255.0).round() & 0xff);
  final b = ((backgroundColor.b * 255.0).round() & 0xff);
  final brightness = (r * 299 + g * 587 + b * 114) / 1000;

  return brightness > 128 ? Colors.black : Colors.white;
}
