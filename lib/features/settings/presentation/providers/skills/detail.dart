import 'package:luminous/features/settings/domain/entities/skill.dart';
import 'package:luminous/features/settings/presentation/providers/skills/list.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'detail.g.dart';

@riverpod
Future<SkillSummary?> skillById(Ref ref, String id) async {
  final list = await ref.watch(skillsListProvider.future);
  for (final item in list) {
    if (item.id == id) return item;
  }
  return null;
}
