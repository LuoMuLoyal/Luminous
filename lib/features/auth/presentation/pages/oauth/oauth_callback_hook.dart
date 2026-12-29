import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/router/deep_link.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/pages/oauth/oauth_navigation.dart';
import 'package:luminous/features/auth/presentation/providers/oauth/oauth_login.dart';
import 'package:luminous/features/auth/presentation/widgets/shared/oauth_deep_link.dart';
import 'package:material_ui/material_ui.dart';

/// Handles generic OIDC callbacks on first build: web/native query parameters
/// (`?code=&state=`) and incoming deep links converge on one completion path.
///
/// Must be called unconditionally from [LoginPage]'s build method to
/// preserve hook ordering.
void useOAuthCallbackHandler({
  required BuildContext context,
  required WidgetRef ref,
  required OAuthLoginController oauthController,
  required OAuthProviderId? provider,
  required String? code,
  required String? state,
  required String? returnTo,
}) {
  useEffect(() {
    void complete({
      required OAuthProviderId provider,
      required String code,
      required String state,
      String? target,
    }) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          oauthController
              .completeOAuthLogin(provider: provider, code: code, state: state)
              .then((session) {
                if (session != null && context.mounted) {
                  goAfterLogin(context, returnTo: target, fallbackHome: true);
                }
              }),
        );
      });
    }

    if (provider != null &&
        (code?.isNotEmpty ?? false) &&
        (state?.isNotEmpty ?? false)) {
      complete(
        provider: provider,
        code: code!,
        state: state!,
        target: returnTo,
      );
    }
    return null;
  }, []);

  useOAuthDeepLinkHandler(
    context: context,
    ref: ref,
    oauthController: oauthController,
  );
}

/// Consumes native deep-link OIDC callbacks while [LoginPage] is mounted.
///
/// Deep links are held until `authSessionProvider` finishes restoring
/// (`isLoading == false`). Otherwise the router redirect guard can navigate
/// away from `/login` before the code is exchanged, and the callback is
/// swallowed.
void useOAuthDeepLinkHandler({
  required BuildContext context,
  required WidgetRef ref,
  required OAuthLoginController oauthController,
}) {
  useEffect(() {
    OAuthDeepLink? pending;

    void dispatch(OAuthDeepLink link) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        unawaited(
          oauthController
              .completeOAuthLogin(
                provider: link.provider,
                code: link.code,
                state: link.state,
              )
              .then((session) {
                if (session != null && context.mounted) {
                  goAfterLogin(
                    context,
                    returnTo: link.returnTo,
                    fallbackHome: true,
                  );
                }
              }),
        );
      });
    }

    void onUri(Uri uri) {
      final link = parseOAuthDeepLink(uri);
      if (link == null) return;

      if (ref.read(authSessionProvider).isLoading) {
        pending = link;
        return;
      }
      dispatch(link);
    }

    final linkSubscription = ref.listenManual<AsyncValue<Uri>>(
      deepLinkStreamProvider,
      (_, next) {
        final uri = next.value;
        if (uri != null) onUri(uri);
      },
      fireImmediately: true,
    );

    final sessionSubscription = ref.listenManual(authSessionProvider, (
      _,
      next,
    ) {
      if (next.isLoading) return;
      final link = pending;
      if (link == null) return;
      pending = null;
      dispatch(link);
    });

    return () {
      linkSubscription.close();
      sessionSubscription.close();
    };
  }, []);
}
