import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/search/data/datasources/recent_searches.dart';
import '../helpers/kv_test_store.dart';

void main() {
  RecentSearchesLocalPreferences currentStore() =>
      RecentSearchesLocalPreferences(KvStore.instance);

  setUp(() async {
    KvTestStore.install(seed: {});
  });

  test('load returns an empty list when nothing is stored', () async {
    expect(await currentStore().load(), isEmpty);
  });

  test('load returns persisted keywords latest-first', () async {
    KvTestStore.install(
      seed: {
        PrefKeys.medicineSearchRecentKeywords: ['布洛芬', '阿司匹林'],
      },
    );

    expect(await currentStore().load(), ['布洛芬', '阿司匹林']);
  });

  test('add persists the keyword at the front', () async {
    final updated = await currentStore().add('布洛芬');

    expect(updated, ['布洛芬']);
    expect(await currentStore().load(), ['布洛芬']);
  });

  test('add moves an existing keyword to the front (dedup)', () async {
    await currentStore().add('阿司匹林');
    await currentStore().add('布洛芬');
    final updated = await currentStore().add('阿司匹林');

    expect(updated, ['阿司匹林', '布洛芬']);
    expect(updated, hasLength(2));
  });

  test('add caps the list at 10, dropping the oldest', () async {
    for (var i = 1; i <= 10; i++) {
      await currentStore().add('keyword $i');
    }

    // 11th add must drop 'keyword 1' (the oldest).
    final updated = await currentStore().add('keyword 11');

    expect(updated, hasLength(10));
    expect(updated.first, 'keyword 11');
    expect(updated, isNot(contains('keyword 1')));
    expect(updated.last, 'keyword 2');
  });

  test('clear removes all persisted keywords', () async {
    await currentStore().add('布洛芬');
    await currentStore().add('阿司匹林');

    await currentStore().clear();

    expect(await currentStore().load(), isEmpty);
  });

  test('persisted keywords survive across store instances', () async {
    await currentStore().add('布洛芬');
    await currentStore().add('阿司匹林');

    // A fresh instance must read back what the previous one wrote.
    final reloaded = await currentStore().load();

    expect(reloaded, ['阿司匹林', '布洛芬']);
  });
}
