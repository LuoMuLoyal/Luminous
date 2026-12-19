// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/core/theme/app_colors.dart (medication accent palette)
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: extracted only the medication accent palette from
// AppPalette/AppColors; Material import switched to material_ui.
import 'package:material_ui/material_ui.dart';

/// Medication accent colors (source AppPalette tokens).
abstract final class MedicationPalette {
  static const Color ink = Color(0xFF1E1F24);
  static const Color white = Color(0xFFFFFFFF);
  static const Color coral = Color(0xFFFF6B5E);
  static const Color amber = Color(0xFFFFC53D);
  static const Color mint = Color(0xFF3DD6C6);
  static const Color lavender = Color(0xFFB79CFF);
  static const Color sky = Color(0xFF6FA8FF);
  static const Color pink = Color(0xFFFF7AA8);
  static const Color lime = Color(0xFFC6F135);
  static const Color sand = Color(0xFFE7C9A9);
  static const Color ocean = Color(0xFF3A86FF);
  static const Color indigo = Color(0xFF3F4FD8);
  static const Color grape = Color(0xFF8A45D4);
  static const Color rose = Color(0xFFFF6B9A);
  static const Color peach = Color(0xFFFFB27D);
  static const Color gold = Color(0xFFF4C95D);
  static const Color ice = Color(0xFFA8DADC);
  static const Color forest = Color(0xFF2F7D5C);
}

/// One medication accent together with a readable ink for accent swatches.
@immutable
class AccentColor {
  const AccentColor({required this.fill, required this.ink});

  final Color fill;
  final Color ink;
}

/// Ordered medication accents stored by index.
abstract final class AccentPalette {
  static const List<AccentColor> values = <AccentColor>[
    AccentColor(fill: MedicationPalette.coral, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.amber, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.mint, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.lavender, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.sky, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.pink, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.lime, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.sand, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.ocean, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.indigo, ink: MedicationPalette.white),
    AccentColor(fill: MedicationPalette.grape, ink: MedicationPalette.white),
    AccentColor(fill: MedicationPalette.rose, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.peach, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.gold, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.ice, ink: MedicationPalette.ink),
    AccentColor(fill: MedicationPalette.forest, ink: MedicationPalette.white),
  ];

  static AccentColor at(int index) {
    return values[index % values.length];
  }
}
