// Page-catalog screenshot harness (device / emulator).
//
// Catalog source of truth: `pkgs/screenshots/catalog/*.yaml`
// (same list as the host generator). Prefer the host path for day-to-day work:
//
//     flutter test pkgs/screenshots/tool/generate.dart --update-goldens
//
// Device run (PowerShell, from `Luminous/`):
//
//     flutter test integration_test/screenshots/page_catalog_screenshot_test.dart `
//       -d emulator-5554
//
import 'dart:io';

import 'package:integration_test/integration_test.dart';
import 'package:luminous_screenshots/luminous_screenshots.dart';
import 'package:path_provider/path_provider.dart';

import '../support/e2e_test_helpers.dart';
import '../support/screenshot_fixtures.dart';

/// Sanitises a string for use in a file name.
String slug(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

/// Builds the formatted output file name, e.g. `07_record_create.png`.
String screenshotFileName(int index, ScreenshotTarget target) {
  final ordinal = (index + 1).toString().padLeft(2, '0');
  return '${ordinal}_${slug(target.group)}_${slug(target.id)}.png';
}

/// Device-side output directory, relative to external storage.
///
/// This is the app's own external files dir, resolved at runtime through
/// `path_provider`. It is the only location the app may write to under Android
/// scoped storage — `/sdcard/Download` is owned by a different UID and fails
/// with EACCES.
///
/// It is deleted when `flutter test` uninstalls the app at teardown, so the
/// PNGs must be pulled while the run is still holding (see
/// [screenshotPullWindowSeconds]).
const String deviceOutputDirSuffix =
    'Android/data/com.devluo.luminous/files/screenshots';

/// Groups captured by the current run.
///
/// Narrowed to `shell` while iterating on populated fixture data; widen to all
/// groups once the Today page capture is confirmed correct.
const Set<String> screenshotOnlyGroups = {'shell'};

/// Seconds the run stays alive after the last capture so the PNGs can be
/// pulled off the device before teardown uninstalls the app.
const int screenshotPullWindowSeconds = 45;

/// Pumps up to [frames] × [step], stopping early once no frames are scheduled.
///
/// `pumpAndSettle` would hang on pages with an indefinite animation (a
/// spinner, a marquee, a shimmer skeleton), so settle manually with a bound.
Future<void> pumpUntilSettledOrTimeout(
  WidgetTester tester,
  Duration step,
  int frames,
) async {
  for (var f = 0; f < frames; f += 1) {
    await tester.pump(step);
    if (!tester.binding.hasScheduledFrame) {
      // Give one more frame so the last build/layout lands before capture.
      await tester.pump(step);
      return;
    }
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final screenshotCatalog = CatalogLoader().load();

  Directory? outputDir;
  final manifest = StringBuffer()
    ..writeln('# Luminous screenshot manifest')
    ..writeln()
    ..writeln('| File | Group | Page | Route | Note |')
    ..writeln('| --- | --- | --- | --- | --- |');

  setUpAll(() async {
    // Resolve the app's own external files dir through path_provider rather
    // than hardcoding `/sdcard/Android/data/<appId>/files`: the literal path
    // does not exist until the platform channel creates it, and creating it
    // by hand fails with EACCES under scoped storage.
    final base =
        await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    outputDir = Directory('${base.path}/screenshots')
      ..createSync(recursive: true);
    // ignore: avoid_print
    print('SCREENSHOT_DIR=${outputDir!.path}');
  });

  for (var i = 0; i < screenshotCatalog.length; i += 1) {
    final target = screenshotCatalog[i];
    final fileName = screenshotFileName(i, target);

    // Temporary focus: iterate on the Today page alone before spending a full
    // 45-page run. Remove this guard once the populated capture is confirmed.
    if (!screenshotOnlyGroups.contains(target.group)) continue;

    testWidgets('capture ${target.group}/${target.id}', (tester) async {
      final container = await pumpOfflineApp(
        tester,
        authSessionOverride: target.auth == CaptureAuth.signedIn
            ? SignedInAuthSessionNotifier.new
            : null,
        authRepository: E2eLucentAuthRepository(),
        todayRepository: const FixtureTodayRepository(),
        todaySuggestionBundle: buildPopulatedSuggestionBundle(),
      );

      // Route directly rather than tapping through the UI: the catalog covers
      // ~45 pages, and tapping would be far more brittle than `go`.
      container.read(appRouterProvider).go(target.route);

      // Pump generously: several pages resolve async fake data or run entry
      // animations, and a short settle captures a half-built frame.
      await pumpUntilSettledOrTimeout(tester, target.settle, target.frames);

      // Guard against silently capturing an empty state (or the login page the
      // router redirects to): assert this page's populated content actually
      // rendered before spending a capture on it.
      if (target.expectVisible != null) {
        for (final text in target.expectVisible!) {
          expect(
            find.textContaining(text),
            findsWidgets,
            reason:
                'Page ${target.group}/${target.id} did not render the '
                'populated content "$text" — the capture would be an empty '
                'state or an auth redirect, not the real page.',
          );
        }
      }

      // On Android the Flutter surface must be converted to an image before
      // takeScreenshot will produce pixels.
      await binding.convertFlutterSurfaceToImage();
      await pumpUntilSettledOrTimeout(tester, target.settle, target.frames);

      final bytes = await binding.takeScreenshot(
        fileName.replaceAll('.png', ''),
      );

      final file = File('${outputDir!.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      manifest.writeln(
        '| `$fileName` | ${target.group} | ${target.id} | '
        '`${target.route}` | ${target.note ?? ''} |',
      );

      // ignore: avoid_print
      print('CAPTURED $fileName (${bytes.length} bytes)');
    });
  }

  tearDownAll(() async {
    if (outputDir != null) {
      await File(
        '${outputDir!.path}/MANIFEST.md',
      ).writeAsString(manifest.toString(), flush: true);
      // ignore: avoid_print
      print('MANIFEST=${outputDir!.path}/MANIFEST.md');

      // `flutter test` uninstalls the app at the end of the run, which deletes
      // this directory along with every screenshot in it. Waiting for the
      // capture script to place a sentinel keeps the app alive long enough to
      // pull the PNGs; without it the run deletes its own output.
      //
      // The wait ends early as soon as the sentinel exists, so an interactive
      // run is not held hostage for the full window.
      final sentinel = File('${outputDir!.path}/.pull-complete');
      // ignore: avoid_print
      print('READY_FOR_PULL ${outputDir!.path}');
      // ignore: avoid_print
      print('Write ${sentinel.path} to release the hold.');

      final deadline = DateTime.now().add(
        const Duration(seconds: screenshotPullWindowSeconds),
      );
      while (DateTime.now().isBefore(deadline)) {
        if (sentinel.existsSync()) {
          // ignore: avoid_print
          print('PULL_CONFIRMED — releasing');
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      // ignore: avoid_print
      print('PULL_WINDOW_EXPIRED');
    }
  });
}
