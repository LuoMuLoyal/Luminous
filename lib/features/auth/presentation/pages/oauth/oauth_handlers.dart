import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/router/external_url_launcher.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/pages/oauth/oauth_navigation.dart';
import 'package:luminous/features/auth/presentation/pages/oauth/oauth_uris.dart';
import 'package:luminous/features/auth/presentation/providers/oauth/oauth_login.dart';
import 'package:luminous/features/auth/presentation/providers/shared/data_access.dart';
import 'package:luminous/features/auth/presentation/widgets/shared/oauth_callback_parser.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Starts a generic OIDC login through the system browser.
///
/// Web returns through the same-origin callback route. Native returns through
/// the configured deep link, or through a loopback HTTP callback server when
/// no deep link is configured — never a manual copy/paste step.
Future<void> startOAuthLogin(
  BuildContext context,
  WidgetRef ref,
  OAuthLoginController oauthController,
  AppLocalizations l10n,
  OAuthProviderId provider, {
  String? returnTo,
}) async {
  oauthController.cancelPendingLoopback();

  String? callbackUri;
  OAuthCallbackServer? loopback;
  if (kIsWeb) {
    callbackUri = webOAuthCallbackUri(provider, returnTo: returnTo);
  } else {
    callbackUri = nativeOAuthCallbackUri(provider, returnTo: returnTo);
    if (callbackUri == null) {
      try {
        loopback = await ref
            .read(oauthLoopbackCallbackListenerProvider)
            .start(provider);
        oauthController.attachLoopbackServer(loopback);
        callbackUri = loopback.callbackUri.toString();
      } catch (_) {
        if (!context.mounted) return;
        await Toast.show(context, l10n.authOAuthCallbackUnavailable);
        return;
      }
    }
  }

  final authorize = await oauthController.startOAuthLogin(
    provider,
    callbackUri: callbackUri,
  );
  if (!context.mounted) {
    if (loopback != null) {
      await oauthController.releaseLoopbackServer(loopback);
    }
    return;
  }
  if (authorize == null) {
    if (loopback != null) {
      await oauthController.releaseLoopbackServer(loopback);
    }
    final message = userMessageOrNull(
      ref.read(oauthLoginProvider).error,
      l10n: l10n,
    );
    if (message != null && context.mounted) {
      await Toast.show(context, message);
    }
    return;
  }

  final launcher = ref.read(externalUrlLauncherProvider);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    await _completeSystemAuthSession(
      context: context,
      ref: ref,
      oauthController: oauthController,
      launcher: launcher,
      l10n: l10n,
      authorizeUri: Uri.parse(authorize.authorizeUrl),
      callbackUri: Uri.parse(callbackUri!),
      provider: provider,
      returnTo: returnTo,
    );
    return;
  }

  final opened = await launcher.openOAuthAuthorize(
    Uri.parse(authorize.authorizeUrl),
  );
  if (!context.mounted || !opened) {
    if (loopback != null) {
      await oauthController.releaseLoopbackServer(loopback);
    }
    if (context.mounted) {
      await Toast.show(context, l10n.authOAuthBrowserOpenFailed);
    }
    return;
  }

  await Toast.show(context, l10n.authOAuthBrowserOpened);
  if (!context.mounted) {
    if (loopback != null) {
      await oauthController.releaseLoopbackServer(loopback);
    }
    return;
  }

  if (loopback != null) {
    unawaited(
      _awaitLoopbackCallback(
        context: context,
        ref: ref,
        oauthController: oauthController,
        l10n: l10n,
        provider: provider,
        returnTo: returnTo,
        server: loopback,
      ),
    );
  }
}

/// Runs ASWebAuthenticationSession on iOS and completes the login with the
/// callback URL returned directly by the system session.
Future<void> _completeSystemAuthSession({
  required BuildContext context,
  required WidgetRef ref,
  required OAuthLoginController oauthController,
  required ExternalUrlLauncher launcher,
  required AppLocalizations l10n,
  required Uri authorizeUri,
  required Uri callbackUri,
  required OAuthProviderId provider,
  required String? returnTo,
}) async {
  Uri? result;
  try {
    result = await launcher.authenticateOAuth(
      authorizeUri,
      callbackUri: callbackUri,
    );
  } on PlatformException catch (error) {
    if (error.code == 'CANCELED') return;
    if (context.mounted) {
      await Toast.show(context, l10n.authOAuthBrowserOpenFailed);
    }
    return;
  } catch (_) {
    if (context.mounted) {
      await Toast.show(context, l10n.authOAuthBrowserOpenFailed);
    }
    return;
  }
  if (result == null || !context.mounted) return;

  final callback = OAuthCallbackParser.parse(result.toString(), null);
  if (callback == null) {
    await Toast.show(context, l10n.authOAuthCallbackUnavailable);
    return;
  }
  final session = await oauthController.completeOAuthLogin(
    provider: provider,
    code: callback.code,
    state: callback.state,
  );
  if (session != null && context.mounted) {
    goAfterLogin(context, returnTo: returnTo, fallbackHome: true);
    return;
  }
  if (!context.mounted) return;
  final message = userMessageOrNull(
    ref.read(oauthLoginProvider).error,
    l10n: l10n,
  );
  if (message != null && context.mounted) {
    await Toast.show(context, message);
  }
}

/// Waits for the browser redirect and completes the login automatically.
Future<void> _awaitLoopbackCallback({
  required BuildContext context,
  required WidgetRef ref,
  required OAuthLoginController oauthController,
  required AppLocalizations l10n,
  required OAuthProviderId provider,
  required String? returnTo,
  required OAuthCallbackServer server,
}) async {
  try {
    final payload = await server.callback;
    final session = await oauthController.completeOAuthLogin(
      provider: provider,
      code: payload.code,
      state: payload.state,
    );
    if (session != null && context.mounted) {
      goAfterLogin(context, returnTo: returnTo, fallbackHome: true);
    } else if (session == null && context.mounted) {
      final message = userMessageOrNull(
        ref.read(oauthLoginProvider).error,
        l10n: l10n,
      );
      if (message != null && context.mounted) {
        await Toast.show(context, message);
      }
    }
  } catch (_) {
    // Closing the server (navigation away / a new attempt) cancels the wait.
  } finally {
    await oauthController.releaseLoopbackServer(server);
  }
}
