import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/skills/data/datasources/skills_remote.dart';
import 'package:luminous/features/skills/domain/entities/skill.dart';
import 'package:luminous/features/skills/domain/repositories/skills.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'skills.g.dart';

SkillsRepository createHostSkillsRepository(Ref ref, {bool watch = true}) {
  final client = watch
      ? ref.watch(lucentClientProvider)
      : ref.read(lucentClientProvider);
  return LucentSkillsRepository(
    dataSource: SkillsRemoteDataSource(api: client.skills),
  );
}

@riverpod
SkillsRepository skillsRepository(Ref ref) => createHostSkillsRepository(ref);

/// Lucent-backed [SkillsRepository].
class LucentSkillsRepository implements SkillsRepository {
  LucentSkillsRepository({required this.dataSource});

  final SkillsRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, List<SkillSummary>> listInstalled() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listInstalled();
      return dto.items.map(_mapItem).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, SkillSummary> install(SkillDraft draft) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.create(
        request: lucent.CreateSkillRequest(
          slug: draft.slug.trim(),
          name: draft.name.trim(),
          description: draft.description.trim(),
          body: draft.body,
          allowedTools: draft.allowedTools.isEmpty ? null : draft.allowedTools,
        ),
      );
      return _mapResponse(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, SkillSummary> update({
    required String id,
    String? name,
    String? description,
    String? body,
    List<String>? allowedTools,
    bool? enabled,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.update(
        id: id,
        request: lucent.UpdateSkillRequest(
          name: name,
          description: description,
          body: body,
          allowedTools: allowedTools,
          enabled: enabled,
        ),
      );
      return _mapResponse(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> uninstall(String id) {
    return TaskEither.tryCatch(() async {
      await dataSource.delete(id);
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  SkillSummary _mapItem(lucent.SkillListResponseItems dto) {
    return SkillSummary(
      id: dto.id,
      slug: dto.slug,
      name: dto.name,
      description: dto.description,
      body: dto.body,
      allowedTools: List<String>.unmodifiable(dto.allowedTools ?? const []),
      enabled: dto.enabled,
    );
  }

  SkillSummary _mapResponse(lucent.SkillResponse dto) {
    return SkillSummary(
      id: dto.id,
      slug: dto.slug,
      name: dto.name,
      description: dto.description,
      body: dto.body,
      allowedTools: List<String>.unmodifiable(dto.allowedTools ?? const []),
      enabled: dto.enabled,
    );
  }
}
