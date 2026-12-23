import 'dart:async';

import 'package:collection/collection.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/features/today/domain/entities/briefing.dart';
import 'package:luminous/features/today/domain/entities/dashboard.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class TodayOverviewItem {
  const TodayOverviewItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isFallback = false,
    this.isDegraded = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final SemanticColor color;

  /// True when [value] is a placeholder (e.g. "未记录") rather than real data.
  /// Used to de-emphasize the text visually.
  final bool isFallback;

  /// True when the upstream data source for this metric failed and [value]
  /// should be rendered as "Temporarily unavailable".
  final bool isDegraded;
}

class TodayBriefingItem {
  const TodayBriefingItem({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final SemanticColor color;
  final String text;
}

class TodayBriefingCardContent {
  const TodayBriefingCardContent({
    required this.bullets,
    this.summary,
    this.footer,
  });

  final String? summary;
  final List<TodayBriefingItem> bullets;
  final String? footer;
}

class TodayQuickActionItem {
  const TodayQuickActionItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    this.usePush = false,
    this.badge,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final bool usePush;
  final String? badge;

  /// Optional custom tap handler. When non-null it is invoked instead of
  /// navigating to [route]; this is used by the one-tap water quick-entry.
  final VoidCallback? onTap;
}

String greetingSubtitle(AppLocalizations l10n, TodayDashboard dashboard) {
  final moment = dashboard.user.moment;
  final hasPendingMeds = dashboard.medication.pendingCount > 0;

  return switch (moment) {
    TodayDayMoment.morning =>
      hasPendingMeds
          ? l10n.todayGreetingMorningPending(dashboard.medication.pendingCount)
          : l10n.todayGreetingMorningClear,
    TodayDayMoment.afternoon => _afternoonWaterGreeting(l10n, dashboard.water),
    TodayDayMoment.evening =>
      hasPendingMeds
          ? l10n.todayGreetingEveningPending(dashboard.medication.pendingCount)
          : l10n.todayGreetingEveningAllDone,
  };
}

String _afternoonWaterGreeting(AppLocalizations l10n, TodayWaterSummary water) {
  final metric = water.observedMetric;
  if (metric == null || metric.state != TodayObservedMetricState.observed) {
    return l10n.todayGreetingAfternoonWaterUnknown;
  }
  final observedMl = water.observedMl;
  if (observedMl == null) {
    return l10n.todayGreetingAfternoonWaterUnknown;
  }
  final gap = water.targetMl - observedMl.round();
  if (gap <= 0) {
    return l10n.todayGreetingAfternoonWaterDone;
  }
  return l10n.todayGreetingAfternoonWaterShort(gap);
}

String vitalValue(
  List<TodayVitalSummary> vitals,
  TodayVitalType type, {
  required String fallback,
}) {
  for (final vital in vitals) {
    if (vital.type == type) {
      final value = vital.valueLabel.trim();
      if (value.isNotEmpty && value != '--') {
        return value;
      }
    }
  }
  return fallback;
}

bool hasMeaningfulVitalValue(
  List<TodayVitalSummary> vitals,
  TodayVitalType type,
) {
  for (final vital in vitals) {
    if (vital.type != type) {
      continue;
    }
    final value = vital.valueLabel.trim();
    return value.isNotEmpty && value != '--';
  }
  return false;
}

List<TodayOverviewItem> buildOverviewItems(
  AppLocalizations l10n,
  TodayDashboard dashboard,
) {
  final sleepVital = dashboard.vitals.firstWhereOrNull(
    (v) => v.type == TodayVitalType.sleep,
  );
  final sleepDegraded =
      sleepVital?.observedMetric?.state == TodayObservedMetricState.degraded;
  final sleepIsFallback =
      !sleepDegraded &&
      !hasMeaningfulVitalValue(dashboard.vitals, TodayVitalType.sleep);
  final sleep = sleepDegraded
      ? l10n.todayMetricDegraded
      : vitalValue(
          dashboard.vitals,
          TodayVitalType.sleep,
          fallback: l10n.todaySleepFallbackValue,
        );

  final medicationDegraded =
      dashboard.medication.observedMetric?.state ==
      TodayObservedMetricState.degraded;
  final medicationDone = dashboard.medication.medicineCount == 0
      ? 0
      : dashboard.medication.medicineCount - dashboard.medication.pendingCount;
  final safeMedicationDone = medicationDone < 0 ? 0 : medicationDone;

  final waterDegraded =
      dashboard.water.observedMetric?.state ==
      TodayObservedMetricState.degraded;

  return [
    TodayOverviewItem(
      icon: SemanticIcons.recordMedicine,
      label: l10n.todayMedicationOverviewLabel,
      value: _medicationOverviewValue(
        l10n,
        dashboard.medication,
        degraded: medicationDegraded,
        doneCount: safeMedicationDone,
      ),
      color: SemanticColor.primary,
      isDegraded: medicationDegraded,
    ),
    TodayOverviewItem(
      icon: SemanticIcons.recordWater,
      label: l10n.todayHydrationOverviewLabel,
      value: waterDegraded
          ? l10n.todayMetricDegraded
          : _waterOverviewValue(l10n, dashboard.water),
      color: SemanticColor.primary,
      isDegraded: waterDegraded,
    ),
    TodayOverviewItem(
      icon: SemanticIcons.recordSleep,
      label: l10n.todayVitalSleepLabel,
      value: sleep,
      color: SemanticColor.primary,
      isFallback: sleepIsFallback,
      isDegraded: sleepDegraded,
    ),
  ];
}

/// Medication cell of the overview row.
///
/// Degraded wins over everything else: the number cannot be trusted, so the
/// cell must not present a ratio as if it were measured. With no medication
/// plan there is nothing to be "0/0" against either — the ratio form would
/// read as "all doses missed today" instead of "none scheduled".
String _medicationOverviewValue(
  AppLocalizations l10n,
  TodayMedicationSummary medication, {
  required bool degraded,
  required int doneCount,
}) {
  if (degraded) {
    return l10n.todayMetricDegraded;
  }
  if (medication.medicineCount == 0) {
    return l10n.todayMedicationOverviewNone;
  }
  return l10n.todayMedicationOverviewCount(doneCount, medication.medicineCount);
}

String _waterOverviewValue(AppLocalizations l10n, TodayWaterSummary water) {
  final observedMl = water.observedMl;
  if (observedMl != null) {
    return l10n.todayWaterOverviewMl(observedMl.round(), water.targetMl);
  }
  return l10n.todayWaterOverviewUnknown(water.targetMl);
}

String _waterBulletText(AppLocalizations l10n, TodayWaterSummary water) {
  final observedMl = water.observedMl;
  if (observedMl == null || water.targetMl <= 0) {
    return l10n.todayBriefingSummaryWaterUnknown;
  }
  final gapMl = water.targetMl - observedMl;
  if (gapMl <= 0) {
    return l10n.todayBriefingSummaryWaterDone;
  }
  final remaining = (gapMl / TodayWaterSummary.waterMlPerTargetCount).ceil();
  return l10n.todayBriefingSummaryWaterRemaining(remaining);
}

List<TodayBriefingItem> buildAiSummaryBullets(
  AppLocalizations l10n,
  TodayDashboard dashboard,
) {
  final waterBullet = _waterBulletText(l10n, dashboard.water);
  final hasMedicationRisk = dashboard.medication.pendingCount > 0;

  return [
    TodayBriefingItem(
      icon: SemanticIcons.recordMedicine,
      color: SemanticColor.primary,
      text: hasMedicationRisk
          ? l10n.todayBriefingSummaryMedicationPending(
              dashboard.medication.pendingCount,
            )
          : l10n.todayBriefingSummaryMedicationDone,
    ),
    TodayBriefingItem(
      icon: SemanticIcons.recordWater,
      color: SemanticColor.primary,
      text: waterBullet,
    ),
    TodayBriefingItem(
      icon: SemanticIcons.recordSleep,
      color: SemanticColor.primary,
      text: l10n.todayBriefingSummarySleepPlaceholder,
    ),
  ];
}

TodayBriefingCardContent buildAiCardContent({
  required AppLocalizations l10n,
  required TodayDashboard dashboard,
  required bool canAccessProtectedData,
  required bool? digestEnabled,
  required TodayBriefingCardState briefingState,
}) {
  if (!canAccessProtectedData) {
    return TodayBriefingCardContent(
      bullets: [
        TodayBriefingItem(
          icon: SemanticIcons.assistantPermissionHint,
          color: SemanticColor.primary,
          text: l10n.todayBriefingSummaryPreviewHint,
        ),
      ],
    );
  }

  if (digestEnabled == false || briefingState.isDisabled) {
    return TodayBriefingCardContent(
      bullets: [
        TodayBriefingItem(
          icon: SemanticIcons.assistantSuggestion,
          color: SemanticColor.primary,
          text: l10n.todayBriefingSummaryDisabledHint,
        ),
      ],
    );
  }

  final analysis = briefingState.analysis;
  final materializationStatus = briefingState.materializationStatus;

  if (materializationStatus == TodayBriefingMaterializationStatus.empty) {
    return TodayBriefingCardContent(
      bullets: [
        TodayBriefingItem(
          icon: SemanticIcons.briefingEmpty,
          color: SemanticColor.primary,
          text: l10n.todayAnalysisEmptyTitle,
        ),
      ],
      footer: l10n.todayAnalysisEmptyBody,
    );
  }

  if (analysis != null) {
    return TodayBriefingCardContent(
      summary: analysis.summary,
      bullets: analysis.bullets.map(mapAiBullet).toList(growable: false),
      footer: analysis.confidenceNote,
    );
  }

  if (briefingState.status == TodayBriefingCardStatus.error) {
    return TodayBriefingCardContent(
      bullets: [
        TodayBriefingItem(
          icon: SemanticIcons.statusError,
          color: SemanticColor.primary,
          text: l10n.todayBriefingSummaryErrorHint,
        ),
        ...buildAiSummaryBullets(l10n, dashboard),
      ],
      footer: briefingState.errorMessage ?? l10n.todayBriefingSummaryErrorHint,
    );
  }

  if (briefingState.status == TodayBriefingCardStatus.loading) {
    return TodayBriefingCardContent(
      summary: briefingState.streamingSummary,
      bullets: [
        TodayBriefingItem(
          icon: SemanticIcons.briefingAnalyzing,
          color: SemanticColor.primary,
          text: l10n.todayBriefingSummaryGeneratingHint,
        ),
        ...buildAiSummaryBullets(l10n, dashboard),
      ],
      footer: l10n.todayBriefingSummaryGeneratingHint,
    );
  }

  return TodayBriefingCardContent(
    bullets: buildAiSummaryBullets(l10n, dashboard),
    footer: l10n.todayBriefingSummaryDefaultHint,
  );
}

TodayBriefingItem mapAiBullet(TodayBriefingBullet bullet) {
  final icon = switch (bullet.kind) {
    TodayBriefingBulletKind.medication => SemanticIcons.recordMedicine,
    TodayBriefingBulletKind.hydration => SemanticIcons.recordWater,
    TodayBriefingBulletKind.sleep => SemanticIcons.recordSleep,
    TodayBriefingBulletKind.general => SemanticIcons.assistantTip,
  };

  return TodayBriefingItem(
    icon: icon,
    color: SemanticColor.primary,
    text: bullet.text,
  );
}

/// Build quick action items. The first two items (confirm + water) are
/// "primary" actions that show status-aware subtitles. The remaining items
/// are "secondary" and should be displayed under a "more" toggle.
///
/// Navigation semantics:
/// - Actions targeting a tab root (e.g. [Routes.medicine]) use
///   `usePush: false` → `context.go`, which replaces the current route so
///   the user lands on the tab's home screen.
/// - Actions targeting a sub-page (e.g. record create) use `usePush: true`
///   → `context.push`, preserving the back stack so the user can return.
///
/// [onWaterQuickEntry] is invoked by the one-tap water action instead of
/// navigating to the record create route.
List<TodayQuickActionItem> buildQuickActionItems(
  AppLocalizations l10n,
  TodayDashboard dashboard, {
  VoidCallback? onWaterQuickEntry,
}) {
  final hasPending = dashboard.medication.pendingCount > 0;
  final confirmSubtitle = hasPending
      ? l10n.todayQuickActionConfirmPendingSubtitle(
          dashboard.medication.pendingCount,
        )
      : l10n.todayQuickActionConfirmDoneSubtitle;
  final confirmBadge = hasPending
      ? '${dashboard.medication.pendingCount}'
      : null;

  return [
    TodayQuickActionItem(
      icon: SemanticIcons.statusComplete,
      title: l10n.todayQuickActionConfirmTitle,
      subtitle: confirmSubtitle,
      route: Routes.medicine,
      badge: confirmBadge,
    ),
    TodayQuickActionItem(
      icon: SemanticIcons.recordWater,
      title: l10n.todayDrinkWaterAction,
      subtitle: l10n.todayQuickActionWaterSubtitle,
      route: '${Routes.recordCreate}?kind=water',
      usePush: true,
      onTap: onWaterQuickEntry,
    ),
    TodayQuickActionItem(
      icon: SemanticIcons.safetyCaution,
      title: l10n.todayQuickActionExplainTitle,
      subtitle: l10n.todayQuickActionExplainSubtitle,
      route: Routes.medicineRiskCheck,
    ),
    TodayQuickActionItem(
      icon: SemanticIcons.doseSchedule,
      title: l10n.todayQuickActionReminderTitle,
      subtitle: l10n.todayQuickActionReminderSubtitle,
      route: Routes.medicineRemindersNew,
      usePush: true,
    ),
    TodayQuickActionItem(
      icon: SemanticIcons.profileUser,
      title: l10n.todayQuickActionProfileTitle,
      subtitle: l10n.todayQuickActionProfileSubtitle,
      route: Routes.mine,
    ),
  ];
}

/// Pushes [route] onto the navigation stack.
///
/// Always uses [context.push] so the user can navigate back from the
/// destination — [context.go] would replace the current route and leave
/// no back path, which is inconsistent with the rest of the app.
///
/// 服务端下发的 route 可能与客户端路由表对不上(历史上 `complete_profile` 动作曾指向
/// `/mine/profile/edit`,该 location 客户端从未定义,服务端已改为 `/profile`)。不校验时
/// go_router 会把它渲染成 "Page Not Found" 崩溃页;这里仍先与路由表对账、对不上就只提示
/// 不导航——服务端修好一处不等于下一处不会漂移,而崩溃页对用户毫无信息量。
void openRoute(BuildContext context, String route) {
  final uri = Uri.tryParse(route);
  final configuration = GoRouter.of(context).configuration;
  if (uri == null || configuration.findMatch(uri).isError) {
    appTalker.error('openRoute: unknown client route "$route"');
    unawaited(
      Toast.show(context, context.l10n.todaySuggestionOpenUnavailableToast),
    );
    return;
  }
  unawaited(context.push(route));
}
