import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/settings/domain/entities/skill.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Assistant skills against Lucent `SkillsApi`.
abstract class SkillsRepository {
  TaskEither<LucentFailure, List<SkillSummary>> listInstalled();

  TaskEither<LucentFailure, SkillSummary> install(SkillDraft draft);

  TaskEither<LucentFailure, SkillSummary> update({
    required String id,
    String? name,
    String? description,
    String? body,
    List<String>? allowedTools,
    bool? enabled,
  });

  TaskEither<LucentFailure, Unit> uninstall(String id);
}
