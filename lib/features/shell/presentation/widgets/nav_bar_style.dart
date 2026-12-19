import 'dart:ui' show ImageFilter;

import 'package:forui/forui.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves [NavAppearance] into Forui's bottom navigation bar style.
///
/// This widget-layer helper owns the only conversion from persisted glass
/// parameters to Forui style deltas; ShellPage and tests both consume it.
FBottomNavigationBarStyleDelta resolveNavBarStyle(
  BuildContext context,
  NavAppearance appearance,
) {
  final glassEnabled =
      appearance.glassEnabled && !MediaQuery.highContrastOf(context);
  if (!glassEnabled) {
    return const FBottomNavigationBarStyleDelta.context();
  }

  final theme = context.theme;
  final colors = theme.colors;
  final radius = theme.style.borderRadius.xl2.topLeft.x;
  final surface = colors.background;
  final border = colors.border;

  final decoration = BoxDecoration(
    color: surface.withValues(alpha: appearance.fillOpacity),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: border.withValues(alpha: appearance.borderOpacity),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: colors.foreground.withValues(alpha: 0.08),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
  );

  return FBottomNavigationBarStyleDelta.delta(
    decoration: DecorationDelta.value(decoration),
    backgroundFilter: appearance.blurSigma <= 0
        ? null
        : ImageFilter.blur(
            sigmaX: appearance.blurSigma,
            sigmaY: appearance.blurSigma,
          ),
  );
}

/// Radius used by the floating glass bar; shared with tests to assert shape.
double navGlassCornerRadius(BuildContext context) =>
    context.theme.style.borderRadius.xl2.topLeft.x;

/// Whether the glass shape should use opaque fallback for accessibility.
bool navGlassFallbackOpaque(BuildContext context) =>
    MediaQuery.highContrastOf(context);
