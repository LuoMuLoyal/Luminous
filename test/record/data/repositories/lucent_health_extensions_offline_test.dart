import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/database/daos/extensions/health_extension_cache.dart';
import 'package:luminous/core/database/daos/sync/pending_sync.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/features/record/data/datasources/cycle_remote.dart';
import 'package:luminous/features/record/data/datasources/labs_remote.dart';
import 'package:luminous/features/record/data/datasources/meds_remote.dart';
import 'package:luminous/features/record/data/datasources/plans_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_cycle.dart';
import 'package:luminous/features/record/data/repositories/lucent_labs.dart';
import 'package:luminous/features/record/data/repositories/lucent_meds.dart';
import 'package:luminous/features/record/data/repositories/lucent_plan.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart' as talker_pkg;

import '../../../helpers/task_either.dart';

class _MockHealthExtensionCacheDao extends Mock
    implements HealthExtensionCacheDao {}

class _MockPendingSyncDao extends Mock implements PendingSyncDao {}

class _FakeSyncWorker extends SyncWorker {
  _FakeSyncWorker({required super.pendingSyncDao})
    : super(dio: Dio(), talker: talker_pkg.Talker());

  bool flushCalled = false;

  @override
  Future<SyncFlushResult> flush() async {
    flushCalled = true;
    return const SyncFlushResult();
  }
}

typedef _EnqueueCapture = ({
  String entityType,
  String? entityId,
  String operation,
  Map<String, dynamic> request,
});

DioException _offline(String method, String path, {Object? body}) {
  return DioException(
    requestOptions: RequestOptions(
      method: method,
      path: path,
      data: body == null ? null : jsonEncode(body),
    ),
    type: DioExceptionType.connectionError,
  );
}

DioException _semanticRejection(String method, String path) {
  return DioException(
    requestOptions: RequestOptions(method: method, path: path),
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: RequestOptions(method: method, path: path),
      statusCode: 404,
      headers: Headers.fromMap(<String, List<String>>{
        Headers.contentTypeHeader: <String>['application/problem+json'],
      }),
      data: <String, dynamic>{
        'type': 'https://api.lumos.example/problems/PLAN_NOT_FOUND',
        'title': 'Not found',
        'detail': '餐单计划不存在',
        'code': 'PLAN_NOT_FOUND',
        'retryable': false,
      },
    ),
  );
}

class _FakePlansDataSource extends PlansRemoteDataSource {
  _FakePlansDataSource() : super(api: lucent.PlansApi(Dio()));

  DioException? failure;

  @override
  Future<lucent.PlanResponse> createPlan(
    lucent.CreatePlanRequest request,
  ) async {
    throw failure ?? _offline('POST', '/api/v1/plans', body: request.toJson());
  }

  @override
  Future<lucent.PlanResponse> updatePlan(
    String id,
    lucent.UpdatePlanRequest request,
  ) async {
    throw failure ??
        _offline('PATCH', '/api/v1/plans/$id', body: request.toJson());
  }

  @override
  Future<void> deletePlan(String id) async {
    throw failure ?? _offline('DELETE', '/api/v1/plans/$id');
  }
}

class _FakeLabsDataSource extends LabsRemoteDataSource {
  _FakeLabsDataSource() : super(api: lucent.LabsApi(Dio()));

  @override
  Future<lucent.LabReportResponse> createLab(
    lucent.CreateLabRequest request,
  ) async {
    throw _offline('POST', '/api/v1/labs', body: request.toJson());
  }

  @override
  Future<lucent.LabReportResponse> updateLab(
    String id,
    lucent.UpdateLabRequest request,
  ) async {
    throw _offline('PATCH', '/api/v1/labs/$id', body: request.toJson());
  }

  @override
  Future<void> deleteLab(String id) async {
    throw _offline('DELETE', '/api/v1/labs/$id');
  }
}

class _FakeMedsDataSource extends MedsRemoteDataSource {
  _FakeMedsDataSource() : super(api: lucent.MedsApi(Dio()));

  @override
  Future<lucent.StockItem> saveStock(
    String medId,
    lucent.SaveStockRequest request,
  ) async {
    throw _offline('PUT', '/api/v1/meds/stock/$medId', body: request.toJson());
  }

  @override
  Future<void> deleteStock(String medId) async {
    throw _offline('DELETE', '/api/v1/meds/stock/$medId');
  }

  @override
  Future<lucent.TaperResponse> saveTaper(
    String medId,
    lucent.SaveTaperRequest request,
  ) async {
    throw _offline('PUT', '/api/v1/meds/taper/$medId', body: request.toJson());
  }

  @override
  Future<void> deleteTaper(String medId) async {
    throw _offline('DELETE', '/api/v1/meds/taper/$medId');
  }
}

class _FakeCycleDataSource extends CycleRemoteDataSource {
  _FakeCycleDataSource() : super(api: lucent.CycleApi(Dio()));

  @override
  Future<lucent.CycleResponse> createCycle(
    lucent.CreateCycleRequest request,
  ) async {
    throw _offline('POST', '/api/v1/cycle', body: request.toJson());
  }

  @override
  Future<lucent.CycleResponse> updateCycle(
    String id,
    lucent.UpdateCycleRequest request,
  ) async {
    throw _offline('PATCH', '/api/v1/cycle/$id', body: request.toJson());
  }

  @override
  Future<void> deleteCycle(String id) async {
    throw _offline('DELETE', '/api/v1/cycle/$id');
  }
}

void main() {
  late _MockHealthExtensionCacheDao cache;
  late _MockPendingSyncDao pendingSyncDao;
  late _FakeSyncWorker syncWorker;
  _EnqueueCapture? queued;

  setUp(() {
    cache = _MockHealthExtensionCacheDao();
    pendingSyncDao = _MockPendingSyncDao();
    syncWorker = _FakeSyncWorker(pendingSyncDao: pendingSyncDao);
    queued = null;
    when(
      () => pendingSyncDao.enqueue(
        entityType: any(named: 'entityType'),
        entityId: any(named: 'entityId'),
        operation: any(named: 'operation'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((invocation) async {
      final args = invocation.namedArguments;
      queued = (
        entityType: args[#entityType] as String,
        entityId: args[#entityId] as String?,
        operation: args[#operation] as String,
        request: jsonDecode(args[#payload] as String) as Map<String, dynamic>,
      );
      return 'pending-id';
    });
  });

  _EnqueueCapture captureEnqueue() {
    final captured = queued;
    expect(captured, isNotNull, reason: 'expected a queued pending-sync item');
    return captured!;
  }

  group('LucentPlanRepository offline writes', () {
    late _FakePlansDataSource dataSource;
    late LucentPlanRepository repository;

    setUp(() {
      dataSource = _FakePlansDataSource();
      repository = LucentPlanRepository(
        dataSource: dataSource,
        cache: cache,
        pendingSyncDao: pendingSyncDao,
        syncWorker: syncWorker,
      );
    });

    test('createPlan queues POST /plans and returns Left', () async {
      final failure = await expectTaskLeft(
        repository.createPlan(
          const CreateMealPlanInput(
            title: '晚饭',
            calories: 500,
            days: 7,
            mealsPerDay: 3,
          ),
        ),
      );

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_plan');
      expect(queued.entityId, isNull);
      expect(queued.operation, 'create');
      expect(queued.request['method'], 'POST');
      expect(queued.request['path'], '/api/v1/plans');
      expect((queued.request['body'] as Map<String, dynamic>)['title'], '晚饭');
      expect(syncWorker.flushCalled, isTrue);
    });

    test('updatePlan queues PATCH /plans/:id with entityId', () async {
      final failure = await expectTaskLeft(
        repository.updatePlan(
          'plan-1',
          const UpdateMealPlanInput(
            title: '早饭',
            calories: 300,
            days: 5,
            mealsPerDay: 2,
            active: true,
            day: 1,
          ),
        ),
      );

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_plan');
      expect(queued.entityId, 'plan-1');
      expect(queued.operation, 'update');
      expect(queued.request['method'], 'PATCH');
      expect(queued.request['path'], '/api/v1/plans/plan-1');
    });

    test('deletePlan queues DELETE /plans/:id', () async {
      final failure = await expectTaskLeft(repository.deletePlan('plan-1'));

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_plan');
      expect(queued.entityId, 'plan-1');
      expect(queued.operation, 'delete');
      expect(queued.request, <String, dynamic>{
        'method': 'DELETE',
        'path': '/api/v1/plans/plan-1',
      });
    });

    test('semantic rejection is returned without queuing', () async {
      dataSource.failure = _semanticRejection('DELETE', '/api/v1/plans/x');

      final failure = await expectTaskLeft(repository.deletePlan('x'));

      expect(failure.code, 'PLAN_NOT_FOUND');
      verifyNever(
        () => pendingSyncDao.enqueue(
          entityType: any(named: 'entityType'),
          entityId: any(named: 'entityId'),
          operation: any(named: 'operation'),
          payload: any(named: 'payload'),
        ),
      );
    });
  });

  group('LucentLabsRepository offline writes', () {
    late LucentLabsRepository repository;

    setUp(() {
      repository = LucentLabsRepository(
        dataSource: _FakeLabsDataSource(),
        cache: cache,
        pendingSyncDao: pendingSyncDao,
        syncWorker: syncWorker,
      );
    });

    test('createLab queues POST /labs', () async {
      final failure = await expectTaskLeft(
        repository.createLab(
          CreateLabInput(title: '血常规', occurredAt: DateTime(2026, 12, 19)),
        ),
      );

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_lab');
      expect(queued.entityId, isNull);
      expect(queued.operation, 'create');
      expect(queued.request['method'], 'POST');
      expect(queued.request['path'], '/api/v1/labs');
    });

    test(
      'updateLab queues PATCH /labs/:id with explicit nullable fields',
      () async {
        final failure = await expectTaskLeft(
          repository.updateLab(
            'lab-1',
            UpdateLabInput(
              title: '肝肾功',
              occurredAt: DateTime(2026, 12, 19),
              results: const <LabResultInput>[],
              source: null,
            ),
          ),
        );

        expect(failure.kind, LucentFailureKind.network);
        final queued = captureEnqueue();
        expect(queued.entityType, 'health_lab');
        expect(queued.entityId, 'lab-1');
        expect(queued.operation, 'update');
        expect(queued.request['method'], 'PATCH');
        expect(queued.request['path'], '/api/v1/labs/lab-1');
        final body = queued.request['body'] as Map<String, dynamic>;
        expect(body.containsKey('source'), isTrue);
        expect(body['source'], isNull);
      },
    );

    test('deleteLab queues DELETE /labs/:id', () async {
      final failure = await expectTaskLeft(repository.deleteLab('lab-1'));

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_lab');
      expect(queued.entityId, 'lab-1');
      expect(queued.operation, 'delete');
      expect(queued.request['method'], 'DELETE');
      expect(queued.request['path'], '/api/v1/labs/lab-1');
    });
  });

  group('LucentMedsRepository offline writes', () {
    late LucentMedsRepository repository;

    setUp(() {
      repository = LucentMedsRepository(
        dataSource: _FakeMedsDataSource(),
        cache: cache,
        pendingSyncDao: pendingSyncDao,
        syncWorker: syncWorker,
      );
    });

    test('saveStock queues PUT /meds/stock/:medId', () async {
      final failure = await expectTaskLeft(
        repository.saveStock(
          'med-1',
          const SaveStockInput(stock: 12, total: 30),
        ),
      );

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_med');
      expect(queued.entityId, 'med-1');
      expect(queued.operation, 'save_stock');
      expect(queued.request['method'], 'PUT');
      expect(queued.request['path'], '/api/v1/meds/stock/med-1');
    });

    test('deleteStock queues DELETE /meds/stock/:medId', () async {
      final failure = await expectTaskLeft(repository.deleteStock('med-1'));

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_med');
      expect(queued.entityId, 'med-1');
      expect(queued.operation, 'delete_stock');
      expect(queued.request['method'], 'DELETE');
      expect(queued.request['path'], '/api/v1/meds/stock/med-1');
    });

    test('saveTaper queues PUT /meds/taper/:medId', () async {
      final failure = await expectTaskLeft(
        repository.saveTaper(
          'med-1',
          SaveTaperInput(
            startDate: DateTime(2026, 12, 19),
            phases: const <TaperPhaseInput>[
              TaperPhaseInput(dose: 10, unit: 'mg', days: 3),
            ],
          ),
        ),
      );

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_med');
      expect(queued.entityId, 'med-1');
      expect(queued.operation, 'save_taper');
      expect(queued.request['method'], 'PUT');
      expect(queued.request['path'], '/api/v1/meds/taper/med-1');
    });

    test('deleteTaper queues DELETE /meds/taper/:medId', () async {
      final failure = await expectTaskLeft(repository.deleteTaper('med-1'));

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_med');
      expect(queued.entityId, 'med-1');
      expect(queued.operation, 'delete_taper');
      expect(queued.request['method'], 'DELETE');
      expect(queued.request['path'], '/api/v1/meds/taper/med-1');
    });
  });

  group('LucentCycleRepository offline writes', () {
    late LucentCycleRepository repository;

    setUp(() {
      repository = LucentCycleRepository(
        dataSource: _FakeCycleDataSource(),
        cache: cache,
        pendingSyncDao: pendingSyncDao,
        syncWorker: syncWorker,
      );
    });

    test('createCycle queues POST /cycle', () async {
      final failure = await expectTaskLeft(
        repository.createCycle(
          CreateCycleInput(
            date: DateTime(2026, 12, 19),
            type: CycleEntryType.period,
            flow: CycleFlow.light,
          ),
        ),
      );

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_cycle');
      expect(queued.entityId, isNull);
      expect(queued.operation, 'create');
      expect(queued.request['method'], 'POST');
      expect(queued.request['path'], '/api/v1/cycle');
    });

    test('updateCycle queues PATCH /cycle/:id', () async {
      final failure = await expectTaskLeft(
        repository.updateCycle(
          'cycle-1',
          UpdateCycleInput(
            date: DateTime(2026, 12, 19),
            type: CycleEntryType.period,
            flow: CycleFlow.heavy,
            symptoms: const <String>[],
            predicted: false,
            uncertain: false,
          ),
        ),
      );

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_cycle');
      expect(queued.entityId, 'cycle-1');
      expect(queued.operation, 'update');
      expect(queued.request['method'], 'PATCH');
      expect(queued.request['path'], '/api/v1/cycle/cycle-1');
    });

    test('deleteCycle queues DELETE /cycle/:id', () async {
      final failure = await expectTaskLeft(repository.deleteCycle('cycle-1'));

      expect(failure.kind, LucentFailureKind.network);
      final queued = captureEnqueue();
      expect(queued.entityType, 'health_cycle');
      expect(queued.entityId, 'cycle-1');
      expect(queued.operation, 'delete');
      expect(queued.request['method'], 'DELETE');
      expect(queued.request['path'], '/api/v1/cycle/cycle-1');
    });
  });
}
