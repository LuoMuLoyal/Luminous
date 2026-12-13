import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/settings/data/datasources/skills_remote.dart';
import 'package:luminous/features/settings/data/repositories/skills.dart';
import 'package:luminous/features/settings/domain/entities/skill.dart';

import '../helpers/task_either.dart';

class _FakeSkillsRemote extends SkillsRemoteDataSource {
  _FakeSkillsRemote() : super(api: lucent.SkillsApi(Dio()));

  lucent.SkillListResponse? listResponse;
  lucent.CreateSkillRequest? lastCreate;
  lucent.UpdateSkillRequest? lastUpdate;
  String? lastDeletedId;

  @override
  Future<lucent.SkillListResponse> listInstalled({int? limit}) async {
    return listResponse ?? lucent.SkillListResponse(items: const []);
  }

  @override
  Future<lucent.SkillResponse> create({
    required lucent.CreateSkillRequest request,
  }) async {
    lastCreate = request;
    return lucent.SkillResponse(
      id: 's1',
      slug: request.slug,
      name: request.name,
      description: request.description,
      body: request.body,
      allowedTools: request.allowedTools,
      enabled: true,
      createdAt: '2026-12-13T00:00:00Z',
      updatedAt: '2026-12-13T00:00:00Z',
    );
  }

  @override
  Future<lucent.SkillResponse> update({
    required String id,
    required lucent.UpdateSkillRequest request,
  }) async {
    lastUpdate = request;
    return lucent.SkillResponse(
      id: id,
      slug: 'summarize',
      name: request.name ?? 'Summarize',
      description: request.description ?? '',
      body: request.body ?? '',
      allowedTools: request.allowedTools,
      enabled: request.enabled ?? true,
      createdAt: '2026-12-13T00:00:00Z',
      updatedAt: '2026-12-13T00:00:00Z',
    );
  }

  @override
  Future<void> delete(String id) async {
    lastDeletedId = id;
  }
}

void main() {
  group('LucentSkillsRepository', () {
    test('maps installed list', () async {
      final remote = _FakeSkillsRemote()
        ..listResponse = lucent.SkillListResponse(
          items: [
            lucent.SkillListResponseItems(
              id: 's1',
              slug: 'summarize',
              name: 'Summarize',
              description: 'Summarize long text',
              body: 'You summarize.',
              allowedTools: const ['get_today_records'],
              enabled: true,
              createdAt: '2026-12-13T00:00:00Z',
              updatedAt: '2026-12-13T00:00:00Z',
            ),
          ],
        );
      final repo = LucentSkillsRepository(dataSource: remote);
      final items = await expectTaskRight(repo.listInstalled());
      expect(items.single.slug, 'summarize');
      expect(items.single.enabled, isTrue);
      expect(items.single.allowedTools, ['get_today_records']);
    });

    test('install forwards draft', () async {
      final remote = _FakeSkillsRemote();
      final repo = LucentSkillsRepository(dataSource: remote);
      final created = await expectTaskRight(
        repo.install(
          const SkillDraft(
            slug: 'draft',
            name: 'Draft',
            description: 'Draft replies',
            body: 'Write drafts.',
          ),
        ),
      );
      expect(created.slug, 'draft');
      expect(remote.lastCreate?.name, 'Draft');
    });

    test('update and uninstall', () async {
      final remote = _FakeSkillsRemote();
      final repo = LucentSkillsRepository(dataSource: remote);
      await expectTaskRight(repo.update(id: 's1', enabled: false));
      expect(remote.lastUpdate?.enabled, isFalse);
      await expectTaskRight(repo.uninstall('s1'));
      expect(remote.lastDeletedId, 's1');
    });
  });
}
