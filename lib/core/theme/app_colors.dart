import 'package:flutter/material.dart';

/// Brand palette taken from the "Wander" design file.
abstract final class AppColors {
  // Forest greens (brand)
  static const forest = Color(0xFF16382F);
  static const forestLight = Color(0xFF1D4A40);
  static const forestDeep = Color(0xFF0D2621);

  // Ember oranges (accent)
  static const ember = Color(0xFFE2703A);
  static const emberDeep = Color(0xFFC2531F);
  static const emberLight = Color(0xFFFF8552);

  // Rating gold
  static const gold = Color(0xFFD6A23C);

  // Light neutrals (cream)
  static const cream = Color(0xFFF3EEE3);
  static const creamCard = Color(0xFFF8F3E9);
  static const creamBorder = Color(0xFFE9DFCE);

  // Ink (light-mode text)
  static const ink = Color(0xFF241F1A);
  static const muted = Color(0xFF6E6459);
  static const faint = Color(0xFF9C9186);

  // Dark-mode text
  static const creamText = Color(0xFFF0E9DB);
  static const mutedDark = Color(0xFFA8BCB2);
  static const faintDark = Color(0xFF7E958B);
}
