import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/router/external_url_launcher.dart';

class _RecordingLauncher extends ExternalUrlLauncher {
  Uri? opened;
  Uri? openedInApp;
  bool inAppResult = true;

  @override
  Future<bool> open(Uri uri) async {
    opened = uri;
    return true;
  }

  @override
  Future<bool> openInAppBrowser(Uri uri) async {
    openedInApp = uri;
    return inAppResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('openOAuthAuthorize delegates to open on desktop', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final launcher = _RecordingLauncher();
    final uri = Uri.parse('https://auth.example.com/login');

    expect(await launcher.openOAuthAuthorize(uri), isTrue);
    expect(launcher.opened, uri);
    expect(launcher.openedInApp, isNull);
  });

  test('openOAuthAuthorize uses in-app browser tab on Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final launcher = _RecordingLauncher();
    final uri = Uri.parse('https://auth.example.com/login');

    expect(await launcher.openOAuthAuthorize(uri), isTrue);
    expect(launcher.openedInApp, uri);
    expect(launcher.opened, isNull);
  });

  test(
    'openOAuthAuthorize falls back to external browser when tab fails',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final launcher = _RecordingLauncher()..inAppResult = false;
      final uri = Uri.parse('https://auth.example.com/login');

      expect(await launcher.openOAuthAuthorize(uri), isTrue);
      expect(launcher.openedInApp, uri);
      expect(launcher.opened, uri);
    },
  );

  test('authenticateOAuth invokes the iOS auth session channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    const channel = MethodChannel('com.devluo.luminous/auth_session');
    MethodCall? received;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          received = call;
          return 'com.devluo.luminous:/login/oauth/logto?code=c1&state=s1';
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final result = await const ExternalUrlLauncher().authenticateOAuth(
      Uri.parse('https://auth.example.com/authorize'),
      callbackUri: Uri.parse('com.devluo.luminous:/login/oauth/logto'),
    );

    expect(received?.method, 'authenticate');
    expect(received?.arguments, {
      'url': 'https://auth.example.com/authorize',
      'callbackScheme': 'com.devluo.luminous',
    });
    expect(
      result.toString(),
      'com.devluo.luminous:/login/oauth/logto?code=c1&state=s1',
    );
  });

  test('authenticateOAuth maps HTTPS callbacks to host and path', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    const channel = MethodChannel('com.devluo.luminous/auth_session');
    Map<Object?, Object?>? arguments;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          arguments = call.arguments as Map<Object?, Object?>?;
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final result = await const ExternalUrlLauncher().authenticateOAuth(
      Uri.parse('https://auth.example.com/authorize'),
      callbackUri: Uri.parse('https://app.example.com/login/oauth/pocket-id'),
    );

    expect(arguments, {
      'url': 'https://auth.example.com/authorize',
      'callbackScheme': 'https',
      'httpsHost': 'app.example.com',
      'httpsPath': '/login/oauth/pocket-id',
    });
    expect(result, isNull);
  });

  test('authenticateOAuth rejects non-iOS platforms', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    await expectLater(
      const ExternalUrlLauncher().authenticateOAuth(
        Uri.parse('https://auth.example.com/authorize'),
        callbackUri: Uri.parse('com.devluo.luminous:/login/oauth/logto'),
      ),
      throwsUnsupportedError,
    );
  });
}
