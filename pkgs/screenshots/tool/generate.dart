// Host entry — run under the Luminous package (not this package's pubspec).
//
// From Luminous/:
//
//     flutter test pkgs/screenshots/tool/generate.dart --update-goldens
//
// Narrow:
//
//     flutter test pkgs/screenshots/tool/generate.dart --update-goldens \
//       --plain-name "generate shell/today"
//
// Output: pkgs/screenshots/output/png/<module>/<platform>/…
import '../host/generate_suite.dart' as suite;

void main() => suite.main();
