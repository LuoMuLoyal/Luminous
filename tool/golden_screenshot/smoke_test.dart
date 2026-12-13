// Minimal golden_screenshot smoke (host-side, no device).
//
// Run from Luminous/:
//
//     flutter test tool/golden_screenshot/smoke_test.dart --update-goldens
//
// Output: outputs/golden_screenshot_trial/<locale>/images/<device>/…
// (under gitignored outputs/). Not wired into the page catalog.
//
// Note: golden_screenshot depends on material_ui (same stack as Luminous).
// Do not also import package:flutter/material.dart — ThemeData/Scaffold clash.
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Relative to this file → Luminous/outputs/golden_screenshot_trial/
  ScreenshotDevice.screenshotsFolder =
      '../../outputs/golden_screenshot_trial/\$langCode/images/';

  group('golden_screenshot smoke', () {
    // Android only for the first trial: macbook/iphone need Apple SF fonts
    // (`dart run golden_screenshot:download_apple_fonts`, requires 7-Zip).
    // Swap to GoldenScreenshotDevices for store-size frames later.
    for (final goldenDevice in <GoldenSmallDevices>[
      GoldenSmallDevices.androidPhone,
    ]) {
      testGoldens('${goldenDevice.name}/probe', (tester) async {
        final device = goldenDevice.device;
        await tester.pumpWidget(
          ScreenshotApp.withConditionalTitlebar(
            device: device,
            title: 'Luminous',
            // DefaultMaterialLocalizations only cover en; keep en-US until
            // flutter_localizations delegates are wired for zh.
            home: const _SmokeHome(),
          ),
        );
        await tester.loadAssets();
        await tester.pumpFrames(
          tester.widget(find.byType(ScreenshotApp)),
          const Duration(milliseconds: 300),
        );
        await tester.expectScreenshot(device, 'probe');
      });
    }
  });
}

class _SmokeHome extends StatelessWidget {
  const _SmokeHome();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('golden_screenshot')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Luminous',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Smoke capture via golden_screenshot',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: () {}, child: const Text('Continue')),
            ],
          ),
        ),
      ),
    );
  }
}
