import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/avatar/avatar_action_view.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/mine/domain/entities/dashboard.dart';
import 'package:luminous/features/mine/presentation/providers/surface.dart';
import 'package:luminous/features/mine/presentation/widgets/shared/copy.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The account summary card. Reads its own data from [mineSurfaceStateProvider];
/// the page passes no data slice.
class MineAccountHero extends ConsumerWidget {
  const MineAccountHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(mineSurfaceStateProvider).dataOrNull;
    // No data yet (first frame, or the read failed): the page-level
    // PageStateSwitch owns the skeleton and the error view, so this section
    // stays out of the way instead of rendering a fabricated empty profile.
    if (dashboard == null) return const SizedBox.shrink();
    return _AccountHeroCard(dashboard: dashboard);
  }
}

class _AccountHeroCard extends StatelessWidget {
  const _AccountHeroCard({required this.dashboard});

  final MineDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final account = dashboard.account;
    final isPreview = !account.isAuthenticated;
    final name = account.displayName?.trim().isNotEmpty == true
        ? account.displayName?.trim() ?? ''
        : mineCopy(l10n, account.displayNameKey);
    final gaps = _deriveGaps(dashboard.profile);
    final gapCount = gaps.length;
    final isIncomplete = !isPreview && gapCount > 0;

    final title = isPreview
        ? l10n.mineReadinessPreviewTitle
        : isIncomplete
        ? l10n.mineReadinessIncompleteTitle(gapCount)
        : l10n.mineReadinessReadyTitle;
    final description = _buildDescription(l10n, isPreview, isIncomplete, gaps);
    final actionLabel = isPreview
        ? l10n.authGoLogin
        : isIncomplete
        ? l10n.mineCompletenessGapAction
        : l10n.mineReadinessManageAction;
    final typography = context.theme.typography;
    final borderRadius = context.theme.style.borderRadius;

    return FCard(
      key: const Key('mine-account-manage-link'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AvatarHero(
                  // Mine's avatar is a navigation entry into Profile's avatar
                  // management surface: the picker/upload state stays in one
                  // page instead of being duplicated here.
                  key: const Key('mine-avatar-edit'),
                  avatarUrl: account.avatar,
                  onEdit: () =>
                      unawaited(pushAuthRequiredRoute(context, Routes.profile)),
                ),
                const SizedBox(width: Spacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: typography.display.xl.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: Spacing.sm),
                      Wrap(
                        spacing: Spacing.sm,
                        runSpacing: Spacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StateBadge(
                            label: isPreview
                                ? l10n.mineReadinessPreviewBadge
                                : account.emailVerified
                                ? l10n.mineAccountEmailVerified
                                : l10n.mineAccountEmailUnverified,
                            preview: isPreview,
                            verified: account.emailVerified,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            Text(
              title,
              style: typography.body.lg.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              description,
              style: typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(context),
                height: 1.45,
              ),
            ),
            const SizedBox(height: Spacing.lg),
            // 完成度标签 + 百分比:Row 里非 flex 的百分比块先占固有宽度,长文案
            // 会被挤到右溢出;Wrap 让百分比在放不下时换行。
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  mineCopy(l10n, dashboard.completion.titleKey),
                  style: typography.body.sm.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
                SkeletonSlot(
                  skeleton: InlineSkeletonBlock(
                    height: 22,
                    width: 42,
                    radius: borderRadius.xs.topLeft.x,
                  ),
                  child: Text(
                    dashboard.completion.percentLabel,
                    style: typography.body.md.copyWith(
                      color: SemanticColor.primary.solid(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            SkeletonSlot(
              skeleton: InlineSkeletonBlock(
                height: 8,
                radius: borderRadius.pill.topLeft.x,
              ),
              child: ClipRRect(
                borderRadius: borderRadius.pill,
                child: FDeterminateProgress(
                  value: dashboard.completion.progress,
                ),
              ),
            ),
            if (!isPreview && gaps.isNotEmpty) ...[
              const SizedBox(height: Spacing.md),
              Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.sm,
                children: [
                  for (final gap in gaps)
                    HitTarget(
                      child: FTappable(
                        key: Key('mine-readiness-gap-${gap.name}'),
                        onPress: () => _openRoute(context, _gapRoute(gap)),
                        child: FBadge(
                          variant: FBadgeVariant.secondary,
                          child: Text(
                            _gapLabel(l10n, gap),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: Spacing.lg),
            SizedBox(
              width: double.infinity,
              child: FButton(
                key: const Key('mine-readiness-action'),
                variant: isPreview
                    ? FButtonVariant.outline
                    : FButtonVariant.primary,
                onPress: () => _handlePrimaryAction(context, isPreview, gaps),
                // FButton 内部 Row 给非 flex 子节点无界主轴约束,标签必须
                // Flexible + 省略,否则长文案按固有宽度溢出按钮。
                child: Flexible(
                  child: Text(
                    actionLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a dynamic description based on which specific gaps exist.
  String _buildDescription(
    AppLocalizations l10n,
    bool isPreview,
    bool isIncomplete,
    List<_ReadinessGapType> gaps,
  ) {
    if (isPreview) {
      return l10n.mineReadinessPreviewDescription;
    }
    if (!isIncomplete) {
      return l10n.mineReadinessReadyDescription;
    }

    // If only one gap, show its specific description
    if (gaps.length == 1) {
      return switch (gaps.first) {
        _ReadinessGapType.birthDate => l10n.mineReadinessGapDescBirthDate,
        _ReadinessGapType.height => l10n.mineReadinessGapDescHeight,
        _ReadinessGapType.sexAtBirth => l10n.mineReadinessGapDescSexAtBirth,
        _ReadinessGapType.weight => l10n.mineReadinessGapDescWeight,
        _ReadinessGapType.allergy => l10n.mineReadinessGapDescAllergy,
        _ReadinessGapType.medicine => l10n.mineReadinessGapDescMedicine,
      };
    }

    // Multiple gaps — show a combined summary. The separator and the
    // "and more" suffix are localized: this sentence is otherwise translated,
    // so hardcoding the CJK enumeration comma and 「等」 produced mixed-script
    // text in English.
    final labels = gaps.map((g) => _gapLabel(l10n, g)).toList();
    final separator = l10n.mineReadinessGapListSeparator;
    if (labels.length <= 3) {
      return l10n.mineReadinessGapDescMultiple(labels.join(separator));
    }
    return l10n.mineReadinessGapDescMultiple(
      l10n.mineReadinessGapListTruncated(labels.sublist(0, 3).join(separator)),
    );
  }

  void _handlePrimaryAction(
    BuildContext context,
    bool isPreview,
    List<_ReadinessGapType> gaps,
  ) {
    if (isPreview) {
      unawaited(context.push(loginRouteForCurrentLocation(context)));
      return;
    }
    // Land on the first missing item's actual form; when the profile is
    // complete, open the profile page itself.
    final route = gaps.isEmpty ? Routes.profile : _gapRoute(gaps.first);
    _openRoute(context, route);
  }

  void _openRoute(BuildContext context, String route) {
    unawaited(pushAuthRequiredRoute(context, route));
  }
}

class _AvatarHero extends StatelessWidget {
  const _AvatarHero({super.key, required this.avatarUrl, required this.onEdit});

  final String? avatarUrl;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AvatarActionView(
            avatarUrl: avatarUrl,
            size: 64,
            iconSize: 32,
            onEdit: onEdit,
          ),
        ],
      ),
    );
  }
}

class _StateBadge extends StatelessWidget {
  const _StateBadge({
    required this.label,
    required this.preview,
    required this.verified,
  });

  final String label;
  final bool preview;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    // Preview badge: secondary variant (grey)
    if (preview) {
      return FBadge(
        variant: FBadgeVariant.secondary,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: typography.body.xs.copyWith(fontWeight: FontWeight.w700),
        ),
      );
    }

    // Authenticated: show email verification status
    // Verified: primary (blue) with white text
    // Unverified: secondary with warning color text
    if (verified) {
      return FBadge(
        variant: FBadgeVariant.primary,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: typography.body.xs.copyWith(
            fontWeight: FontWeight.w700,
            color: SemanticColor.primary.foreground(context),
          ),
        ),
      );
    }

    return FBadge(
      variant: FBadgeVariant.secondary,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: typography.body.xs.copyWith(
          fontWeight: FontWeight.w700,
          color: SemanticColor.warning.solid(context),
        ),
      ),
    );
  }
}

enum _ReadinessGapType {
  birthDate,
  height,
  sexAtBirth,
  weight,
  allergy,
  medicine,
}

/// Gap copy is driven purely by type; each gap also owns its destination form.
String _gapLabel(AppLocalizations l10n, _ReadinessGapType type) {
  return switch (type) {
    _ReadinessGapType.birthDate => l10n.mineCompletenessGapBirthDate,
    _ReadinessGapType.height => l10n.mineCompletenessGapHeight,
    _ReadinessGapType.sexAtBirth => l10n.mineCompletenessGapSexAtBirth,
    _ReadinessGapType.weight => l10n.mineCompletenessGapWeight,
    _ReadinessGapType.allergy => l10n.mineCompletenessGapAllergy,
    _ReadinessGapType.medicine => l10n.mineCompletenessGapMedicine,
  };
}

String _gapRoute(_ReadinessGapType type) {
  return switch (type) {
    _ReadinessGapType.birthDate => Routes.profileField('birthDate'),
    _ReadinessGapType.height => Routes.profileField('height'),
    _ReadinessGapType.sexAtBirth => Routes.profileField('sexAtBirth'),
    _ReadinessGapType.weight => Routes.profileField('weight'),
    _ReadinessGapType.allergy => Routes.mineAllergyNew,
    _ReadinessGapType.medicine => Routes.mineMedicineNew,
  };
}

List<_ReadinessGapType> _deriveGaps(MineProfileSnapshot profile) {
  return <_ReadinessGapType>[
    if (profile.age == null) _ReadinessGapType.birthDate,
    if (profile.heightCm == null) _ReadinessGapType.height,
    if (profile.sexAtBirth == null) _ReadinessGapType.sexAtBirth,
    if (profile.weightKg == null) _ReadinessGapType.weight,
    if (profile.allergyCount == 0) _ReadinessGapType.allergy,
    if (profile.currentMedicineCount == 0) _ReadinessGapType.medicine,
  ];
}
