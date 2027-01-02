import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/database/database.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart' as talker_pkg;

// ── Mock ───────────────────────────────────────────────────────

class MockPendingSyncDao extends Mock implements PendingSyncDao {}

// ── Helpers ────────────────────────────────────────────────────

PendingSyncEntry _createEntry({
  String id = 'entry-001',
  String entityType = 'daily_record',
  String? entityId = 'rec-001',
  String operation = 'create',
  String payload = '{}',
  int retryCount = 0,
  int maxRetry = 5,
}) {
  return PendingSyncEntry(
    id: id,
    entityType: entityType,
    entityId: entityId,
    operation: operation,
    payload: payload,
    createdAt: DateTime(2026, 7, 10),
    retryCount: retryCount,
    maxRetry: maxRetry,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock connectivity_plus platform channel so SyncWorker.start() works in tests
  const eventChannel = MethodChannel('dev.fluttercommunity.plus/connectivity');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(eventChannel, (call) async {
        if (call.method == 'getAllLocations') {
          return <Map<dynamic, dynamic>>[];
        }
        return null;
      });

  late MockPendingSyncDao mockDao;
  late talker_pkg.Talker talker;
  late SyncWorker worker;

  setUp(() {
    mockDao = MockPendingSyncDao();
    talker = talker_pkg.Talker();
    worker = SyncWorker(pendingSyncDao: mockDao, dio: Dio(), talker: talker);
  });

  group('SyncWorker.registerHandler', () {
    test('registers handler for entity type', () async {
      when(() => mockDao.fetchReady()).thenAnswer((_) async => []);
      bool handlerCalled = false;
      worker.registerHandler('daily_record', (entry) async {
        handlerCalled = true;
      });

      when(
        () => mockDao.fetchReady(),
      ).thenAnswer((_) async => [_createEntry()]);
      when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
      when(() => mockDao.remove(any())).thenAnswer((_) async {});

      await worker.flush();

      expect(handlerCalled, isTrue);
    });
  });

  group('SyncWorker.flush', () {
    test('does nothing when no pending items', () async {
      when(() => mockDao.fetchReady()).thenAnswer((_) async => []);

      await worker.flush();

      verify(() => mockDao.fetchReady()).called(1);
      verifyNever(() => mockDao.markSyncing(any()));
      verifyNever(() => mockDao.remove(any()));
      verifyNever(
        () => mockDao.markFailed(
          any(),
          raw: any(named: 'raw'),
          details: any(named: 'details'),
        ),
      );
    });

    test('replays entry successfully and removes it', () async {
      final entry = _createEntry(id: 'sync-001');
      when(() => mockDao.fetchReady()).thenAnswer((_) async => [entry]);
      when(() => mockDao.markSyncing('sync-001')).thenAnswer((_) async {});
      when(() => mockDao.remove('sync-001')).thenAnswer((_) async {});

      bool handlerCalled = false;
      worker.registerHandler('daily_record', (e) async {
        handlerCalled = true;
        expect(e.id, 'sync-001');
      });

      await worker.flush();

      expect(handlerCalled, isTrue);
      verify(() => mockDao.markSyncing('sync-001')).called(1);
      verify(() => mockDao.remove('sync-001')).called(1);
      verifyNever(
        () => mockDao.markFailed(
          any(),
          raw: any(named: 'raw'),
          details: any(named: 'details'),
        ),
      );
    });

    test(
      'returns a summary of synced, retryable and permanent items',
      () async {
        final ok = _createEntry(id: 'ok');
        final retryable = _createEntry(id: 'retryable');
        final permanent = _createEntry(
          id: 'permanent',
          retryCount: 4,
          maxRetry: 5,
        );
        when(
          () => mockDao.fetchReady(),
        ).thenAnswer((_) async => [ok, retryable, permanent]);
        when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
        when(() => mockDao.remove(any())).thenAnswer((_) async {});
        when(
          () => mockDao.markFailed(
            any(),
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        ).thenAnswer((_) async {});

        worker.registerHandler('daily_record', (e) async {
          if (e.id != 'ok') throw StateError('replay failed');
        });

        final result = await worker.flush();

        expect(result.synced, 1);
        expect(result.retryable, 1);
        expect(result.permanent, 1);
        expect(result.pending, 1);
        expect(result.error, isNull);
        expect(result.shouldRetry, isTrue);
      },
    );

    test('reports an aborted pass so a background worker retries', () async {
      when(() => mockDao.fetchReady()).thenThrow(StateError('database lost'));

      final result = await worker.flush();

      expect(result.error, isNotNull);
      expect(result.shouldRetry, isTrue);
    });

    test('marks failed on DioException and does not remove', () async {
      final entry = _createEntry(id: 'fail-001');
      when(() => mockDao.fetchReady()).thenAnswer((_) async => [entry]);
      when(() => mockDao.markSyncing('fail-001')).thenAnswer((_) async {});
      when(
        () => mockDao.markFailed(
          'fail-001',
          raw: any(named: 'raw'),
          details: any(named: 'details'),
        ),
      ).thenAnswer((_) async {});

      worker.registerHandler('daily_record', (e) async {
        throw DioException(
          requestOptions: RequestOptions(path: '/api/v1/test'),
          type: DioExceptionType.connectionError,
        );
      });

      await worker.flush();

      verify(() => mockDao.markSyncing('fail-001')).called(1);
      verify(
        () => mockDao.markFailed(
          'fail-001',
          raw: any(named: 'raw'),
          details: any(named: 'details'),
        ),
      ).called(1);
      verifyNever(() => mockDao.remove(any()));
    });

    test(
      'parks a non-retryable DioException instead of spending attempts',
      () async {
        final entry = _createEntry(
          id: 'rejected-001',
          retryCount: 1,
          maxRetry: 5,
        );
        when(() => mockDao.fetchReady()).thenAnswer((_) async => [entry]);
        when(
          () => mockDao.markSyncing('rejected-001'),
        ).thenAnswer((_) async {});
        when(
          () => mockDao.markPermanentlyFailed(
            'rejected-001',
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        ).thenAnswer((_) async {});

        worker.registerHandler('daily_record', (e) async {
          throw DioException(
            requestOptions: RequestOptions(path: '/api/v1/test'),
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: RequestOptions(path: '/api/v1/test'),
              statusCode: 400,
              headers: Headers.fromMap({
                Headers.contentTypeHeader: ['application/problem+json'],
              }),
              data: const {
                'type': 'https://api.lumos.example/problems/dose-log-target',
                'code': 'DOSE_LOG_TARGET_UNRESOLVED',
                'title': 'Dose log target could not be matched',
                'detail':
                    'The request does not identify which dose log it '
                    'refers to.',
                'retryable': false,
              },
            ),
          );
        });

        await worker.flush();

        verify(
          () => mockDao.markPermanentlyFailed(
            'rejected-001',
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        ).called(1);
        // The item must not also consume a regular retry, or it would surface
        // as "still retrying" when the server has already given a final answer.
        verifyNever(
          () => mockDao.markFailed(
            any(),
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        );
        verifyNever(() => mockDao.remove(any()));
      },
    );

    test(
      'keeps retrying when the server declares the failure retryable',
      () async {
        final entry = _createEntry(
          id: 'retryable-001',
          retryCount: 1,
          maxRetry: 5,
        );
        when(() => mockDao.fetchReady()).thenAnswer((_) async => [entry]);
        when(
          () => mockDao.markSyncing('retryable-001'),
        ).thenAnswer((_) async {});
        when(
          () => mockDao.markFailed(
            'retryable-001',
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        ).thenAnswer((_) async {});

        worker.registerHandler('daily_record', (e) async {
          throw DioException(
            requestOptions: RequestOptions(path: '/api/v1/test'),
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: RequestOptions(path: '/api/v1/test'),
              statusCode: 503,
              headers: Headers.fromMap({
                Headers.contentTypeHeader: ['application/problem+json'],
              }),
              data: const {
                'type': 'https://api.lumos.example/problems/dependency',
                'code': 'DEPENDENCY_UNAVAILABLE',
                'title': 'Service unavailable',
                'detail': 'Upstream is unavailable.',
                'retryable': true,
              },
            ),
          );
        });

        await worker.flush();

        verify(
          () => mockDao.markFailed(
            'retryable-001',
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        ).called(1);
        verifyNever(
          () => mockDao.markPermanentlyFailed(
            any(),
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        );
      },
    );

    test(
      'keeps flushing remaining items when the failure write itself throws',
      () async {
        // A throwing failure write must not escape _replayEntry: the entry
        // would stay marked as syncing and silently vanish from the queue,
        // and every item after it would be abandoned for this flush.
        final failing = _createEntry(id: 'write-fail-001');
        final healthy = _createEntry(id: 'write-ok-002');
        when(
          () => mockDao.fetchReady(),
        ).thenAnswer((_) async => [failing, healthy]);
        when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
        when(() => mockDao.remove(any())).thenAnswer((_) async {});
        when(
          () => mockDao.markFailed(
            'write-fail-001',
            raw: any(named: 'raw'),
            details: any(named: 'details'),
          ),
        ).thenThrow(StateError('database is closed'));

        worker.registerHandler('daily_record', (e) async {
          if (e.id == 'write-fail-001') {
            throw StateError('handler exploded');
          }
        });

        await worker.flush();

        verify(() => mockDao.markSyncing('write-ok-002')).called(1);
        verify(() => mockDao.remove('write-ok-002')).called(1);
      },
    );

    test('marks failed on generic exception and does not remove', () async {
      final entry = _createEntry(id: 'generic-fail');
      when(() => mockDao.fetchReady()).thenAnswer((_) async => [entry]);
      when(() => mockDao.markSyncing('generic-fail')).thenAnswer((_) async {});
      when(
        () => mockDao.markFailed(
          'generic-fail',
          raw: any(named: 'raw'),
          details: any(named: 'details'),
        ),
      ).thenAnswer((_) async {});

      worker.registerHandler('daily_record', (e) async {
        throw StateError('unexpected error');
      });

      await worker.flush();

      verify(
        () => mockDao.markFailed(
          'generic-fail',
          raw: any(named: 'raw'),
          details: any(named: 'details'),
        ),
      ).called(1);
      verifyNever(() => mockDao.remove(any()));
    });

    test('skips entry when no handler registered for entity type', () async {
      final entry = _createEntry(id: 'no-handler', entityType: 'unknown_type');
      when(() => mockDao.fetchReady()).thenAnswer((_) async => [entry]);
      when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
      when(() => mockDao.remove(any())).thenAnswer((_) async {});

      await worker.flush();

      // Should NOT call markSyncing or remove since no handler
      verifyNever(() => mockDao.markSyncing(any()));
      verifyNever(() => mockDao.remove(any()));
    });

    test('replays multiple entries in order', () async {
      final entries = [
        _createEntry(id: 'entry-1', entityId: 'rec-1'),
        _createEntry(id: 'entry-2', entityId: 'rec-2'),
        _createEntry(id: 'entry-3', entityId: 'rec-3'),
      ];
      when(() => mockDao.fetchReady()).thenAnswer((_) async => entries);
      when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
      when(() => mockDao.remove(any())).thenAnswer((_) async {});

      final processedIds = <String>[];
      worker.registerHandler('daily_record', (e) async {
        processedIds.add(e.entityId!);
      });

      await worker.flush();

      expect(processedIds, ['rec-1', 'rec-2', 'rec-3']);
      verify(() => mockDao.remove('entry-1')).called(1);
      verify(() => mockDao.remove('entry-2')).called(1);
      verify(() => mockDao.remove('entry-3')).called(1);
    });

    test('prevents concurrent flush calls', () async {
      final entry = _createEntry(id: 'concurrent-001');
      when(() => mockDao.fetchReady()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 50));
        return [entry];
      });
      when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
      when(() => mockDao.remove(any())).thenAnswer((_) async {});

      worker.registerHandler('daily_record', (e) async {});

      // Call flush twice concurrently
      await Future.wait([worker.flush(), worker.flush()]);

      // fetchReady should only be called once due to _isFlushing guard
      verify(() => mockDao.fetchReady()).called(1);
    });

    test('recovers from unexpected error in flush', () async {
      when(
        () => mockDao.fetchReady(),
      ).thenThrow(StateError('database connection lost'));

      // Should not throw — error is caught internally
      await worker.flush();

      verify(() => mockDao.fetchReady()).called(1);
    });
  });

  group('SyncWorker.start / stop', () {
    test('start and stop do not throw', () {
      // start() begins listening to connectivity changes.
      // In test environment without platform channels, this should
      unawaited(
        // not throw during start/stop lifecycle.
        worker.start(),
      );
      worker.stop();
    });

    test('stop is safe to call without start', () {
      worker.stop();
      // No exception thrown
    });

    test('start can be called multiple times safely', () {
      unawaited(worker.start());
      unawaited(worker.start());
      worker.stop();
    });
  });

  group('SyncWorker — handler interaction patterns', () {
    test('handler receives full entry with payload and operation', () async {
      final entry = _createEntry(
        id: 'detail-001',
        entityType: 'daily_record',
        entityId: 'rec-detail',
        operation: 'update',
        payload: '{"value":"500","unit":"ml"}',
      );
      when(() => mockDao.fetchReady()).thenAnswer((_) async => [entry]);
      when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
      when(() => mockDao.remove(any())).thenAnswer((_) async {});

      PendingSyncEntry? receivedEntry;
      worker.registerHandler('daily_record', (e) async {
        receivedEntry = e;
      });

      await worker.flush();

      expect(receivedEntry, isNotNull);
      expect(receivedEntry!.id, 'detail-001');
      expect(receivedEntry!.entityType, 'daily_record');
      expect(receivedEntry!.entityId, 'rec-detail');
      expect(receivedEntry!.operation, 'update');
      expect(receivedEntry!.payload, '{"value":"500","unit":"ml"}');
    });

    test('different entity types use different handlers', () async {
      final dailyEntry = _createEntry(
        id: 'daily-001',
        entityType: 'daily_record',
      );
      final medicineEntry = _createEntry(
        id: 'med-001',
        entityType: 'medicine_dose_log',
      );
      when(
        () => mockDao.fetchReady(),
      ).thenAnswer((_) async => [dailyEntry, medicineEntry]);
      when(() => mockDao.markSyncing(any())).thenAnswer((_) async {});
      when(() => mockDao.remove(any())).thenAnswer((_) async {});

      final dailyHandlerCalled = <String>[];
      final medicineHandlerCalled = <String>[];

      worker.registerHandler('daily_record', (e) async {
        dailyHandlerCalled.add(e.id);
      });
      worker.registerHandler('medicine_dose_log', (e) async {
        medicineHandlerCalled.add(e.id);
      });

      await worker.flush();

      expect(dailyHandlerCalled, ['daily-001']);
      expect(medicineHandlerCalled, ['med-001']);
    });
  });

  group('SyncWorker — Wi-Fi only sync preference', () {
    late MemoryKvStore store;

    setUp(() {
      store = MemoryKvStore();
      KvStore.installForTesting(store);
    });

    tearDown(KvStore.clearForTesting);

    test('skips flush on cellular when wifiOnly is selected', () async {
      await store.set(PrefKeys.settingsDataStorageSyncPreference, 'wifiOnly');
      final wifiWorker = SyncWorker(
        pendingSyncDao: mockDao,
        dio: Dio(),
        talker: talker,
        preferences: store,
        checkConnectivity: () async => [ConnectivityResult.mobile],
      );
      final result = await wifiWorker.flush();
      expect(result.synced, 0);
      verifyNever(() => mockDao.fetchReady());
    });

    test('flushes on Wi-Fi when wifiOnly is selected', () async {
      await store.set(PrefKeys.settingsDataStorageSyncPreference, 'wifiOnly');
      when(() => mockDao.fetchReady()).thenAnswer((_) async => []);
      final wifiWorker = SyncWorker(
        pendingSyncDao: mockDao,
        dio: Dio(),
        talker: talker,
        preferences: store,
        checkConnectivity: () async => [ConnectivityResult.wifi],
      );
      await wifiWorker.flush();
      verify(() => mockDao.fetchReady()).called(1);
    });

    test('allows cellular when wifiAndMobile is selected', () async {
      await store.set(
        PrefKeys.settingsDataStorageSyncPreference,
        'wifiAndMobile',
      );
      when(() => mockDao.fetchReady()).thenAnswer((_) async => []);
      final worker = SyncWorker(
        pendingSyncDao: mockDao,
        dio: Dio(),
        talker: talker,
        preferences: store,
        checkConnectivity: () async => [ConnectivityResult.mobile],
      );
      await worker.flush();
      verify(() => mockDao.fetchReady()).called(1);
    });
  });
}
