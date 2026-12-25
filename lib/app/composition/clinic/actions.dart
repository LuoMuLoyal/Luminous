import 'package:flutter/widgets.dart';
import 'package:luminous/features/clinic/presentation/widgets/dialogs/preview.dart';
import 'package:luminous/features/clinic/presentation/widgets/sheets/shares.dart';

/// Review 入口打开就诊摘要预览；跨 feature 不直接 import clinic 普通 presentation。
Future<void> showClinicPreview(BuildContext context) {
  return showClinicSummaryPreviewDialog(context);
}

/// Review 入口打开就诊摘要分享管理。
Future<void> showClinicShares(BuildContext context) {
  return showShareManagementSheet(context);
}
