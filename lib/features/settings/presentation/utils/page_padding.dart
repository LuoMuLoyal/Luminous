import 'package:luminous/core/widgets/layout/responsive_padding.dart';
import 'package:material_ui/material_ui.dart';

/// Unified responsive vertical padding for settings pages.
///
/// Delegates to the shared core helper so other features do not need to import
/// this presentation-layer file.
double settingsPageVerticalPadding(BuildContext context) {
  return responsivePageVerticalPadding(context);
}
