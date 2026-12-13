import 'package:meta/meta.dart';

import 'capture_auth.dart';

/// One page to capture (declarative fields only).
@immutable
class ScreenshotTarget {
  const ScreenshotTarget({
    required this.group,
    required this.id,
    required this.route,
    this.note,
    this.auth = CaptureAuth.signedIn,
    this.expectVisible,
    this.settle = const Duration(milliseconds: 100),
    this.frames = 8,
  });

  final String group;
  final String id;
  final String route;
  final String? note;
  final CaptureAuth auth;
  final List<String>? expectVisible;
  final Duration settle;
  final int frames;
}
