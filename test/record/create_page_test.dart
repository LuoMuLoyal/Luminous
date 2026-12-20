import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/features/record/domain/entities/candidates.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/presentation/pages/create.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/test_helpers.dart';
import '../helpers/kv_test_store.dart';
import '../helpers/mocks/health_context.dart';

class _FakeRepo extends DailyRecordRepository {
  @override
  TaskEither<LucentFailure, DailyRecordItem> get(String id) =>
      throw UnimplementedError();
  @override
  TaskEither<LucentFailure, DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  }) => throw UnimplementedError();
  @override
  TaskEither<LucentFailure, DailyRecordSummaryData> fetchSummary(String date) =>
      throw UnimplementedError();
  @override
  TaskEither<LucentFailure, DailyRecordAttachmentInput> uploadImage(
    DailyRecordImageUploadInput input,
  ) => throw UnimplementedError();
  @override
  TaskEither<LucentFailure, DailyRecordCandidateResult> generateCandidates({
    required String text,
    required String occurredAt,
  }) => throw UnimplementedError();
  @override
  TaskEither<LucentFailure, DailyRecordItem> create(
    DailyRecordCreateInput input,
  ) => throw UnimplementedError();
  @override
  TaskEither<LucentFailure, DailyRecordItem> update(
    String id,
    DailyRecordUpdateInput input,
  ) => throw UnimplementedError();
  @override
  TaskEither<LucentFailure, void> delete(String id) => TaskEither.right(null);
}

void main() {
  testWidgets('RecordCreatePage renders when authenticated', (tester) async {
    KvTestStore.install(seed: const <String, Object>{});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(() => SignedInAuthSessionNotifier()),
          dailyRecordRepositoryProvider.overrideWithValue(_FakeRepo()),
          healthContextSnapshotProvider.overrideWith(
            (ref) async => testHealthSnapshot(),
          ),
        ],
        child: TestAuthApp(
          router: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (_, _) => const RecordCreatePage()),
              GoRoute(
                path: '/home',
                builder: (_, _) => const Scaffold(body: Text('Home')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RecordCreatePage), findsOneWidget);
  });

  testWidgets(
    'authenticated user sees missing health context at record time and can '
    'open the matching form',
    (tester) async {
      KvTestStore.install(seed: const <String, Object>{});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(
              () => SignedInAuthSessionNotifier(),
            ),
            dailyRecordRepositoryProvider.overrideWithValue(_FakeRepo()),
            healthContextSnapshotProvider.overrideWith(
              (ref) async => testHealthSnapshot(),
            ),
          ],
          child: TestAuthApp(
            router: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(path: '/', builder: (_, _) => const RecordCreatePage()),
                GoRoute(
                  path: '/profile',
                  builder: (_, state) => Scaffold(
                    body: Text('profile:${state.uri.queryParameters['field']}'),
                  ),
                ),
                GoRoute(
                  path: '/mine/allergy/new',
                  builder: (_, _) => const Scaffold(body: Text('allergy')),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('完善健康档案'), findsOneWidget);
      expect(
        find.byKey(const Key('record-health-prompt-action')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('record-health-prompt-action')));
      await tester.pumpAndSettle();

      expect(find.text('profile:birthDate'), findsOneWidget);
    },
  );
}
