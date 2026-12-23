import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/config/deployment_shell.dart';

void main() {
  test('detects the ohos shell marker in the entry query', () {
    expect(
      isOhosShellUri(Uri.parse('http://luminous.local/index.html?shell=ohos')),
      isTrue,
    );
    expect(
      isOhosShellUri(Uri.parse('http://luminous.local/index.html')),
      isFalse,
    );
    expect(
      isOhosShellUri(Uri.parse('https://example.com/?shell=other')),
      isFalse,
    );
  });
}
