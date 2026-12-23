import 'dart:async';

import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:material_ui/material_ui.dart';

void showMineToast(BuildContext context, String action) {
  final l10n = context.l10n;
  unawaited(Toast.show(context, l10n.mineActionToast(action)));
}
