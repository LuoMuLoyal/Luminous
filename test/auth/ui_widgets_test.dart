import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/presentation/pages/account/account_identity.dart';
import 'package:luminous/features/auth/presentation/widgets/shared/branding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  testWidgets('AuthBrandLogo renders', (tester) async {
    await tester.pumpWidget(const TestForuiApp(home: AuthBrandLogo()));
    expect(find.byType(AuthBrandLogo), findsOneWidget);
  });

  testWidgets('AuthBrandLogo with custom size', (tester) async {
    await tester.pumpWidget(const TestForuiApp(home: AuthBrandLogo(size: 80)));
    expect(find.byType(AuthBrandLogo), findsOneWidget);
  });

  group('LinkedIdentitiesSection provider labels', () {
    testWidgets('renders Logto and Pocket ID labels without a link button', (
      tester,
    ) async {
      final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
      final user = _user.copyWith(
        linkedIdentities: [
          AuthLinkedIdentity(
            id: 'id-1',
            provider: 'logto',
            email: null,
            emailVerifiedAt: null,
            linkedAt: DateTime.parse('2026-01-03T00:00:00Z'),
          ),
          AuthLinkedIdentity(
            id: 'id-2',
            provider: 'pocket-id',
            email: null,
            emailVerifiedAt: null,
            linkedAt: DateTime.parse('2026-01-04T00:00:00Z'),
          ),
        ],
      );

      await tester.pumpWidget(
        TestForuiApp(
          home: Scaffold(
            body: LinkedIdentitiesSection(
              user: user,
              isSubmitting: false,
              onUnlink: _noopUnlink,
            ),
          ),
        ),
      );

      expect(find.text(l10n.authIdentityProviderLogto), findsOneWidget);
      expect(find.text(l10n.authIdentityProviderPocketId), findsOneWidget);
      expect(
        find.byKey(const Key('wechat-identity-link-button')),
        findsNothing,
      );
    });

    testWidgets('falls back to the raw provider id for unknown values', (
      tester,
    ) async {
      final user = _user.copyWith(
        linkedIdentities: [
          AuthLinkedIdentity(
            id: 'id-1',
            provider: 'legacy',
            email: null,
            emailVerifiedAt: null,
            linkedAt: DateTime.parse('2026-01-03T00:00:00Z'),
          ),
        ],
      );

      await tester.pumpWidget(
        TestForuiApp(
          home: Scaffold(
            body: LinkedIdentitiesSection(
              user: user,
              isSubmitting: false,
              onUnlink: _noopUnlink,
            ),
          ),
        ),
      );

      expect(find.text('legacy'), findsOneWidget);
    });
  });

  group('AuthTermsNotice terms line', () {
    testWidgets('renders prefix, links and connector with no dangling word', (
      tester,
    ) async {
      final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

      await tester.pumpWidget(
        TestForuiApp(
          home: Scaffold(
            body: AuthTermsNotice(onTerms: () {}, onPrivacy: () {}),
          ),
        ),
      );

      // 前缀与连接词各自独立成键；此前靠裁剪模板尾部再按 localeName 硬编码连接词，
      // 模板一改就渲染出悬空的「与」。
      expect(find.text(l10n.authTermsAgreementPrefix), findsOneWidget);
      expect(find.text(l10n.authTermsConjunction), findsOneWidget);
      expect(find.text(l10n.authTermsOfService), findsOneWidget);
      expect(find.text(l10n.authPrivacyPolicy), findsOneWidget);
    });

    testWidgets('uses the English connector under the en locale', (
      tester,
    ) async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      await tester.pumpWidget(
        TestForuiApp(
          locale: const Locale('en'),
          home: Scaffold(
            body: AuthTermsNotice(onTerms: () {}, onPrivacy: () {}),
          ),
        ),
      );

      expect(find.text(l10n.authTermsConjunction), findsOneWidget);
    });
  });
}

Future<void> _noopUnlink(AuthLinkedIdentity identity) async {}

final _user = AuthUser(
  id: 'user-1',
  email: 'user@example.com',
  nickname: 'Lumi',
  avatar: null,
  emailVerifiedAt: DateTime.parse('2026-01-01T00:00:00Z'),
  hasPassword: true,
  createdAt: DateTime.parse('2026-01-01T00:00:00Z'),
  updatedAt: DateTime.parse('2026-01-02T00:00:00Z'),
);
