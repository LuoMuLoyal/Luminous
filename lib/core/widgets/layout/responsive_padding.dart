import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive vertical padding for full-page settings-style scroll views.
///
/// Uses [Spacing.xl2] on narrow screens (< [Breakpoints.mobile]) and
/// [Spacing.xl3] on wider screens.
double responsivePageVerticalPadding(BuildContext context) {
  return MediaQuery.sizeOf(context).width < Breakpoints.mobile
      ? Spacing.xl2
      : Spacing.xl3;
}
