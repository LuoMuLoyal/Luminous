import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/widgets/shared/oauth_panels.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

const _providers = [
  AuthProvider(id: OAuthProviderId.logto, kind: AuthProviderKind.oauth),
  AuthProvider(id: OAuthProviderId.pocketId, kind: AuthProviderKind.passkey),
];

OAuthButtonRow _buildRow({
  List<AuthProvider> providers = _providers,
  bool isStarting = false,
  bool isCompleting = false,
  OAuthProviderId? activeProvider,
  ValueChanged<OAuthProviderId>? onStart,
}) {
  return OAuthButtonRow(
    providers: providers,
    isStarting: isStarting,
    isCompleting: isCompleting,
    activeProvider: activeProvider,
    onStart: onStart ?? (_) {},
  );
}

void main() {
  setUp(() {
    KvTestStore.install();
  });

  testWidgets('renders nothing when no providers are configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(body: _buildRow(providers: const [])),
      ),
    );

    expect(find.byType(FButton), findsNothing);
    expect(find.text('或使用其他方式登录'), findsNothing);
  });

  testWidgets('renders one button per provider and starts the tapped one', (
    tester,
  ) async {
    OAuthProviderId? started;
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: _buildRow(onStart: (provider) => started = provider),
        ),
      ),
    );

    expect(find.byKey(const Key('logto-login-start-button')), findsOneWidget);
    expect(
      find.byKey(const Key('pocket-id-login-start-button')),
      findsOneWidget,
    );
    expect(find.text('第三方账号登录'), findsOneWidget);
    expect(find.text('使用通行密钥登录'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pocket-id-login-start-button')));
    await tester.pumpAndSettle();

    expect(started, OAuthProviderId.pocketId);
  });

  testWidgets('disables all provider buttons while a login is in flight', (
    tester,
  ) async {
    OAuthProviderId? started;
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: _buildRow(
            isStarting: true,
            activeProvider: OAuthProviderId.logto,
            onStart: (provider) => started = provider,
          ),
        ),
      ),
    );

    final button = tester.widget<FButton>(
      find.byKey(const Key('pocket-id-login-start-button')),
    );
    expect(button.onPress, isNull);
    expect(find.byType(FCircularProgress), findsOneWidget);
    expect(started, isNull);
  });
}
