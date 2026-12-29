import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/router/external_url_launcher.dart';

class _RecordingLauncher extends ExternalUrlLauncher {
  Uri? opened;

  @override
  Future<bool> open(Uri uri) async {
    opened = uri;
    return true;
  }
}

void main() {
  test('openOAuthAuthorize delegates to open off Web', () async {
    final launcher = _RecordingLauncher();
    final uri = Uri.parse('https://auth.example.com/login');

    expect(await launcher.openOAuthAuthorize(uri), isTrue);
    expect(launcher.opened, uri);
  });
}
