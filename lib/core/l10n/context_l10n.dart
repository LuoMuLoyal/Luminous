import 'package:flutter/widgets.dart';
import 'package:luminous/l10n/app_localizations.dart';

/// Non-null access to the app's localizations from a [BuildContext].
///
/// The generated `AppLocalizations.of(context)` is nullable because widgets can
/// be pumped without the localization delegate. In app code a missing delegate
/// is a wiring bug, not a recoverable state, so fail fast with a clear error
/// instead of scattering `!` across every widget.
extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n {
    final localizations = AppLocalizations.of(this);
    if (localizations == null) {
      throw StateError(
        'No AppLocalizations found in context. Ensure Localizations '
        'delegates are installed above this widget.',
      );
    }
    return localizations;
  }
}
