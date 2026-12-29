import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/widgets/common/control/divider.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:material_ui/material_ui.dart';

/// External OIDC login section: a quiet divider and one full-width button per
/// configured provider (Logto OAuth / Pocket ID passkey).
///
/// Layout follows the platform conventions in the design system: 48dp touch
/// targets, system text scaling, leading symbol + flexible label, and no
/// provider-specific brand chrome.
class OAuthButtonRow extends StatelessWidget {
  const OAuthButtonRow({
    super.key,
    required this.providers,
    required this.isStarting,
    required this.isCompleting,
    required this.activeProvider,
    required this.onStart,
  });

  final List<AuthProvider> providers;
  final bool isStarting;
  final bool isCompleting;
  final OAuthProviderId? activeProvider;
  final ValueChanged<OAuthProviderId> onStart;

  @override
  Widget build(BuildContext context) {
    if (providers.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final typography = context.theme.typography;
    final busy = isStarting || isCompleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
          child: Row(
            children: [
              const Expanded(child: AppDivider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                child: Text(
                  l10n.authOrOtherLogin,
                  style: typography.body.xs2.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
              ),
              const Expanded(child: AppDivider()),
            ],
          ),
        ),
        for (final provider in providers) ...[
          _OAuthProviderButton(
            provider: provider,
            isLoading:
                (isStarting || isCompleting) && activeProvider == provider.id,
            disabled: busy,
            onPressed: () => onStart(provider.id),
          ),
          if (provider != providers.last) const SizedBox(height: Spacing.md),
        ],
      ],
    );
  }
}

class _OAuthProviderButton extends StatelessWidget {
  const _OAuthProviderButton({
    required this.provider,
    required this.isLoading,
    required this.disabled,
    required this.onPressed,
  });

  final AuthProvider provider;
  final bool isLoading;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPasskey = provider.kind == AuthProviderKind.passkey;
    final label = isPasskey
        ? l10n.authSignInWithPasskey
        : l10n.authContinueWithOAuth;
    final icon = isPasskey ? FLucideIcons.keyRound : FLucideIcons.logIn;

    return FButton(
      key: Key('${provider.id.wireValue}-login-start-button'),
      variant: FButtonVariant.outline,
      onPress: disabled ? null : onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            const SizedBox(width: 18, height: 18, child: FCircularProgress())
          else
            Icon(icon, size: IconSizeTokens.md),
          const SizedBox(width: Spacing.sm),
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
