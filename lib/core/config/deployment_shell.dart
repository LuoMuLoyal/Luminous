import 'package:flutter/foundation.dart' show kIsWeb;

/// Whether the app is running inside the HarmonyOS ArkWeb shell.
///
/// The shell loads `index.html?shell=ohos` from its in-app rawfile origin
/// (`http://luminous.local`). The query parameter is the explicit shell marker
/// also used by `web/flutter_bootstrap.js` for local fallback fonts.
bool get isOhosShellRuntime => kIsWeb && isOhosShellUri(Uri.base);

/// Pure marker check, exposed for tests.
bool isOhosShellUri(Uri uri) => uri.queryParameters['shell'] == 'ohos';
