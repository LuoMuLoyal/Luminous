import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/pages/oauth/oauth_uris.dart';

void main() {
  group('nativeOAuthCallbackUri', () {
    test('prefers a claimed https host', () {
      final raw = nativeOAuthCallbackUri(
        OAuthProviderId.logto,
        host: 'app.example.com',
        scheme: 'com.devluo.luminous',
        returnTo: '/settings',
      );

      final uri = Uri.parse(raw!);
      expect(uri.scheme, 'https');
      expect(uri.host, 'app.example.com');
      expect(uri.path, '/login/oauth/logto');
      expect(uri.queryParameters['returnTo'], '/settings');
    });

    test('uses RFC 8252 single-slash syntax for a custom scheme', () {
      expect(
        nativeOAuthCallbackUri(
          OAuthProviderId.pocketId,
          host: '',
          scheme: 'com.devluo.luminous',
        ),
        'com.devluo.luminous:/login/oauth/pocket-id',
      );
    });

    test('returns null when neither deep link is configured', () {
      expect(
        nativeOAuthCallbackUri(OAuthProviderId.logto, host: '', scheme: ''),
        isNull,
      );
    });
  });
}
