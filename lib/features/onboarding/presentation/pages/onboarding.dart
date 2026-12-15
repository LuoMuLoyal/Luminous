import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:luminous/app/composition/onboarding/onboarding_sync.dart';
import 'package:luminous/app/router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/features/onboarding/presentation/providers/data_access.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// First-launch onboarding flow.
///
/// Follows the platform onboarding guidance: brief, skippable, focused on the
/// product experience, and safe to revisit later. Completion is persisted
/// locally so the flow runs once per install; when the user is signed in, the
/// completion is also mirrored to the health profile.
class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final colors = theme.colors;
    final typography = theme.typography;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget artwork(IconData icon) => ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 32),
        child: Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 48, color: colors.primary),
        ),
      ),
    );

    PageViewModel page({
      required String title,
      required String body,
      required IconData icon,
    }) {
      return PageViewModel(
        titleWidget: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              title,
              style: typography.display.sm.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        bodyWidget: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              body,
              style: typography.body.md.copyWith(
                color: colors.mutedForeground,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        image: artwork(icon),
        decoration: PageDecoration(
          pageColor: colors.background,
          imagePadding: const EdgeInsets.only(top: 24, bottom: 16),
          contentMargin: const EdgeInsets.symmetric(horizontal: Spacing.xl),
          titlePadding: const EdgeInsets.only(top: 8, bottom: 16),
          bodyAlignment: Alignment.topCenter,
        ),
      );
    }

    Future<void> complete() async {
      try {
        await ref.read(onboardingRepositoryProvider).markCompleted();
      } catch (error) {
        // The local flag only gates this first-launch flow; a storage failure
        // must not trap the user on the onboarding page.
        appTalker.warning('Onboarding completion write failed: $error');
      }
      unawaited(ref.read(onboardingBackendSyncProvider)());
      if (!context.mounted) return;
      context.go(Routes.home);
    }

    Widget action(
      Widget label, {
      required FButtonVariant variant,
      required Alignment alignment,
      required Function()? onPressed,
    }) {
      return Align(
        alignment: alignment,
        child: FButton(
          variant: variant,
          mainAxisSize: MainAxisSize.min,
          onPress: onPressed == null ? null : () => onPressed(),
          child: label,
        ),
      );
    }

    final pages = [
      page(
        title: l10n.onboardingWelcomeTitle,
        body: l10n.onboardingWelcomeBody,
        icon: SemanticIcons.assistantEntry,
      ),
      page(
        title: l10n.onboardingContextTitle,
        body: l10n.onboardingContextBody,
        icon: SemanticIcons.assistantKnowledge,
      ),
      page(
        title: l10n.onboardingSuggestionTitle,
        body: l10n.onboardingSuggestionBody,
        icon: SemanticIcons.assistantSuggestion,
      ),
      page(
        title: l10n.onboardingComposeTitle,
        body: l10n.onboardingComposeBody,
        icon: SemanticIcons.assistantToolCalling,
      ),
    ];

    return IntroductionScreen(
      pages: pages,
      globalBackgroundColor: colors.background,
      safeAreaList: const [true, true, true, true],
      animationDuration: reduceMotion ? 0 : 250,
      onDone: () => unawaited(complete()),
      onSkip: () => unawaited(complete()),
      showSkipButton: true,
      showBackButton: true,
      overrideSkip: (context, onPressed) => action(
        Text(l10n.onboardingSkip),
        variant: FButtonVariant.ghost,
        alignment: Alignment.centerLeft,
        onPressed: onPressed,
      ),
      overrideBack: (context, onPressed) => action(
        Text(l10n.onboardingBack),
        variant: FButtonVariant.ghost,
        alignment: Alignment.centerLeft,
        onPressed: onPressed,
      ),
      overrideNext: (context, onPressed) => action(
        Text(l10n.onboardingNext),
        variant: FButtonVariant.primary,
        alignment: Alignment.centerRight,
        onPressed: onPressed,
      ),
      overrideDone: (context, onPressed) => action(
        Text(l10n.onboardingDone),
        variant: FButtonVariant.primary,
        alignment: Alignment.centerRight,
        onPressed: onPressed,
      ),
      progressSemantic: l10n.onboardingProgressSemantic,
    );
  }
}
