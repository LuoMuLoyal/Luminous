import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/features/settings/domain/entities/skill.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'list.g.dart';

@riverpod
Future<List<SkillSummary>> skillsList(Ref ref) {
  return unwrapFailure(
    ref.watch(skillsRepositoryProvider).listInstalled().run(),
  );
}
