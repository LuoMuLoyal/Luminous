import 'package:luminous/features/skills/domain/entities/skill.dart';
import 'package:luminous/features/skills/presentation/providers/list.dart';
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
