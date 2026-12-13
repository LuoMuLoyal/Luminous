// Capture Luminous Today/home via golden_screenshot (host-side, no device).
//
// Self-contained under tool/golden_screenshot/ — does not touch
// tool/screenshots/generate.dart. Uses Simulated* fixtures as read-only data.
//
// Run from Luminous/:
//
//     flutter test tool/golden_screenshot/home_test.dart --update-goldens
//
// Output:
//   outputs/golden_screenshot_trial/zh-CN/images/phoneScreenshots/today.png
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:luminous/app/bootstrap.dart';
import 'package:material_ui/material_ui.dart';

import 'today_host.dart';

/// Pixel 8 Pro physical size — same viewport as the page-catalog phone frame.
const _phoneDevice = ScreenshotDevice(
  platform: TargetPlatform.android,
  resolution: Size(1344, 2992),
  pixelRatio: 3,
  goldenSubFolder: 'phoneScreenshots/',
  frameBuilder: ScreenshotFrame.noFrame,
);

void main() {
  ScreenshotDevice.screenshotsFolder =
      '../../outputs/golden_screenshot_trial/\$langCode/images/';

  setUpAll(() async {
    await prepareTodayHost();
  });

  testGoldens('today home', (tester) async {
    final container = await pumpTodayHome(tester);

    await tester.loadAssets();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.expectScreenshot(
      _phoneDevice,
      'today',
      langCode: 'zh-CN',
      finder: find.byType(LuminousApp),
    );

    await tearDownTodayHost(tester, container);
  }, timeout: const Timeout(Duration(seconds: 60)));
}
