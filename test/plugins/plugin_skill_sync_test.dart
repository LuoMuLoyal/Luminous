import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_local_catalog.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/utils/plugin_skill_sync.dart';
import 'package:luminous/features/skills/domain/entities/skill.dart';
import 'package:luminous/features/skills/domain/repositories/skills.dart';
import 'package:luminous/shared/domain/failure.dart';

class _FakeSkillsRepository implements SkillsRepository {
  final List<SkillSummary> installed = [];
  final List<SkillDraft> created = [];
  final List<(String id, bool? enabled)> updates = [];

  @override
  TaskEither<LucentFailure, List<SkillSummary>> listInstalled() {
    return TaskEither.right(List.unmodifiable(installed));
  }

  @override
  TaskEither<LucentFailure, SkillSummary> install(SkillDraft draft) {
    created.add(draft);
    final skill = SkillSummary(
      id: 'skill-${draft.slug}',
      slug: draft.slug,
      name: draft.name,
      description: draft.description,
      body: draft.body,
      allowedTools: draft.allowedTools,
      enabled: true,
    );
    installed.add(skill);
    return TaskEither.right(skill);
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
    updates.add((id, enabled));
    final index = installed.indexWhere((skill) => skill.id == id);
    final current = installed[index];
    final next = SkillSummary(
      id: current.id,
      slug: current.slug,
      name: name ?? current.name,
      description: description ?? current.description,
      body: body ?? current.body,
      allowedTools: allowedTools ?? current.allowedTools,
      enabled: enabled ?? current.enabled,
    );
    installed[index] = next;
    return TaskEither.right(next);
  }

  @override
  TaskEither<LucentFailure, Unit> uninstall(String id) {
    installed.removeWhere((skill) => skill.id == id);
    return TaskEither.right(unit);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<PluginDirectoryItem> plugin(String id) async {
    final items = await PluginsLocalCatalog().loadCompatible(
      appVersion: '0.1.0',
    );
    return items.firstWhere((item) => item.id == id);
  }

  test('loadPluginSkillContributions parses SKILL.md from assets', () async {
    final contributions = await loadPluginSkillContributions(
      directory: await plugin(OfficialPluginIds.medicationSkill),
    );
    expect(contributions, hasLength(1));
    expect(contributions.single.draft.slug, 'medication-safety-coach');
    expect(
      contributions.single.draft.body,
      contains('Medication safety coach'),
    );
  });

  test('loadPluginSkillContributions loads both dose care skills', () async {
    final contributions = await loadPluginSkillContributions(
      directory: await plugin(OfficialPluginIds.doseSkills),
    );
    expect(contributions.map((item) => item.draft.slug).toList(), <String>[
      'refill-coach',
      'adherence-coach',
    ]);
    expect(contributions.first.draft.body, contains('Refill coach'));
    expect(contributions.last.draft.body, contains('Adherence coach'));
  });

  test('loadPluginSkillContributions loads food-drug care skill', () async {
    final contributions = await loadPluginSkillContributions(
      directory: await plugin(OfficialPluginIds.foodDrugCare),
    );
    expect(contributions, hasLength(1));
    expect(contributions.single.draft.slug, 'food-drug-coach');
    expect(contributions.single.draft.body, contains('Food–drug coach'));
  });

  test('dose care skills install together and disable together', () async {
    final doseDirectory = await plugin(OfficialPluginIds.doseSkills);
    final skills = _FakeSkillsRepository();

    await syncPluginSkillContributions(
      directory: doseDirectory,
      enabled: true,
      skills: skills,
    );
    expect(skills.created, hasLength(2));
    expect(skills.installed.map((skill) => skill.slug).toList(), <String>[
      'refill-coach',
      'adherence-coach',
    ]);
    expect(skills.installed.every((skill) => skill.enabled), isTrue);

    await syncPluginSkillContributions(
      directory: doseDirectory,
      enabled: false,
      skills: skills,
    );
    expect(skills.installed.every((skill) => !skill.enabled), isTrue);
    expect(skills.updates, hasLength(2));
  });

  test(
    'syncPluginSkillContributions installs on enable and disables on off',
    () async {
      final skills = _FakeSkillsRepository();
      final directory = await plugin(OfficialPluginIds.medicationSkill);

      await syncPluginSkillContributions(
        directory: directory,
        enabled: true,
        skills: skills,
      );
      expect(skills.created, hasLength(1));
      expect(skills.installed.single.enabled, isTrue);

      await syncPluginSkillContributions(
        directory: directory,
        enabled: false,
        skills: skills,
      );
      expect(skills.updates, [(skills.installed.single.id, false)]);
      expect(skills.installed.single.enabled, isFalse);

      await syncPluginSkillContributions(
        directory: directory,
        enabled: true,
        skills: skills,
      );
      expect(skills.created, hasLength(1)); // no second create
      expect(skills.installed.single.enabled, isTrue);
    },
  );
}
