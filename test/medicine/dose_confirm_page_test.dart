import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/notifications/local_notification_gateway.dart';
import 'package:luminous/core/router/medicine/routes.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/medicine/domain/entities/workspace.dart';
import 'package:luminous/features/medicine/domain/repositories/dose_log.dart';
import 'package:luminous/features/medicine/presentation/pages/dose_confirm.dart';
import 'package:luminous/features/medicine/presentation/providers/data_access.dart';
import 'package:luminous/features/medicine/presentation/providers/workspace.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/test_helpers.dart';
import '../helpers/kv_test_store.dart';
import '../helpers/mocks/health_context.dart';
import '../helpers/test_forui_app.dart';

class _FakeDoseLogRepository implements DoseLogRepository {
  final List<
    ({
      String medicineId,
      String status,
      String date,
      String? reminderId,
      String? scheduledTime,
    })
  >
  marks = [];

  bool fail = false;

  @override
  TaskEither<LucentFailure, DoseLogItem> mark({
    required String currentMedicineId,
    required String status,
    required String date,
    String? reminderId,
    String? scheduledTime,
  }) {
    if (fail) {
      return TaskEither.left(
        LucentFailure.network(
          message: 'network down',
          networkErrorCode: NetworkErrorCode.connectionError,
        ),
      );
    }
    marks.add((
      medicineId: currentMedicineId,
      status: status,
      date: date,
      reminderId: reminderId,
      scheduledTime: scheduledTime,
    ));
    return TaskEither.right(
      DoseLogItem(
        id: 'dose-log-1',
        currentMedicineId: currentMedicineId,
        reminderId: reminderId,
        status: DoseLogStatus.values.firstWhere((s) => s.name == status),
        scheduledFor: date,
        scheduledTime: scheduledTime,
        createdAt: '2026-06-10T21:30:00Z',
        updatedAt: '2026-06-10T21:30:00Z',
      ),
    );
  }

  @override
  TaskEither<LucentFailure, List<DoseLogItem>> fetchForDate(String date) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, DoseLogItem> create(
    String currentMedicineId,
    String status,
    String date,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, DoseLogItem> update(
    String doseLogId,
    String status,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> delete(
    String doseLogId, {
    required String date,
  }) => throw UnimplementedError();
}

class _FakeGateway extends LocalNotificationGateway {
  final List<int> cancelledIds = <int>[];
  final List<
    ({int id, String title, String body, DateTime scheduledAt, String? payload})
  >
  scheduled =
      <
        ({
          int id,
          String title,
          String body,
          DateTime scheduledAt,
          String? payload,
        })
      >[];
  bool scheduleResult = true;

  @override
  Future<bool> ensureInitialized() async => true;

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<bool> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required bool playSound,
    required String channelName,
    required String channelDescription,
    String? payload,
    bool enableVibration = true,
  }) async {
    scheduled.add((
      id: id,
      title: title,
      body: body,
      scheduledAt: scheduledAt,
      payload: payload,
    ));
    return scheduleResult;
  }
}

const _medicine = CurrentMedicineItem(
  id: 'med-1',
  source: 'manual',
  sourceRefId: null,
  displayName: '阿托伐他汀钙片',
  strengthText: '20mg',
  doseText: '1片',
  route: null,
  startedAt: null,
  endedAt: null,
  isCurrent: true,
  note: null,
  createdAt: '2026-06-01T00:00:00Z',
  updatedAt: '2026-06-01T00:00:00Z',
);

GoRouter _router({
  String reminderId = 'rem-1',
  String date = '2026-06-10',
  String time = '21:30',
  String? currentMedicineId = 'med-1',
  int? notificationId = 5,
}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open-confirm'),
              onPressed: () => context.push(
                MedicineRoutes.doseConfirm(
                  reminderId: reminderId,
                  date: date,
                  time: time,
                  currentMedicineId: currentMedicineId,
                  notificationId: notificationId,
                ),
              ),
              child: const Text('home'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/medicine/dose-confirm',
        builder: (context, state) {
          final query = state.uri.queryParameters;
          return MedicineDoseConfirmPage(
            reminderId: query['reminderId'] ?? '',
            date: query['date'] ?? '',
            time: query['time'] ?? '',
            currentMedicineId: query['currentMedicineId'],
            notificationId: int.tryParse(query['notificationId'] ?? ''),
          );
        },
      ),
    ],
  );
}

MedicineWorkspace _workspaceForReminder() {
  return const MedicineWorkspace(
    hero: MedicineHero(
      metricDosesToday: '1',
      metricAdherence: '--',
      metricNextDose: '--',
    ),
    quickActions: <MedicineQuickAction>[],
    plan: MedicinePlanSurface(
      items: [
        MedicinePlanItem(
          color: SemanticColor.primary,
          nameKey: MedicineCopy.genericName,
          dosageKey: MedicineCopy.genericDosage,
          scheduleKey: MedicineCopy.genericSchedule,
          slots: [
            MedicineDoseSlot(
              reminderId: 'rem-1',
              scheduledTime: '21:30',
              rawTime: '21:30',
              statusKey: MedicineCopy.doseStatusPending,
              status: MedicineDoseStatus.pending,
            ),
          ],
          stateKey: MedicineCopy.doseStatusPending,
          stateColor: SemanticColor.primary,
          currentMedicineId: 'med-1',
        ),
      ],
    ),
  );
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required _FakeDoseLogRepository repository,
  required _FakeGateway gateway,
  GoRouter? router,
  MedicineWorkspace? workspace,
}) async {
  KvTestStore.install(seed: const <String, Object>{});
  addTearDown(KvTestStore.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authSessionProvider.overrideWith(() => SignedInAuthSessionNotifier()),
        doseLogRepositoryProvider.overrideWithValue(repository),
        localNotificationGatewayProvider.overrideWithValue(gateway),
        healthContextSnapshotProvider.overrideWith(
          (ref) async => testHealthSnapshot(currentMedicines: [_medicine]),
        ),
        medicineWorkspaceProvider.overrideWith(
          (ref) async => workspace ?? MedicineWorkspace.signedOut(),
        ),
      ],
      child: TestForuiRouterApp(
        showToaster: true,
        routerConfig: router ?? _router(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('open-confirm')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('taken marks this dose, cancels the notification, and pops', (
    tester,
  ) async {
    final repository = _FakeDoseLogRepository();
    final gateway = _FakeGateway();
    await _pumpPage(tester, repository: repository, gateway: gateway);

    expect(find.text('确认本次用药'), findsOneWidget);
    expect(find.text('阿托伐他汀钙片'), findsOneWidget);
    expect(find.text('2026-06-10 21:30'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dose-confirm-taken')));
    await tester.pumpAndSettle();

    expect(repository.marks, hasLength(1));
    final mark = repository.marks.single;
    expect(mark.medicineId, 'med-1');
    expect(mark.reminderId, 'rem-1');
    expect(mark.scheduledTime, '21:30');
    expect(mark.date, '2026-06-10');
    expect(mark.status, 'taken');
    expect(gateway.cancelledIds, contains(5));
    expect(find.byKey(const Key('open-confirm')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('skipped marks this dose as skipped', (tester) async {
    final repository = _FakeDoseLogRepository();
    final gateway = _FakeGateway();
    await _pumpPage(tester, repository: repository, gateway: gateway);

    await tester.tap(find.byKey(const Key('dose-confirm-skipped')));
    await tester.pumpAndSettle();

    expect(repository.marks, hasLength(1));
    expect(repository.marks.single.status, 'skipped');
    expect(gateway.cancelledIds, contains(5));
    expect(find.byKey(const Key('open-confirm')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('snooze schedules a follow-up reminder without marking dose', (
    tester,
  ) async {
    final repository = _FakeDoseLogRepository();
    final gateway = _FakeGateway();
    await _pumpPage(tester, repository: repository, gateway: gateway);

    await tester.tap(find.byKey(const Key('dose-confirm-snooze')));
    await tester.pumpAndSettle();

    expect(repository.marks, isEmpty);
    expect(gateway.cancelledIds, contains(5));
    expect(gateway.scheduled, hasLength(1));
    final scheduled = gateway.scheduled.single;
    expect(scheduled.id, 5);
    expect(scheduled.scheduledAt.isAfter(DateTime.now()), isTrue);
    expect(scheduled.payload, contains('"action":"medicine_reminder"'));
    expect(scheduled.payload, contains('"reminderId":"rem-1"'));
    expect(scheduled.payload, contains('"currentMedicineId":"med-1"'));
    expect(find.byKey(const Key('open-confirm')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('legacy payload resolves medicine from the cached workspace', (
    tester,
  ) async {
    final repository = _FakeDoseLogRepository();
    final gateway = _FakeGateway();
    await _pumpPage(
      tester,
      repository: repository,
      gateway: gateway,
      router: _router(currentMedicineId: null),
      workspace: _workspaceForReminder(),
    );

    // No currentMedicineId in the route: the page resolves it from the cached
    // medicine workspace by the reminder slot and still completes the mark.
    expect(find.text('没有找到这次提醒对应的药品'), findsNothing);
    await tester.tap(find.byKey(const Key('dose-confirm-taken')));
    await tester.pumpAndSettle();

    expect(repository.marks, hasLength(1));
    expect(repository.marks.single.medicineId, 'med-1');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('missing medicine reports an explicit message instead of mark', (
    tester,
  ) async {
    final repository = _FakeDoseLogRepository();
    final gateway = _FakeGateway();
    await _pumpPage(
      tester,
      repository: repository,
      gateway: gateway,
      router: _router(currentMedicineId: null),
    );

    expect(find.text('没有找到这次提醒对应的药品'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dose-confirm-taken')));
    await tester.pumpAndSettle();

    expect(repository.marks, isEmpty);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('failed mark stays on the confirmation surface', (tester) async {
    final repository = _FakeDoseLogRepository()..fail = true;
    final gateway = _FakeGateway();
    await _pumpPage(tester, repository: repository, gateway: gateway);

    await tester.tap(find.byKey(const Key('dose-confirm-taken')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dose-confirm-taken')), findsOneWidget);
    expect(gateway.cancelledIds, isEmpty);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('failed snooze keeps the page open', (tester) async {
    final repository = _FakeDoseLogRepository();
    final gateway = _FakeGateway()..scheduleResult = false;
    await _pumpPage(tester, repository: repository, gateway: gateway);

    await tester.tap(find.byKey(const Key('dose-confirm-snooze')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dose-confirm-snooze')), findsOneWidget);
    expect(gateway.scheduled, hasLength(1));
    await tester.pump(const Duration(seconds: 2));
  });
}
