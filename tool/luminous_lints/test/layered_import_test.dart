import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:luminous_lints/luminous_lints.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(LayeredImportRuleTest);
  });
}

@reflectiveTest
class LayeredImportRuleTest extends AnalysisRuleTest {
  @override
  void setUp() {
    // Stub `package:luminous` so that `package:luminous/...` imports resolve
    // inside the test workspace.
    newPackage('luminous')
      ..addFile(
        'lib/features/settings/data/repositories/lucent.dart',
        'class LucentSettingsRepository {}',
      )
      ..addFile(
        'lib/features/settings/domain/repositories/user_settings.dart',
        'class UserSettingsRepository {}',
      )
      ..addFile(
        'lib/features/settings/presentation/widgets/banner.dart',
        'class SettingsBanner {}',
      )
      ..addFile(
        'lib/features/settings/presentation/providers/user_settings.dart',
        'final userSettingsControllerProvider = 0;',
      )
      ..addFile(
        'lib/features/shell/presentation/deferred_content.dart',
        'class ShellDeferredContent {}',
      )
      ..addFile(
        'lib/features/health_context/data/providers/health_context.dart',
        'final healthContextSnapshotProvider = 0;',
      )
      ..addFile(
        'lib/app/composition/health_context/health_context.dart',
        'class HealthContext {}',
      )
      ..addFile(
        'lib/app/composition/snapshot/health_context.dart',
        'final healthContextSnapshotProvider = 0;',
      )
      ..addFile(
        'lib/features/record/domain/repositories/daily.dart',
        'class DailyRecord {}',
      )
      ..addFile(
        'lib/features/record/domain/entities/daily.dart',
        'class DailyRecord {}',
      );
    rule = LayeredImportRule();
    super.setUp();
  }

  Future<void> test_crossFeaturePresentationImport_isReported() async {
    final path = convertPath(
      '/home/test/lib/features/record/presentation/page.dart',
    );
    newFile(path, r'''
import 'package:luminous/features/settings/presentation/widgets/banner.dart';

final usesStub = SettingsBanner();
''');
    await assertDiagnosticsInFile(path, [lint(7, 69)]);
  }

  Future<void> test_crossFeatureDataImport_isReported() async {
    final path = convertPath(
      '/home/test/lib/features/record/data/providers/water.dart',
    );
    newFile(path, r'''
import 'package:luminous/features/settings/data/repositories/lucent.dart';

final usesStub = LucentSettingsRepository();
''');
    await assertDiagnosticsInFile(path, [lint(7, 66)]);
  }

  Future<void> test_coreImportingFeature_isReported() async {
    // `lib/app/` is the composition root and may see features; `lib/core/` may
    // not, so a feature import from any core path is a violation.
    final path = convertPath('/home/test/lib/core/utils/date.dart');
    newFile(path, r'''
import 'package:luminous/features/record/domain/repositories/daily.dart';

final usesStub = DailyRecord;
''');
    await assertDiagnosticsInFile(path, [lint(7, 65)]);
  }

  Future<void> test_relativeCrossFeatureImport_isReported() async {
    final path = convertPath(
      '/home/test/lib/features/record/presentation/page.dart',
    );
    newFile(
      '/home/test/lib/features/settings/presentation/widgets/banner.dart',
      'class SettingsBanner {}',
    );
    newFile(path, r'''
import '../../settings/presentation/widgets/banner.dart';

final usesStub = SettingsBanner();
''');
    await assertDiagnosticsInFile(path, [lint(7, 49)]);
  }

  Future<void> test_sameFeatureImport_isNotReported() async {
    final path = convertPath(
      '/home/test/lib/features/record/presentation/page.dart',
    );
    newFile(path, r'''
import 'package:luminous/features/record/domain/repositories/daily.dart';

final usesTarget = DailyRecord();
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void> test_dataLayerReadingOtherFeatureDomain_isNotReported() async {
    // Sanctioned by AGENTS.md rule 1: cross-feature reads go through the
    // owning feature's domain interfaces.
    final path = convertPath(
      '/home/test/lib/features/record/data/providers/water.dart',
    );
    newFile(path, r'''
import 'package:luminous/features/settings/domain/repositories/user_settings.dart';

final usesTarget = UserSettingsRepository();
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void>
  test_presentationReadingOtherFeatureDataProvider_isNotReported() async {
    // Sanctioned by AGENTS.md rule 2: the shared snapshot hub
    // (healthContextSnapshotProvider) is the documented cross-feature seam.
    final path = convertPath(
      '/home/test/lib/features/record/presentation/page.dart',
    );
    newFile(path, r'''
import 'package:luminous/app/composition/health_context/health_context.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';

final usesTarget = healthContextSnapshotProvider;
final usesContext = HealthContext();
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void> test_applicationReadingOtherFeatureDomain_isNotReported() async {
    // Sanctioned by AGENTS.md rule 3: application may import other features'
    // domain layer for cross-feature orchestration.
    final path = convertPath(
      '/home/test/lib/features/record/application/sync.dart',
    );
    newFile(path, r'''
import 'package:luminous/features/settings/domain/repositories/user_settings.dart';

final usesTarget = UserSettingsRepository();
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void> test_nonFeatureFileImportingFeature_isNotReported() async {
    final path = convertPath('/home/test/lib/l10n/bridge.dart');
    newFile(path, r'''
import 'package:luminous/features/record/domain/repositories/daily.dart';

final usesTarget = DailyRecord();
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void>
  test_presentationImportingOtherFeaturePresentationProvider_isNotReported() async {
    // Sanctioned by AGENTS.md: a feature's presentation layer may consume
    // another feature's provider seam.
    final path = convertPath(
      '/home/test/lib/features/record/presentation/page.dart',
    );
    newFile(path, r'''
import 'package:luminous/features/settings/presentation/providers/user_settings.dart';

final usesTarget = userSettingsControllerProvider;
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void> test_presentationImportingShellWidget_isNotReported() async {
    // Shell holds the shared tab chrome every tab root composes, so its
    // widgets are cross-cutting infrastructure rather than one feature's
    // presentation internals.
    final path = convertPath(
      '/home/test/lib/features/record/presentation/page.dart',
    );
    newFile(path, r'''
import 'package:luminous/features/shell/presentation/deferred_content.dart';

final usesTarget = ShellDeferredContent;
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void>
  test_coreImportingFeaturePresentationProvider_isReported() async {
    // The provider carve-out applies to sub-rule 2 only, and the app-level
    // integration seams are scoped to core/auth and core/push: any other core
    // file must stay feature-free.
    final path = convertPath('/home/test/lib/core/utils/date.dart');
    newFile(path, r'''
import 'package:luminous/features/settings/presentation/providers/user_settings.dart';

final usesTarget = userSettingsControllerProvider;
''');
    await assertDiagnosticsInFile(path, [lint(7, 78)]);
  }

  Future<void> test_coreAuthImportingFeature_isNotReported() async {
    // core/auth is the app-level session seam: it must observe the auth
    // feature's providers/entities to drive the whole app's login state.
    final path = convertPath('/home/test/lib/core/auth/session_provider.dart');
    newFile(path, r'''
import 'package:luminous/features/record/domain/repositories/daily.dart';

final usesTarget = DailyRecord;
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void> test_corePushImportingFeature_isNotReported() async {
    // core/push is the app-level push seam: it must react to other features'
    // state to route an incoming notification.
    final path = convertPath('/home/test/lib/core/push/message_handler.dart');
    newFile(path, r'''
import 'package:luminous/features/record/domain/repositories/daily.dart';

final usesTarget = DailyRecord;
''');
    await assertNoDiagnosticsInFile(path);
  }

  Future<void> test_coreDatabaseImportingFeature_isReported() async {
    // A core path that is neither seam still reports, so the exemption cannot
    // creep to new core directories.
    final path = convertPath('/home/test/lib/core/database/cleanup.dart');
    newFile(path, r'''
import 'package:luminous/features/record/domain/repositories/daily.dart';

final usesTarget = DailyRecord;
''');
    await assertDiagnosticsInFile(path, [lint(7, 65)]);
  }
}
