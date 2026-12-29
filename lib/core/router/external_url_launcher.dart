import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'external_url_launcher.g.dart';

class ExternalUrlLauncher {
  const ExternalUrlLauncher();

  Future<bool> open(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Opens an OAuth authorize URL.
  ///
  /// Web navigates the current tab so the same-origin callback route replaces
  /// the login page; native opens the system browser.
  Future<bool> openOAuthAuthorize(Uri uri) {
    if (kIsWeb) {
      return launchUrl(uri, webOnlyWindowName: '_self');
    }
    return open(uri);
  }
}

@riverpod
ExternalUrlLauncher externalUrlLauncher(Ref ref) {
  return const ExternalUrlLauncher();
}
