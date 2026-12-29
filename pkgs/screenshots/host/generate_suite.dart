// Page-catalog screenshot generator (host-side, no device).
//
// Produces the full prefilled page-catalog PNG set by rendering the real app
// under a self-authored simulated dataset inside a plain `flutter test` run:
// no emulator, no Gradle build, no adb pull, no teardown-uninstall deleting the
// output, and no 45s hold window.
//
// Run (PowerShell, from `Luminous/`):
//
//     flutter test pkgs/screenshots/tool/generate.dart --update-goldens
//   (cwd = Luminous/) or from pkgs/screenshots/:
//     flutter test tool/generate.dart --update-goldens
//
// Narrow to one page while iterating:
//
//     flutter test pkgs/screenshots/tool/generate.dart --update-goldens
//   (cwd = Luminous/) or from pkgs/screenshots/:
//     flutter test tool/generate.dart --update-goldens `
//       --plain-name "generate shell/today"
//
// Output: `pkgs/screenshots/output/png/<module>/<platform>/…` at 1344x2992
// (Pixel 8 Pro frame: 448x997.33 logical @ dpr 3), plus `MANIFEST.md`.
// `outputs/` is gitignored, so generated images never enter the repo.
//
// Why this file is not under `test/`: a bare `flutter test` scans `test/` only,
// so the generator never runs in CI (the repo deliberately removed golden
// baselines after CI pixel drift). It is a generator, not a regression
// baseline.
//
// Why `matchesGoldenFile` and not manual `RepaintBoundary.toImage`: manual
// raster capture deadlocks in this binding when a pump follows the encode
// (flutter/flutter#49317). `matchesGoldenFile` uses the supported raster path.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/bootstrap.dart';
import 'package:luminous/app/composition/components/registry.dart'
    show compositionProviderOverrides;
import 'package:luminous/app/composition/customizer/layout_repository.dart'
    show layoutRepositoryProvider;
import 'package:luminous/app/composition/health_context/health_context.dart';
import 'package:luminous/app/composition/health_event/health_event.dart'
    show healthEventRepositoryProvider;
import 'package:luminous/app/composition/health_sync/health_sync.dart'
    show healthSyncRepositoryProvider;
import 'package:luminous/app/composition/medicine/workspace.dart'
    show medicineWorkspaceRepositoryProvider, reminderRepositoryProvider;
import 'package:luminous/app/composition/mine/mine.dart'
    show mineRepositoryProvider;
import 'package:luminous/app/composition/notification/unread_count.dart'
    show notificationUnreadCountProvider;
import 'package:luminous/app/composition/record/health_cycle.dart'
    show cycleRepositoryProvider;
import 'package:luminous/app/composition/record/health_labs.dart'
    show labsRepositoryProvider;
import 'package:luminous/app/composition/record/health_meds.dart'
    show medsRepositoryProvider;
import 'package:luminous/app/composition/record/health_plan.dart'
    show planRepositoryProvider;
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/app/composition/review/review.dart'
    show reviewDashboardRepositoryProvider;
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/app/composition/snapshot/legal.dart';
import 'package:luminous/app/composition/snapshot/record.dart';
import 'package:luminous/app/composition/today/today_suggestion.dart'
    show todayRepositoryProvider;
import 'package:luminous/app/router.dart';
import 'package:luminous/core/config/feature_flags.dart'
    show genUiEnabledProvider;
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/widgets/common/control/brand_icon.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/exportable.dart'
    show ComponentCapture;
import 'package:luminous/features/assistant/data/repositories/lucent.dart'
    show assistantAttachmentsRepositoryProvider, assistantRepositoryProvider;
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart'
    show assistantControllerProvider;
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/presentation/providers/oauth/oauth_login.dart';
import 'package:luminous/features/connectors/data/repositories/connectors.dart'
    show connectorsRepositoryProvider;
import 'package:luminous/features/customizer/domain/repositories/layout.dart';
import 'package:luminous/features/generative/presentation/widgets/slot_preview.dart';
import 'package:luminous/features/medicine/presentation/providers/adverse_reaction.dart'
    show drugAdverseReactionsProvider;
import 'package:luminous/features/medicine/presentation/providers/medicine_detail.dart'
    show medicineDetailProvider;
import 'package:luminous/features/mine/presentation/providers/sync_failures.dart'
    show mineSyncFailedEntriesProvider;
import 'package:luminous/features/models/data/repositories/lucent.dart'
    show assistantModelsRepositoryProvider;
import 'package:luminous/features/notification/data/repositories/lucent.dart'
    show notificationRepositoryProvider;
import 'package:luminous/features/plugins/data/repositories/plugins.dart'
    show pluginsRepositoryProvider;
import 'package:luminous/features/record/presentation/providers/dashboard.dart'
    show selectedRecordDateProvider;
import 'package:luminous/features/record/presentation/providers/imported/data.dart'
    show importedRecentRecordsProvider, importedTrailProvider;
import 'package:luminous/features/reminder/presentation/providers/reminders.dart'
    show
        medicineReminderDeliveryLogProvider,
        medicineReminderListProvider,
        medicineTodayDoseLogsProvider;
import 'package:luminous/features/review/domain/entities/dashboard.dart'
    show ReviewDataKind;
import 'package:luminous/features/review/presentation/providers/dashboard.dart'
    show reviewDashboardProvider;
import 'package:luminous/features/review/presentation/providers/review.dart'
    show reviewCurrentProvider, reviewHistoryProvider;
import 'package:luminous/features/review/presentation/providers/trend.dart'
    show reviewTrendDimensionProvider;
import 'package:luminous/features/safety/data/repositories/check.dart'
    show medicineRiskCheckRepositoryProvider;
import 'package:luminous/features/safety/data/repositories/relations.dart'
    show medicineRelationsRepositoryProvider;
import 'package:luminous/features/scan/domain/entities/scan_result.dart';
import 'package:luminous/features/scan/presentation/providers/data_access.dart'
    show scanRepositoryProvider;
import 'package:luminous/features/scan/presentation/providers/entry.dart'
    show showMedicineBoxScanSheet;
import 'package:luminous/features/scan/presentation/widgets/dialogs/recognize_dialog.dart'
    show MedicineRecognizeDialog;
import 'package:luminous/features/search/presentation/providers/data_access.dart'
    show medicineSearchRepositoryProvider;
import 'package:luminous/features/search/presentation/providers/medicine_search.dart'
    show medicineSearchNotifierProvider;
import 'package:luminous/features/settings/data/repositories/lucent.dart'
    show userSettingsRepositoryProvider;
import 'package:luminous/features/settings/presentation/providers/package_info.dart'
    show packageInfoProvider;
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/presentation/providers/nav_draft.dart';
import 'package:luminous/features/skills/data/repositories/skills.dart'
    show skillsRepositoryProvider;
import 'package:luminous/features/support/data/repositories/lucent.dart'
    show supportRepositoryProvider;
import 'package:luminous/features/today/presentation/providers/suggestion.dart';
import 'package:luminous/shared/domain/composition/id.dart';
import 'package:luminous/shared/domain/composition/layout.dart';
import 'package:luminous/shared/domain/composition/surface.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:luminous_screenshots/luminous_screenshots.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../test/helpers/kv_test_store.dart';
import 'fixtures/simulated_fakes_adverse_reaction.dart';
import 'fixtures/simulated_fakes_assistant.dart';
import 'fixtures/simulated_fakes_extensions.dart';
import 'fixtures/simulated_fakes_graph.dart';
import 'fixtures/simulated_fakes_health_event.dart';
import 'fixtures/simulated_fakes_models.dart';
import 'fixtures/simulated_fakes_misc.dart';
import 'fixtures/simulated_fakes_review.dart';
import 'fixtures/simulated_fakes_shell_a.dart';
import 'fixtures/simulated_fakes_shell_b.dart';

// ── Frame ───────────────────────────────────────────────────────────────────

/// A capture frame: logical size + pixel density.
typedef _Frame = ({double width, double height, double dpr});

/// Pixel 8 Pro: 1344x2992 physical at density 480 (dpr 3).
const _Frame _phoneFrame = (width: 448, height: 2992 / 3, dpr: 3);

/// Desktop window: 1280x800 logical at dpr 2 (2560x1600 physical).
///
/// 1280 落在 M3 `large` 档（≥1200），桌面布局的侧边栏、双栏、右侧面板都会出现。
/// dpr 2 而不是 3：桌面屏幕的物理密度本来就低，dpr 3 只会得到一张
/// 3840x2400 的巨型 PNG，评审时缩放看反而更糊。
const _Frame _desktopFrame = (width: 1280, height: 800, dpr: 2);

/// 当前用例使用的帧。由各 testWidgets 在开跑前设置。
_Frame _frame = _phoneFrame;

double get _frameWidth => _frame.width;
double get _frameHeight => _frame.height;
double get _frameDpr => _frame.dpr;

/// Same as [_outputRootRelative]; kept name for call sites.
String get _outputDirRelative => _outputRootRelative;

/// 长截图的像素密度。
///
/// 常规帧是 dpr 3；整页截图动辄 4000+ 逻辑像素，按 dpr 3 会得到一万多像素
/// 高、单张几 MB 的图。降到 2 后文字仍然清晰，体积减半以上。
const double _longDpr = 2;

/// 长截图的最大逻辑高度，超出则截断。
///
/// 这是防呆上限，不是设计目标：真出现这么高的页面说明布局有问题，值得
/// 在评审时看到「被截断」而不是生成一张打不开的图。
const double _longMaxHeight = 8000;

/// 产翻页帧所需的最小溢出量（占一个视口的比例）。
///
/// 首屏以下不足这个比例的页面不产第二帧：几十像素的位移截出来就是首屏的复制，
/// 尾部由长截图覆盖。
const double _minScrollFraction = 0.5;

/// 一级页（五个 tab 根页）所在的分组。
///
/// It is the only group that does not name a module: each member belongs to the
/// tab it opens, which is why [_moduleFor] maps it by id rather than by group.
const String _shellGroup = 'shell';

/// 一条产物在输出目录中的落点。
///
/// The output is addressed along three independent axes rather than by
/// concatenating strings into a filename:
///
/// - [module] — the feature the page belongs to (`medicine`, `settings`, …);
/// - [platform] — the frame size the capture was taken at;
/// - [page] — the page's own name inside that module, plus the frame suffix
///   (`-scrolled` for a page-turn frame).
///
/// The long view gets one more level: `<module>/<platform>/long/<page>.png`,
/// because its frames are an order of magnitude taller than a viewport and
/// would otherwise make browsing a module at one platform impossible.
typedef _Placement = ({String module, _Platform platform, String page});

/// The frame size a capture is taken at. Part of the output path, so phone and
/// desktop captures of the same page never overwrite each other and can be
/// compared side by side.
enum _Platform {
  phone('phone'),
  desktop('desktop');

  const _Platform(this.dir);

  /// Directory name under the module.
  final String dir;
}

/// 长截图子目录名，位于 `<module>/<platform>/` 之下。
const String _longDir = 'long';

/// The module a catalog group publishes under.
///
/// The five tab shells (`shell`) are one catalog group but five different
/// features: each tab root belongs to the module it opens, not to a
/// `shell` bucket of its own. Everything else already names its module.
String _moduleFor(String group, String id) => group == _shellGroup ? id : group;

/// The page name inside its module.
///
/// A module's own root page is `index`, matching how a directory's landing page
/// is named everywhere else in the web. Older names carried a `1_` / `2_`
/// ordering prefix and a repeated module name; neither carried information the
/// path does not already express.
String _pageFor(String group, String id) =>
    group == _shellGroup || group == id ? 'index' : id;

/// 决定一条产物放哪个模块、哪个平台，以及叫什么。
_Placement _placementFor(
  String group,
  String id, {
  _Platform platform = _Platform.phone,
}) => (
  module: _moduleFor(group, id),
  platform: platform,
  page: _pageFor(group, id),
);

/// Package root (`pkgs/screenshots`), resolved once from catalog location.
final Directory _packageRoot = CatalogLoader.packageRootFor(
  CatalogLoader.defaultCatalogDir(),
);

/// File I/O root (cwd-relative or absolute via [_packageRoot]).
String get _outputRootRelative => '${_packageRoot.path}/output';

/// Golden comparator paths are relative to this library file
/// (`lib/src/application/` → package `output/`).
const String _goldenOutputRoot = '../output';

/// PNG tree under output (webp removed — generator writes PNG only).
const String _renditionPng = 'png';

String _dirFor(_Placement placement) =>
    '$_renditionPng/${placement.module}/${placement.platform.dir}';

String _goldenPath(String dir, String name) => '$_goldenOutputRoot/$dir/$name';

String _outputPath(String dir, String name) =>
    '$_outputRootRelative/$dir/$name';

void _ensureOutputDir(String dir) {
  Directory('$_outputRootRelative/$dir').createSync(recursive: true);
}

// ── Platform channel stubs ──────────────────────────────────────────────────
//
// On the host `Platform.isWindows` is true under `flutter_tester`, so the app
// takes its desktop-window branch and the bootstrap touches a few plugins.
// Without an implementation those calls throw MissingPluginException, which
// fails every capture and can hang the run. Stub exactly the channels reached.
void _installPlatformStubs() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  messenger.setMockMethodCallHandler(
    const MethodChannel('window_manager'),
    (call) async => switch (call.method) {
      'isMaximized' || 'isFullScreen' || 'isPreventClose' => false,
      'isFocused' => true,
      'getPosition' => const <double>[0, 0],
      'getSize' => <double>[_frameWidth, _frameHeight],
      _ => null,
    },
  );

  final cacheDir = Directory.systemTemp.path;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => switch (call.method) {
      'getApplicationDocumentsDirectory' ||
      'getTemporaryDirectory' ||
      'getApplicationSupportDirectory' ||
      'getLibraryDirectory' => cacheDir,
      _ => null,
    },
  );

  // 本地库（drift + SQLCipher）的密钥来自安全存储。没有这个桩时
  // `DatabaseKeyProvider` 抛 `MissingPluginException`，drift 打开失败，
  // bootstrap 里的缓存清理把这个失败作为**未捕获异常**抛进测试，
  // 整页截图虽然已经写出，用例仍然判失败。
  //
  // 这里给一个固定的密钥：截图不需要真实加密强度，只需要可重复、能开库。
  //
  // **必须按 key 名精确返回**：同一个通道也被会话存储用来读 token payload，
  // 对所有 key 都返回数据库密钥会让会话反序列化报 FormatException 并把登录态
  // 打回未登录——那样截出来的是登录页。
  const dbKey = 'c2NyZWVuc2hvdC1nZW5lcmF0b3ItZGIta2V5LTMyYnl0ZXM=';
  const dbKeyName = 'luminous.db.key';
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async {
      final args = call.arguments;
      final key = args is Map ? args['key'] : null;
      return switch (call.method) {
        'read' => key == dbKeyName ? dbKey : null,
        'readAll' => <String, String>{dbKeyName: dbKey},
        'containsKey' => key == dbKeyName,
        'write' || 'delete' || 'deleteAll' => null,
        _ => null,
      };
    },
  );

  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/package_info'),
    (call) async => call.method == 'getAll'
        ? <String, Object?>{
            'appName': 'Luminous',
            'packageName': 'com.devluo.luminous',
            'version': '0.0.0',
            'buildNumber': '0',
            'buildSignature': '',
          }
        : null,
  );

  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity'),
    (call) async => call.method == 'check' ? <String>['wifi'] : null,
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
    (call) async => null,
  );

  // Camera permission gate reached by the scan page. PermissionStatus codes
  // are positional in permission_handler_platform_interface: 0 = denied,
  // 1 = granted. Anything but granted renders the "camera permission denied"
  // card instead of the scanner.
  messenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (call) async => switch (call.method) {
      'checkPermissionStatus' => 1,
      'requestPermissions' || 'requestSinglePermission' => <int, int>{0: 1},
      'shouldShowRequestPermissionRationale' => false,
      'openAppSettings' => true,
      _ => null,
    },
  );

  // `mobile_scanner` is not faked here (its platform interface lives in the
  // test helpers, which this tool does not import); the controller only needs
  // the native lifecycle calls to resolve instead of throwing
  // MissingPluginException mid-capture. `state` is the *authorization* state
  // (1 = authorized), while `start` returns the view configuration.
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.steenbakker.mobile_scanner/scanner/method'),
    (call) async => switch (call.method) {
      'state' => 1,
      'request' => true,
      'getSupportedLenses' => <String>['any'],
      'start' => <String, Object?>{
        'textureId': 1,
        'cameraDirection': 0,
        'numberOfCameras': 1,
        'currentTorchState': 0,
        'size': <String, Object?>{'width': 640.0, 'height': 480.0},
        'handlesCropAndRotation': true,
        'naturalDeviceOrientation': 'PORTRAIT_UP',
        'sensorOrientation': 90,
      },
      'stop' ||
      'dispose' ||
      'toggleTorch' ||
      'setScale' ||
      'pause' ||
      'updateScanWindow' => null,
      _ => null,
    },
  );
  for (final channel in const [
    'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
    'dev.steenbakker.mobile_scanner/scanner/event',
  ]) {
    messenger.setMockStreamHandler(
      EventChannel(channel),
      _EmptyStreamHandler(),
    );
  }
}

/// Emits a single "never" event so `EventChannel.receiveBroadcastStream()`
/// completes its handshake without a live platform implementation.
class _EmptyStreamHandler extends MockStreamHandler {
  @override
  void onListen(Object? arguments, MockStreamHandlerEventSink events) {
    // Intentionally silent: the scan page renders its idle frame either way.
  }

  @override
  void onCancel(Object? arguments) {}
}

// ── Fonts ───────────────────────────────────────────────────────────────────
//
// `flutter test` rasterizes with the built-in "FlutterTest" font, which draws
// every glyph as an empty box. Three families must be registered for the
// captures to be readable:
//
//  * `packages/forui/Inter` — the family Forui's typography actually asks for.
//    Registering a CJK face here is what covers Chinese; registering it under a
//    made-up name (e.g. 'Microsoft YaHei') silently does nothing.
//  * the icon families (`MaterialIcons`, Forui lucide/phosphor).
//  * `monospace` — markdown/legal bodies.
//
// Package fonts are already in the test asset bundle, so `rootBundle.load`
// reaches them; only the CJK face comes from the host.

const List<String> _cjkFontCandidates = <String>[
  r'C:\Windows\Fonts\Noto Sans SC (TrueType).otf',
  r'C:\Windows\Fonts\NotoSansSC-VF.ttf',
  r'C:\Windows\Fonts\Deng.ttf',
  r'C:\Windows\Fonts\simhei.ttf',
  '/System/Library/Fonts/PingFang.ttc',
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
];

const List<String> _monoFontCandidates = <String>[
  r'C:\Windows\Fonts\consola.ttf',
  '/System/Library/Fonts/Menlo.ttc',
  '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',
];

Future<ByteData?> _hostFont(List<String> candidates) async {
  for (final path in candidates) {
    final file = File(path);
    if (file.existsSync()) {
      return ByteData.sublistView(Uint8List.fromList(file.readAsBytesSync()));
    }
  }
  return null;
}

Future<void> _loadFont(String family, ByteData bytes) async {
  await (FontLoader(family)..addFont(Future<ByteData>.value(bytes))).load();
}

Future<void> _loadFonts() async {
  final cjk = await _hostFont(_cjkFontCandidates);
  if (cjk != null) {
    // One face per family: the engine picks the first face, so a second
    // registration under the same family would not add a Latin fallback.
    await _loadFont('packages/forui/Inter', cjk);
    await _loadFont('Roboto', cjk);
  }

  final mono = await _hostFont(_monoFontCandidates);
  if (mono != null) {
    await _loadFont('monospace', mono);
  }

  await _loadFont(
    'MaterialIcons',
    await rootBundle.load('fonts/MaterialIcons-Regular.otf'),
  );
  await _loadFont(
    'packages/forui_lucide/ForuiLucideIcons',
    await rootBundle.load('packages/forui_lucide/assets/lucide.ttf'),
  );
  for (final variant in const <String>[
    'regular',
    'thin',
    'light',
    'bold',
    'fill',
    'duotone',
  ]) {
    final suffix = '${variant[0].toUpperCase()}${variant.substring(1)}';
    await _loadFont(
      'packages/forui_phosphor/ForuiPhosphor${suffix}Icons',
      await rootBundle.load('packages/forui_phosphor/assets/$variant.ttf'),
    );
  }
}

// ── Route resolution ────────────────────────────────────────────────────────

/// Rewrites the catalog's e2e placeholder ids onto the simulated dataset.
///
/// The committed catalog points at fixture ids from the e2e stack
/// (`e2e-allergy-1`, `e2e-medicine-1`, `__mock_cn_ibuprofen__`, …). This
/// generator deliberately runs against its own simulated data, so those ids
/// would resolve to "记录不存在" / "提醒暂时没有加载出来". Mapping them here keeps
/// the committed catalog untouched.
String _resolveRoute(String route) {
  const replacements = <String, String>{
    '/medicine/reminders/e2e-medicine-1/edit':
        '/medicine/reminders/$_simMedicineId0/edit',
    '/medicine/reminders/e2e-medicine-1':
        '/medicine/reminders/$_simMedicineId0',
    '/mine/allergy/e2e-allergy-1/edit': '/mine/allergy/$_simAllergyId/edit',
    '/mine/condition/e2e-condition-1/edit':
        '/mine/condition/$_simConditionId/edit',
    '/mine/medicine/e2e-medicine-1/edit':
        '/mine/medicine/$_simMedicineId0/edit',
    '/medicine/detail/cn/__mock_cn_ibuprofen__':
        '/medicine/detail/cn/$_simMedicineSourceRefId0',
  };
  return replacements[route] ?? route;
}

/// Current-medicine ids in the simulated health-context snapshot
/// (`simulated_fakes_misc.dart`).
const String _simMedicineId0 = 'cm_amlodipine_2026';
const String _simAllergyId = 'alg-penicillin-2026';
const String _simConditionId = 'cnd-hypertension-2026';

/// Source reference id of the first simulated current medicine.
const String _simMedicineSourceRefId0 = 'cn-amlodipine-5mg';

// ── Simulated session ───────────────────────────────────────────────────────

/// The simulated signed-in user every capture renders as.
///
/// Authored for this generator: a plausible mid-use account, not a test
/// placeholder.
const String _simUserId = 'sim-user-chenjing';
const String _simUserEmail = 'chen.jing@example.com';
const String _simUserNickname = '陈静';

/// 外部登录入口夹具：截图里的登录页展示后端会返回的两个 Logto / Pocket ID 入口。
class _SimulatedOAuthLoginController extends OAuthLoginController {
  @override
  OAuthLoginState build() => const OAuthLoginState(
    providers: <AuthProvider>[
      AuthProvider(id: OAuthProviderId.logto, kind: AuthProviderKind.oauth),
      AuthProvider(
        id: OAuthProviderId.pocketId,
        kind: AuthProviderKind.passkey,
      ),
    ],
    providersLoaded: true,
  );
}

class _SimulatedAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => AuthSessionState(
    isAuthenticated: true,
    isLoading: false,
    user: AuthUser(
      id: _simUserId,
      email: _simUserEmail,
      nickname: _simUserNickname,
      avatar: null,
      emailVerifiedAt: DateTime.utc(2026, 3, 4),
      hasPassword: true,
      createdAt: DateTime.utc(2026, 2, 18),
      updatedAt: DateTime.utc(2026, 10, 2),
    ),
  );

  @override
  Future<void> restore() async {}
}

// ── Fixtures ────────────────────────────────────────────────────────────────

/// 演示用的用药页布局：默认四张卡 + **全部十个关系图组件**。
///
/// 十个图组件在生产里默认不挂载（见 `medicine/presentation/components/catalog.dart`
/// 的注释：五个需要入参、且都依赖 health_context 快照）。截图要展示它们，
/// 所以这里给出一份"用户自己编排出来的用药安全工作台"，顺序即阅读顺序：
/// 风险检查 → 组合概览 → 机制/靶点/级联 → 单药类 → 需要入参的那几个。
///
/// 这份布局同时是「组件化编排真实生效」的证据：截出来的页面不是手写页面，
/// 而是 `ComponentHost` 按 `SurfaceLayout` 渲染的结果。
const _medicineWorkbenchLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('drug_box.inventory')),
    ComponentPlacement(id: ComponentId('dose.records')),
    ComponentPlacement(id: ComponentId('dose.safety_engine')),
    ComponentPlacement(id: ComponentId('quick_action.medicine')),
    ComponentPlacement(id: ComponentId('dose.medication_overview')),
    ComponentPlacement(id: ComponentId('dose.mechanism_paths')),
    ComponentPlacement(id: ComponentId('dose.shared_targets')),
    ComponentPlacement(id: ComponentId('dose.cascade_paths')),
    ComponentPlacement(id: ComponentId('dose.enzyme_duels')),
    ComponentPlacement(id: ComponentId('dose.drug_actions')),
    ComponentPlacement(id: ComponentId('dose.transport_routes')),
    ComponentPlacement(id: ComponentId('dose.substitutes')),
    ComponentPlacement(id: ComponentId('dose.shortest_routes')),
    ComponentPlacement(id: ComponentId('dose.target_drugs')),
  ],
);

/// 记录页健康趋势组件展示布局（`luminous.health-kit`）。
const _healthKitRecordLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('calendar.strip')),
    ComponentPlacement(id: ComponentId('calendar.heatmap')),
    ComponentPlacement(id: ComponentId('trend.measurement_progress')),
    ComponentPlacement(id: ComponentId('water.hydration_tile')),
    ComponentPlacement(id: ComponentId('water.drop_gauge')),
    ComponentPlacement(id: ComponentId('habit.progress_ring')),
    ComponentPlacement(id: ComponentId('health.goal_ring')),
    ComponentPlacement(id: ComponentId('vitals.weight_trend')),
    ComponentPlacement(id: ComponentId('sleep.summary_card')),
    ComponentPlacement(id: ComponentId('health.trend_chart')),
    ComponentPlacement(id: ComponentId('water.week_bars')),
    ComponentPlacement(id: ComponentId('health.bar_chart')),
    ComponentPlacement(id: ComponentId('health.sleep_chart')),
  ],
);

/// 记录页饮食营养组件展示布局（`luminous.meal-kit`）。
const _mealKitRecordLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('calendar.strip')),
    ComponentPlacement(id: ComponentId('meal.plan_summary')),
    ComponentPlacement(id: ComponentId('meal.nutrition_card')),
    ComponentPlacement(id: ComponentId('meal.macro_breakdown')),
    ComponentPlacement(id: ComponentId('meal.nutrient_target_bars')),
  ],
);

/// 记录页化验报告组件展示布局（`luminous.labs-kit`）。
const _labsKitRecordLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('calendar.strip')),
    ComponentPlacement(id: ComponentId('lab.trend_band')),
    ComponentPlacement(id: ComponentId('lab.result_rows')),
    ComponentPlacement(id: ComponentId('records.document_row')),
    ComponentPlacement(id: ComponentId('lab.biomarker_card')),
    ComponentPlacement(id: ComponentId('lab.comparison_table')),
    ComponentPlacement(id: ComponentId('vitals.trend_chart')),
    ComponentPlacement(id: ComponentId('timeline.documents')),
  ],
);

/// 记录页用药扩展组件展示布局（`luminous.meds-kit`）。
const _medsKitRecordLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('calendar.strip')),
    ComponentPlacement(id: ComponentId('drug.stock_card')),
    ComponentPlacement(id: ComponentId('drug.blister_strip')),
    ComponentPlacement(id: ComponentId('dose.taper_timeline')),
    ComponentPlacement(id: ComponentId('dose.history_calendar')),
  ],
);

/// 记录页周期组件展示布局（`luminous.cycle-kit`）。
const _cycleKitRecordLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('calendar.strip')),
    ComponentPlacement(id: ComponentId('cycle.phase_cards')),
    ComponentPlacement(id: ComponentId('cycle.calendar')),
    ComponentPlacement(id: ComponentId('cycle.symptom_chips')),
    ComponentPlacement(id: ComponentId('cycle.flow_picker')),
  ],
);

/// 记录页运动组件展示布局（`luminous.workout-kit`）。
const _workoutKitRecordLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('calendar.strip')),
    ComponentPlacement(id: ComponentId('body.anatomy_map')),
    ComponentPlacement(id: ComponentId('workout.exercise_library')),
    ComponentPlacement(id: ComponentId('workout.route_preview')),
  ],
);

/// 今日页 + 已生成的 `generative.today` 组件。
///
/// 复用默认布局的顺序，只在摘要之后插入生成式格子——这正是用户打开实验
/// 开关、点「生成」之后会看到的形态。
const _generativeTodayLayout = SurfaceLayout(
  placements: [
    ComponentPlacement(id: ComponentId('daily.greeting')),
    ComponentPlacement(id: ComponentId('suggestion.primary')),
    ComponentPlacement(id: ComponentId('generative.today')),
    ComponentPlacement(id: ComponentId('summary.metrics')),
    ComponentPlacement(id: ComponentId('observation.metrics')),
    ComponentPlacement(id: ComponentId('quick_action.strip')),
  ],
);

/// 只读布局仓储：把上面那份演示布局交给 app。
///
/// 不读 KV 也不发网络：截图不需要"用户改布局"的能力，只需要一个确定的起点。
class _SimulatedLayoutRepository implements LayoutRepository {
  const _SimulatedLayoutRepository(this.layouts);

  final Map<SurfaceId, SurfaceLayout> layouts;

  @override
  TaskEither<LucentFailure, Map<SurfaceId, SurfaceLayout>> readAll() =>
      TaskEither.right(layouts);

  @override
  TaskEither<LucentFailure, SurfaceLayout> write(
    SurfaceId surface,
    SurfaceLayout layout, {
    int? ifVersion,
  }) => TaskEither.right(layout);
}

/// Boots the real app against the simulated dataset.
///
/// `retry: (_, _) => null` disables Riverpod's automatic retry timer: any
/// simulated provider that surfaces an error would otherwise leave a pending
/// timer, and the test binding fails the case with "A Timer is still pending"
/// after the capture has already been written.
Future<ProviderContainer> _pumpPage(
  WidgetTester tester, {
  AssistantConversation? assistantConversation,
  bool signedIn = true,
  bool desktopChrome = false,
  // 打开实验开关并注入一份已生成的 surface 消息，用于截「生成式 UI」。
  bool generative = false,
  // 插件组件展示：给 record 表面换上一份包含该插件导入组件的布局。
  SurfaceLayout? recordLayout,
}) async {
  // ignore: invalid_use_of_visible_for_testing_member -- this file is a test-run generator.
  KvTestStore.install(seed: const <String, Object>{});
  final prefs = KvStore.instance;
  await prefs.clear();
  await prefs.set('app.locale', 'zh-CN');

  if (generative) {
    // `genui.<surface>.spec`：用户自定义区块的**声明**（标题 + 让 agent
    // 渲染什么）。编排页那一行据此显示用户填的名字，而不是通用的「尚未配置」。
    //
    // **不写生成结果**（`genui.<surface>.surface`）：生成内容的渲染依赖一次
    // 真实异步读取，而 `flutter_test` 的假时钟推不动它（详见
    // `_pumpPage` 里 `generative` 参数的说明），在截图流程里无法稳定复现。
    // 页面截图因此不在本生成器的覆盖范围内——它属于 widget 测试的领域。
    await prefs.set(
      'genui.today.spec',
      jsonEncode({'title': '本周饮水与睡眠', 'prompt': '把本周的饮水量和睡眠时长做成两张并排的小卡'}),
    );
  }

  const healthContext = SimulatedHealthContextRepository();

  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      // ── 组件化装配根 ──────────────────────────────────────────────
      //
      // **没有这一条，所有 tab 页的内容区都是空的。**
      //
      // tab 页的内容不再是手写 Column，而是 `ComponentHost` 按
      // `surfaceLayoutProvider(SurfaceId.x)` 渲染。那个 provider 默认为
      // "空 catalog ⇒ 空布局"，真实定义与注册表由组合根在
      // `compositionProviderOverrides()` 里注入（`main.dart` 通过
      // `buildRootContainer()` 做这件事）。本生成器自建容器，若不同样注入，
      // 每个页面的内容区就渲染 0 个组件——截图看起来像"页面没内容"，
      // 实际是装配缺失。
      ...compositionProviderOverrides(),

      if (signedIn)
        authSessionProvider.overrideWith(_SimulatedAuthSessionNotifier.new),
      oauthLoginProvider.overrideWith(_SimulatedOAuthLoginController.new),

      // Five-tab shell surfaces.
      todayRepositoryProvider.overrideWithValue(
        const SimulatedTodayRepository(),
      ),
      recordRepositoryProvider.overrideWithValue(
        const SimulatedRecordRepository(),
      ),
      dailyRecordRepositoryProvider.overrideWithValue(
        const SimulatedDailyRecordRepository(),
      ),
      dailyRecordTrendRepositoryProvider.overrideWithValue(
        const SimulatedDailyRecordTrendRepository(),
      ),
      mineRepositoryProvider.overrideWithValue(const SimulatedMineRepository()),
      medicineWorkspaceRepositoryProvider.overrideWithValue(
        const SimulatedMedicineWorkspaceRepository(),
      ),
      reviewDashboardRepositoryProvider.overrideWithValue(
        const SimulatedReviewDashboardRepository(),
      ),

      // Secondary surfaces.
      notificationRepositoryProvider.overrideWithValue(
        SimulatedNotificationRepository(),
      ),
      reminderRepositoryProvider.overrideWithValue(
        SimulatedReminderRepository(),
      ),

      // The reminder pages read the remote data source directly rather than the
      // repository, so override the presentation providers too — otherwise they
      // hit the real network and render the "提醒暂时没有加载出来" error card.
      medicineReminderListProvider.overrideWith(
        (ref) async => simulatedReminders(),
      ),
      medicineTodayDoseLogsProvider.overrideWith(
        (ref) async => simulatedTodayDoseLogs(),
      ),
      medicineReminderDeliveryLogProvider.overrideWith(
        (ref) async => simulatedReminderDeliveries(),
      ),
      assistantRepositoryProvider.overrideWithValue(
        SimulatedAssistantRepository(conversation: assistantConversation),
      ),
      assistantAttachmentsRepositoryProvider.overrideWithValue(
        SimulatedAssistantAttachmentsRepository(),
      ),
      assistantModelsRepositoryProvider.overrideWithValue(
        SimulatedModelsRepository(),
      ),
      healthSyncRepositoryProvider.overrideWithValue(
        SimulatedHealthSyncRepository(),
      ),
      medicineSearchRepositoryProvider.overrideWithValue(
        SimulatedMedicineSearchRepository(),
      ),
      medicineRiskCheckRepositoryProvider.overrideWithValue(
        SimulatedRiskCheckRepository(),
      ),

      // 关系图十个端点 + 用药组合概览的模拟实现。
      medicineRelationsRepositoryProvider.overrideWithValue(
        const SimulatedMedicineRelationsRepository(),
      ),

      // 今日页「健康观察」：不接这个仓储时整块渲染成「暂不可用，请重试」。
      healthEventRepositoryProvider.overrideWithValue(
        const SimulatedHealthEventRepository(),
      ),

      // 布局仓储：给用药页一份挂了全部十个图组件的布局，这样截出来的
      // 用药页就是"用户编排出来的安全工作台"，同时证明组件化真的在驱动渲染。
      // 其余 surface 返回空 map ⇒ 走各自的 defaultLayout（与改造前一致）。
      layoutRepositoryProvider.overrideWithValue(
        _SimulatedLayoutRepository({
          SurfaceId.medicine: _medicineWorkbenchLayout,
          if (generative) SurfaceId.today: _generativeTodayLayout,
          if (recordLayout != null) SurfaceId.record: recordLayout,
        }),
      ),
      // 生成式 UI 由实验开关控制（默认 false）。关闭时 `generative.<surface>`
      // 根本不注册，布局里提到它也只是被跳过——所以截图必须先开这个开关。
      genUiEnabledProvider.overrideWith((ref) => generative),
      // 生成结果的真实渲染要经过一次异步 KV 恢复，`flutter_test` 的假时钟
      // 推不动真实 Future（详见 `capture` 里的注释）。截图改用等价的手绘预览：
      // 同样是三张并排小卡，形状与生成结果一致。
      generativeSlotPreviewProvider.overrideWith((ref) => generative),
      legalRepositoryProvider.overrideWithValue(SimulatedLegalRepository()),
      supportRepositoryProvider.overrideWithValue(SimulatedSupportRepository()),
      userSettingsRepositoryProvider.overrideWithValue(
        SimulatedUserSettingsRepository(),
      ),
      connectorsRepositoryProvider.overrideWithValue(
        SimulatedConnectorsRepository(),
      ),
      skillsRepositoryProvider.overrideWithValue(SimulatedSkillsRepository()),
      pluginsRepositoryProvider.overrideWithValue(SimulatedPluginsRepository()),
      importedTrailProvider.overrideWith(
        (ref, recordId) async => simulatedTrailFor(recordId),
      ),
      importedRecentRecordsProvider.overrideWith(
        (ref) async => simulatedImportedRecentRecords(
          ref.watch(selectedRecordDateProvider),
        ),
      ),
      planRepositoryProvider.overrideWithValue(const SimulatedPlanRepository()),
      labsRepositoryProvider.overrideWithValue(const SimulatedLabsRepository()),
      medsRepositoryProvider.overrideWithValue(const SimulatedMedsRepository()),
      cycleRepositoryProvider.overrideWithValue(
        const SimulatedCycleRepository(),
      ),
      packageInfoProvider.overrideWith(
        (ref) async => PackageInfo(
          appName: 'Luminous',
          packageName: 'app.luminous',
          version: '0.1.0',
          buildNumber: '1',
        ),
      ),
      scanRepositoryProvider.overrideWithValue(SimulatedScanRepository()),

      // Health-context snapshot hub, derived from the simulated archive so the
      // Mine / medicine / profile surfaces agree with each other.
      healthContextRepositoryProvider.overrideWithValue(healthContext),
      healthContextSnapshotProvider.overrideWith((ref) async {
        final result = await healthContext.fetchHealthContext().run();
        return result.fold((failure) => throw failure, (snapshot) => snapshot);
      }),

      todaySuggestionProvider.overrideWith(
        SimulatedTodaySuggestionNotifier.new,
      ),
      notificationUnreadCountProvider.overrideWith((ref) => Future.value(3)),

      // Review tab event-review providers. These are backed by the real
      // `ReviewRepository`; leaving them unmounted makes the page perform a
      // real network call whose `.timeout(10s)` leaves a pending timer and
      // fails the capture after the PNG was already written.
      reviewCurrentProvider.overrideWith(
        (ref) async => buildSimulatedEventReview(),
      ),
      reviewHistoryProvider.overrideWith(
        (ref) async => buildSimulatedReviewHistory(),
      ),
      // review 的 dashboard 数据：生成式 UI 的领域 item（`trendChart` /
      // `metricCard` / `finding`）都从 `reviewSurfaceStateProvider` 取真值，
      // 而它最终落到这个 family。不覆盖就走真实网络，`trendChart` 拿不到
      // 数据会**静默返回空**（渲染一截空白，不报错），截图里那块地方看起来
      // 就像什么都没生成。
      reviewDashboardProvider.overrideWith(
        (ref, query) async =>
            (await const SimulatedReviewDashboardRepository()
                    .fetchDashboard(query)
                    .run())
                .fold((failure) => throw failure, (dashboard) => dashboard),
      ),

      // Local-only surfaces that read the drift DAO rather than a repository.
      mineSyncFailedEntriesProvider.overrideWith(
        (ref) => simulatedPendingSyncFailures,
      ),

      // The medicine knowledge detail provider builds its remote data source
      // directly, so override the family itself. A family override receives the
      // whole argument record, not its positional parts.
      medicineDetailProvider.overrideWith(
        (ref, args) => SimulatedMedicineDetailRepository().fetchDetail(
          id: args.$2,
          source: args.$1,
        ),
      ),

      // OnSIDES adverse reactions ride a separate provider (they are their own
      // knowledge source, not a field on the detail payload). Without this
      // override the section would hit the network and render its error state.
      drugAdverseReactionsProvider.overrideWith(
        (ref, drugbankId) async =>
            simulatedAdverseReactionReportsByDrugbankId[drugbankId],
      ),
    ],
  );

  container.read(appRouterProvider).go('/');

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      // 桌面档需要窗口 chrome 一起入镜（标题栏按钮、拖拽区），
      // 手机档不渲染它，否则截图里会混进最小化/最大化/关闭。
      child: LuminousApp(desktopChrome: desktopChrome),
    ),
  );

  await _settle(tester);

  // `BrandIcon` 用 `Image.asset` 异步解码；在 flutter_test 的假时钟区里
  // 解码不会自行完成，登录页等首屏 logo 会截成空白。按当前帧 dpr 预缓存
  // 常见显示尺寸，`Image.asset` 的 ResizeImage 键即可命中缓存。
  final brandContext = tester.element(find.byType(LuminousApp));
  await tester.runAsync(() async {
    for (final size in const <double>[24, 64]) {
      final px = (size * _frameDpr).round();
      await precacheImage(
        ResizeImage.resizeIfNeeded(
          px,
          px,
          const AssetImage(BrandIcon.assetPath),
        ),
        brandContext,
      );
    }
  });
  await tester.pump();

  // Disposal happens in the test body so pending provider timers are drained
  // before the binding's end-of-test invariant check.
  return container;
}

/// Pumps a bounded number of frames until the tree stops scheduling them.
///
/// `pumpAndSettle` hangs on pages with an indefinite animation (shimmer
/// skeleton, spinner), so settle manually with a bound.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
    if (!tester.binding.hasScheduledFrame) {
      await tester.pump(const Duration(milliseconds: 100));
      return;
    }
  }
}

// ── Runner ──────────────────────────────────────────────────────────────────

/// Puts a freshly-navigated page into the state the screenshot should show.
///
/// Some catalog routes land on a blank form (search, reminder-new) because the
/// interesting content only exists after user input. Driving that input through
/// the notifier is far cheaper than synthesising text-field gestures.
Future<void> _primeRoute(
  ProviderContainer container,
  WidgetTester tester,
  String route,
) async {
  switch (route) {
    case '/medicine/search':
      // 搜索是**提交驱动**的：`updateQuery` 只把文本记进 state，不再自动发请求
      // （`hasSubmittedResults` 用它和 `submittedQuery` 比对来决定是否展示结果
      // 面板）。只调 `updateQuery` 会截到「输入框有字、下面一片空白」的图，
      // 所以这里必须补一次 `submitQuery`，与用户点搜索按钮走同一条路径。
      final searchNotifier = container.read(
        medicineSearchNotifierProvider.notifier,
      );
      await searchNotifier.updateQuery('氨氯地平');
      // 不 await：`_doSearch` 末尾会把关键字写进 KV（真实异步 I/O），在假时钟
      // 下推不动。结果 state 在那之前就已提交，推几帧即可。
      unawaited(searchNotifier.submitQuery());
      await tester.pump();
      await _settle(tester);
    case '/medicine/risk-check':
      // Kick the check so the page shows findings instead of an idle prompt.
      await _settle(tester);
  }
}

/// 产物帧的类别标注，写进 manifest。
String _frameKindLabel(String relativePath) {
  if (relativePath.contains('/$_longDir/')) return ' (长截图)';
  if (RegExp(r'-scrolled\d*\.png$').hasMatch(relativePath)) return ' (翻页)';
  return '';
}

/// 把画布还原成当前档位的标准帧。
///
/// 尾帧与长截图都会临时改帧高，改完必须还原，否则同一用例里的后续截图
/// （以及 binding 的收尾断言）会拿到一个被改小的窗口。
Future<void> _restoreFrameSize(WidgetTester tester) async {
  tester.view.physicalSize = Size(
    _frameWidth * _frameDpr,
    _frameHeight * _frameDpr,
  );
  tester.view.devicePixelRatio = _frameDpr;
  await tester.pump();
  await _settle(tester);
}

/// 页面的主滚动视图（`maxScrollExtent` 最大的纵向 `Scrollable`）。
///
/// ## 为什么自己找滚动视图
///
/// 页面形态不一：tab 页是 `CustomScrollView`，表单页是 `ListView`，
/// 弹层里还有各自的 `Scrollable`。`find.byType(Scrollable).first` 经常命中
/// 横向条或嵌套列表。这里取 `maxScrollExtent` 最大的那个——它就是**页面
/// 主滚动方向**，也是「往下翻」这个动作在用户眼里的含义。
///
/// **只认纵向滚动**：记录页顶部的横向日期条也可能有更大的 `maxScrollExtent`，
/// 而「往下翻」对它没有意义；一旦选中它，垂直拖拽会被横向手势识别器抢走并
/// 触发 `DragUpdateDetails` 断言。
ScrollableState? _primaryScrollable(WidgetTester tester) {
  ScrollableState? primary;
  var best = -1.0;
  for (final element in find.byType(Scrollable).evaluate()) {
    if (element is! StatefulElement) continue;
    final state = element.state;
    if (state is! ScrollableState) continue;
    final position = state.position;
    if (!position.hasContentDimensions) continue;
    if (position.axis != Axis.vertical) continue;
    if (position.maxScrollExtent > best) {
      best = position.maxScrollExtent;
      primary = state;
    }
  }
  return primary;
}

/// 主滚动视图的内容总高度（逻辑像素）；无纵向滚动时返回 null。
///
/// `maxScrollExtent + viewportDimension` 就是「整页」的高度：首屏之外那部分
/// 加上已经显示的一屏。
double? _pageContentHeight(WidgetTester tester) {
  final primary = _primaryScrollable(tester);
  if (primary == null) return null;
  final position = primary.position;
  final total = position.maxScrollExtent + position.viewportDimension;
  return total > 0 ? total : null;
}

/// 页面 chrome（滚动视口之外的那部分）的逻辑高度。
///
/// 帧高减去滚动视口高就是底部 tab bar / 安全区等固定骨架的占位：
/// 长截图要把「内容高 + chrome」一起当帧高，否则底部一屏会被骨架吃掉一截。
double _pageChromeHeight(WidgetTester tester) {
  final primary = _primaryScrollable(tester);
  if (primary == null) return 0;
  final chrome = _frameHeight - primary.position.viewportDimension;
  return chrome > 0 ? chrome : 0;
}

/// 把主滚动视图滚到 [offset]，用的是真实手势链路。
///
/// ## 为什么用 drag 而不是 `position.jumpTo`
///
/// `jumpTo` 直接改滚动位置，绕过了手势与滚动物理；在有嵌套 sliver 的页面上
/// 会把已经进入销毁流程的 `RenderViewport` 再拉去 layout，触发
/// 「RenderViewport DISPOSED」断言（记录页就是这么挂的）。`tester.drag` 走的是
/// 真实手势链路，滚动由 `Scrollable` 自己应用，不会和 layout 抢时序。
///
/// 返回滚动后的实际偏移（拿不到位置时返回 null）。手势路径上的失败是
/// **逐页的**，不该让整张截图判失败：这里临时接管 `FlutterError.onError`
/// 收集框架错误，只要发生了一条就返回 null，调用方跳过这一帧。
Future<double?> _scrollPageTo(WidgetTester tester, double offset) async {
  final primary = _primaryScrollable(tester);
  if (primary == null) {
    return null;
  }

  // 一次拖动的位移受「手势起手点到视口边缘」限制，超过一屏就得拆成多次拖动
  // （尾帧把视口压小后尤其明显），否则拖动会被截断在半路。
  //
  // 起手点直接取 `ScrollableState` 自己那个 `RenderBox` 的矩形，而不是
  // `find.byElementPredicate(identical(...))`：改了帧高之后 `Scrollable` 的
  // element 会被重建，靠 element 同一性找定位点在换尺寸之后会落空。
  for (var attempt = 0; attempt < 8; attempt += 1) {
    final distance = offset - primary.position.pixels;
    if (distance.abs() < 1) break;

    // `ScrollableState.context` 是稳定的（就是该 Scrollable 的 element）：
    // 每轮读一次 RenderBox 只是为了拿「这一轮拖动之后」的最新视口矩形，不存在
    // 跨 await 持有过期 BuildContext 的问题。
    // ignore: use_build_context_synchronously
    final box = primary.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      return null;
    }
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final maxDrag = rect.height * 0.55;
    final step = distance.abs() > maxDrag
        ? (distance.isNegative ? -maxDrag : maxDrag)
        : distance;

    // 起手点取滚动区域的中下部，而不是默认的几何中心：记录页顶部有一条横向
    // 日期条，从中心起手仍可能压到它上面，垂直拖拽的指针事件会被
    // `DragUpdateDetails` 的一致性断言拦下（primaryDelta 与 delta 不匹配）。
    // 往页面靠下的位置起手，能稳定落在页面主体的纵向列表上。
    final startPoint = distance.isNegative
        ? Offset(rect.center.dx, rect.top + rect.height * 0.75)
        : Offset(rect.center.dx, rect.top + rect.height * 0.35);

    final scrollErrors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = scrollErrors.add;
    try {
      await tester.dragFrom(startPoint, Offset(0, -step));
      await tester.pump();
      await _settle(tester);
    } catch (e) {
      return null;
    } finally {
      FlutterError.onError = previousOnError;
    }
    if (scrollErrors.isNotEmpty) {
      return null;
    }
  }
  return primary.position.pixels;
}

/// 把主滚动视图拉回顶部。
///
/// 长截图必须从顶部开始，否则会把「当前滚动位置」以上那一段裁掉。
/// 目标偏移 0 永远是合法值，所以这里可以直接 `jumpTo`，不存在
/// [_scrollPageTo] 里「目标落在已销毁 viewport」的问题。
Future<void> _scrollPageToTop(WidgetTester tester) async {
  _primaryScrollable(tester)?.position.jumpTo(0);
  await tester.pump();
  await _settle(tester);
}

/// 翻页帧的滚动目标：**直接滚到底**（`maxScrollExtent`）。
///
/// ## 为什么是「滚到底」而不是按比例或切片
///
/// 截图档的要求很朴素：**每张图都是设备视口（1344×2992）**，而且第二张要让人
/// 看到首屏没露出的那部分。两件事同时满足的做法只有一种——把页面滚到最后，
/// 用完整视口截尾部：
///
/// - 按比例（`maxScrollExtent × 0.55`）：只溢出十几像素的页面，第二帧和首屏几乎
///   逐像素相同（废图）；多屏页面又只到中段。
/// - 按视口切片再给末帧改帧高：解了重复，但末帧比例不是设备比例（被判定为
///   「比例变了」），也不该出现在一份页面截图集里。
///
/// 返回值是滚动目标；内容溢出不足 [_minScrollFraction] 个视口时返回 null——
/// 那点位移（几十像素）截出来就是首屏的复制，长截图已经覆盖了这点尾巴。
double? _bottomScrollOffset(WidgetTester tester) {
  final primary = _primaryScrollable(tester);
  if (primary == null) return null;
  final position = primary.position;
  if (!position.hasContentDimensions) return null;
  final extent = position.maxScrollExtent;
  final viewport = position.viewportDimension;
  if (extent <= 0 || viewport <= 0) return null;
  if (extent < viewport * _minScrollFraction) return null;
  return extent;
}

// ── Extra surfaces ──────────────────────────────────────────────────────────
// The catalog is one shot per route; several real capabilities only exist in a
// state a single at-rest route cannot show (a confirmation card awaiting a tap,
// an expanded source strip, a photo-recognition dialog). These extras reuse the
// same pump/capture machinery and are numbered after the catalog so the two sets
// sort together in `pkgs/screenshots/output/`.

/// One extra capture: a filename-independent description plus the setup that
/// drives the app into the state to shoot.
class _ExtraCapture {
  const _ExtraCapture({
    required this.group,
    required this.page,
    required this.route,
    required this.note,
    this.assistantConversation,
    this.prepare,
    this.signedOut = false,
    this.recordLayout,
    this.longCapture = false,
    this.scrolledCapture = false,
  });

  final String group;
  final String page;
  final String route;
  final String note;

  /// Overrides the assistant fixture so the page loads a richer conversation.
  final AssistantConversation? assistantConversation;

  /// Runs after navigation; the place to open drawers/dialogs and pump.
  ///
  /// 第二个参数是本次截图的 [ProviderContainer]：有些状态（趋势维度、搜索
  /// 提交）只有换一种方式驱动才稳定——对屏幕外的控件 `tap` 打不中，而直接
  /// 走 notifier 与用户操作是同一条状态通路。
  final Future<void> Function(WidgetTester tester, ProviderContainer container)?
  prepare;

  /// Renders the app signed out.
  ///
  /// Every catalog capture renders the simulated signed-in user, and the router
  /// sends an authenticated session away from `/login`. Auth surfaces therefore
  /// cannot use the shared session override: with it they redirect before the
  /// golden is taken, which shows up as a capture of the shell rather than the
  /// form.
  final bool signedOut;

  /// Replaces the Record layout with a plugin showcase layout for capture.
  final SurfaceLayout? recordLayout;

  /// Whether the extra also emits scroll frames / long screenshot.
  final bool longCapture;
  final bool scrolledCapture;
}

final List<_ExtraCapture> _extraCaptures = <_ExtraCapture>[
  _ExtraCapture(
    group: 'record',
    page: 'trend',
    route: '/record',
    note: '记录页 · 内嵌迷你趋势卡展开（覆盖率、周趋势折线与周/月切换）',
    prepare: (tester, container) async {
      final toggle = find.byKey(const Key('mini-trend-toggle'));
      if (toggle.evaluate().isEmpty) return;
      await tester.ensureVisible(toggle.first);
      await _settle(tester);
      await tester.tap(toggle.first);
      await _settle(tester);
      final card = find.byKey(const Key('mini-trend-card'));
      if (card.evaluate().isNotEmpty) {
        await Scrollable.ensureVisible(
          tester.element(card.first),
          alignment: 0,
        );
        await _settle(tester);
      }
    },
  ),
  _ExtraCapture(
    group: 'plugins',
    page: 'health-kit',
    route: '/record',
    note:
        '健康趋势组件（luminous.health-kit）：热力图 / 指标进度 / 饮水 / 水滴进度 / 习惯进度环 / 目标环 / 体重趋势 / 睡眠摘要 / 趋势图 / 睡眠分期',
    recordLayout: _healthKitRecordLayout,
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'plugins',
    page: 'meal-kit',
    route: '/record',
    note: '饮食营养组件（luminous.meal-kit）：餐单计划 / 餐食摘要 / 宏量营养 / 营养素目标',
    recordLayout: _mealKitRecordLayout,
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'plugins',
    page: 'labs-kit',
    route: '/record',
    note:
        '化验报告组件（luminous.labs-kit）：趋势带 / 结果行 / 文档行 / 指标卡 / 对比表 / 生命体征趋势 / 报告时间线',
    recordLayout: _labsKitRecordLayout,
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'plugins',
    page: 'meds-kit',
    route: '/record',
    note: '用药扩展组件（luminous.meds-kit）：药品库存卡 / 泡罩板 / 减量时间线 / 剂量历史月历',
    recordLayout: _medsKitRecordLayout,
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'plugins',
    page: 'cycle-kit',
    route: '/record',
    note: '周期记录组件（luminous.cycle-kit）：周期阶段卡 / 周期日历 / 症状标签 / 流量选择器',
    recordLayout: _cycleKitRecordLayout,
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'plugins',
    page: 'workout-kit',
    route: '/record',
    note: '运动组件（luminous.workout-kit）：肌群图 / 动作库 / 运动轨迹',
    recordLayout: _workoutKitRecordLayout,
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'settings',
    page: 'nav-customizer',
    route: '/customize/nav',
    note: '底部导航编排：显示/隐藏两段列表、行内改名/换图标与外观设置',
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'settings',
    page: 'nav-customizer-glass',
    route: '/customize/nav',
    note: '底部导航编排：玻璃拟态预设与高级参数',
    prepare: (tester, container) async {
      container
          .read(navDraftProvider.notifier)
          .setAppearance(const NavAppearance(glassEnabled: true));
      await _settle(tester);
    },
    longCapture: true,
    scrolledCapture: true,
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'write-proposal',
    route: '/assistant',
    note: '工具写入待确认：create_daily_record 草稿卡片（确认前未写入）',
    assistantConversation: buildAssistantPendingWriteConversation(),
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'write-confirmed',
    route: '/assistant',
    note: '工具写入已确认：approve 后后端执行、卡片转为已确认',
    assistantConversation: buildAssistantConfirmedWriteConversation(),
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'source-detail',
    route: '/assistant',
    note: '来源条展开：工具覆盖度/置信度/歧义/来源表/溯源引用',
    assistantConversation: buildAssistantToolSourceConversation(),
    prepare: (tester, container) async {
      await tester.tap(find.byKey(const Key('assistant-source-strip')).first);
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'model-options',
    route: '/assistant',
    note: '聊天输入栏模型与推理强度选择器展开（内联在输入区上方）',
    prepare: (tester, container) async {
      await tester.tap(find.byKey(const Key('assistant-model-pill')));
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'image-draft',
    route: '/assistant',
    note: '图片输入：已上传待发送的缩略图预览与模型/引擎入口',
    prepare: (tester, container) async {
      await container
          .read(assistantControllerProvider.notifier)
          .addPendingImage(
            bytes: simulatedAssistantDraftImageBytes(),
            contentType: 'image/png',
          );
      final draft = container
          .read(assistantControllerProvider)
          .pendingImages
          .first
          .bytes;
      await tester.runAsync(() async {
        await precacheImage(
          MemoryImage(draft),
          tester.element(find.byType(LuminousApp)),
        );
      });
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'settings',
    page: 'models-add-custom',
    route: '/settings/ai/models/add',
    note: '添加模型提供商：自定义模型 API 表单（端点、协议与手动模型）',
    prepare: (tester, container) async {
      await tester.tap(find.text('自定义模型 API'));
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'settings',
    page: 'models-add-openai',
    route: '/settings/ai/models/add',
    note: '添加模型提供商：内置 OpenAI 模板表单（显示名/端点/API Key/模型多选）',
    prepare: (tester, container) async {
      await tester.tap(find.byKey(const Key('models-catalog-openai')));
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'capabilities',
    route: '/assistant',
    note: '能力面板：可用工具清单与状态（含未授权工具）',
    prepare: (tester, container) async {
      await tester.tap(find.byKey(const Key('assistant-capabilities-action')));
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'conversations',
    route: '/assistant',
    note: '会话抽屉：近期会话列表、当前会话与搜索入口',
    prepare: (tester, container) async {
      await tester.tap(
        find.byKey(const Key('assistant-recent-conversations-action')),
      );
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'assistant',
    page: 'replaced-answer',
    route: '/assistant',
    note: '重新生成后的旧回答灰态与「已替换」标签',
    assistantConversation: buildAssistantReplacedConversation(),
  ),
  _ExtraCapture(
    group: 'scan',
    page: 'photo-method-picker',
    route: '/medicine/search',
    note: '药物图检索入口：OCR 文字识别 / AI 智能识别方式选择',
    prepare: (tester, container) async {
      // Not awaited: the sheet only completes when the user picks a method, and
      // the screenshot is taken while it is still open.
      unawaited(showMedicineBoxScanSheet(_hostContext(tester)));
      await _settle(tester);
    },
  ),
  _ExtraCapture(
    group: 'scan',
    page: 'photo-recognize-ocr',
    route: '/medicine/search',
    note: '药物图检索结果：OCR 路径候选匹配与置信度排序',
    prepare: (tester, container) async {
      await _showRecognizeDialog(tester, MedicineScanMethod.ocr, 'OCR 文字识别');
    },
  ),
  _ExtraCapture(
    group: 'scan',
    page: 'photo-recognize-ai',
    route: '/medicine/search',
    note: '药物图检索结果：AI 识别路径候选列表展开',
    prepare: (tester, container) async {
      await _showRecognizeDialog(tester, MedicineScanMethod.ai, 'AI 智能识别');
      await tester.tap(find.textContaining('从列表选择其他匹配'));
      await _settle(tester);
    },
  ),
  const _ExtraCapture(
    group: 'auth',
    page: 'login',
    route: '/login',
    note: '登录页：邮箱凭据登录 + Logto / Pocket ID 外部登录入口（未登录态）',
    signedOut: true,
  ),
  const _ExtraCapture(
    group: 'auth',
    page: 'register',
    route: '/register',
    note: '注册页：邮箱注册与验证码入口（未登录态）',
    signedOut: true,
  ),
  const _ExtraCapture(
    group: 'auth',
    page: 'forgot-password',
    route: '/forgot-password',
    note: '找回密码页：邮箱验证码重置流程入口（未登录态）',
    signedOut: true,
  ),

  // ── 回顾页：多维度趋势图的三个维度 ─────────────────────────────
  //
  // 「健康趋势」是同一张折线图按维度切换（用药完成率 / 饮水 / 睡眠）。
  // 单张 at-rest 截图只能看到默认维度，另外两个必须切 tab 才出现；
  // 三者一起才是「多维度」的证据。
  //
  // **不要按文案 `tap('饮水')`**：中文字面量在页面里出现三次（覆盖率小卡、
  // 趋势卡的 tab、多维度趋势图的图例），`.last` 命中的是图例——它不可点，
  // 于是三张图完全一样。层级不明的「点一下」还会因为 tab 在屏幕外而打空。
  // 这里直接走选中维度的 notifier，与用户点 tab 触发的是同一个 provider。
  _ExtraCapture(
    group: 'review',
    page: 'trend-medication',
    route: '/review',
    note: '回顾 · 健康趋势（用药完成率维度）',
    prepare: (tester, container) async {
      await _selectReviewTrend(tester, container, ReviewDataKind.medication);
    },
  ),
  _ExtraCapture(
    group: 'review',
    page: 'trend-water',
    route: '/review',
    note: '回顾 · 健康趋势（饮水维度）',
    prepare: (tester, container) async {
      await _selectReviewTrend(tester, container, ReviewDataKind.water);
    },
  ),
  _ExtraCapture(
    group: 'review',
    page: 'trend-sleep',
    route: '/review',
    note: '回顾 · 健康趋势（睡眠维度）',
    prepare: (tester, container) async {
      await _selectReviewTrend(tester, container, ReviewDataKind.sleep);
    },
  ),

  // ── 用药页：切到「图」视图后的样子 ───────────────────────────
  //
  // 列表/图是两个变体，但默认截出来只有列表。若不专门拍，`graphview` 的分层图
  // 在整个产物集里没有任何证据——它坏了也不会有人发现。
  _ExtraCapture(
    group: 'medicine',
    page: 'graph-view-mechanism',
    route: '/medicine',
    note: '用药 · 机制通路的图视图（Sugiyama 分层）',
    prepare: (tester, container) async {
      await _toggleGraphView(tester, last: false);
    },
  ),
  _ExtraCapture(
    group: 'medicine',
    page: 'graph-view-cascade',
    route: '/medicine',
    note: '用药 · 级联传播的图视图（四跳链）',
    prepare: (tester, container) async {
      await _toggleGraphView(tester, last: true);
    },
  ),

  // ── 同步失败页：单条展开诊断信息 ─────────────────────────────
  //
  // 列表态是默认态，展开态才是排查时真正读的那一屏：诊断面板里的
  // wire 字段、trace、原始异常只在这里出现，不专门截就没有证据。
  _ExtraCapture(
    group: 'mine',
    page: 'sync-failures-diagnostics',
    route: '/mine/sync/failures',
    note: '同步失败 · 首条展开诊断信息（wire 字段、trace、原始异常与复制入口）',
    prepare: (tester, container) async {
      final toggle = find
          .byKey(const Key('sync-failed-entry-diagnostics'))
          .first;
      await tester.ensureVisible(toggle);
      await _settle(tester);
      await tester.tap(toggle);
      await _settle(tester);
      await tester.ensureVisible(toggle);
      await _settle(tester);
    },
  ),
];

/// 各页面额外导出的区块，按 `<group>/<id>` 索引。
///
/// 声明在这里而不是在 catalog 里：catalog 是「拍哪些页面」，这是「页面上
/// 再切出哪些块」。两者会独立变化——新增一个可导出的卡片不该改动页面清单。
///
/// 每个条目对应源码里一个 `Exportable(capture: ComponentCapture(...))`。
/// 找不到那个 key 时会记进 `missingComponents`，在 teardown 里报告。
final Map<String, List<ComponentCapture>> _componentCaptures =
    <String, List<ComponentCapture>>{
      'shell/medicine': const <ComponentCapture>[
        ComponentCapture(
          key: Key('component:medicine-home-search-bar'),
          name: 'home-search-bar',
          note: 'Medicine home search entry',
        ),
      ],
    };

/// 把关系图卡切到「图」视图，并滚到它进入视口。
///
/// [last] 为真时取最后一个切换钮（级联），否则取第一个（机制通路）。
/// 切换钮是图标按钮，语义标签在 `Semantics` 上，所以按 Key 找更稳。
Future<void> _toggleGraphView(WidgetTester tester, {required bool last}) async {
  final toggles = find.byKey(const Key('medicine-graph-view-toggle'));
  if (toggles.evaluate().isEmpty) return;
  final target = last ? toggles.last : toggles.first;
  await tester.ensureVisible(target);
  await _settle(tester);
  await tester.tap(target);
  await _settle(tester);
  // 图卡片比列表高，再滚一次让它整体进入视口。
  await tester.ensureVisible(target);
  await _settle(tester);
}

/// 切到回顾页「健康趋势」的指定维度，并把趋势卡滚进视口。
///
/// 维度走 [reviewTrendDimensionProvider]——与用户点趋势卡的 tab 是同一条
/// 状态通路，因此不会因为「tab 在屏幕外 / 命中的是别处的同名文字」而失效
/// （那正是三张趋势图曾经完全相同的原因）。
///
/// 滚的是 `ensureVisible`（趋势卡带 `review-trend-section` key），不是「滚到底」：
/// 结尾那几个组件的高度随维度变化，固定滚到底会把 tab 行推出视口。
Future<void> _selectReviewTrend(
  WidgetTester tester,
  ProviderContainer container,
  ReviewDataKind kind,
) async {
  container.read(reviewTrendDimensionProvider.notifier).select(kind);
  await tester.pump();
  await _settle(tester);

  final section = find.byKey(const Key('review-trend-section'));
  if (section.evaluate().isEmpty) return;
  await tester.ensureVisible(section);
  await tester.pump();
  await _settle(tester);
}

/// A context below both `Localizations` and the app `Navigator`.
///
/// `tester.element(find.byType(LuminousApp))` is the *root* widget element: the
/// `Localizations`/`Navigator` are built inside it, so that context has neither
/// (`showAppDialog` asserts on `Navigator.of(context)`, and
/// `showMedicineBoxScanSheet` reads `AppLocalizations.of(context)!`). The
/// outermost `Navigator`'s own element is equally unusable — it is the navigator
/// itself. Its first child is below both, which is exactly what a real
/// `onPress` callback receives.
BuildContext _hostContext(WidgetTester tester) {
  final navigator = tester.element(find.byType(Navigator).first);
  Element? child;
  navigator.visitChildren((element) => child ??= element);
  final context = child;
  if (context == null) {
    throw StateError(
      'The app Navigator has no child to use as a host context.',
    );
  }
  return context;
}

/// Path of the synthetic medicine-box photo used as the recognition dialog's
/// thumbnail.
///
/// Drawn and encoded at capture time into the system temp directory rather than
/// committed as a binary: the generator stays self-contained, and the "photo" is
/// fixture decoration, not app content.
String get _boxPhotoPath =>
    '${Directory.systemTemp.path}/luminous_screenshot_medicine_box.png';

/// Draws the synthetic box photo to disk if it is not already there.
///
/// Both the PNG encode and the file write are real async work, so this must run
/// inside [WidgetTester.runAsync] — the fake-async zone would never complete it.
Future<void> _ensureBoxPhoto(WidgetTester tester) async {
  final file = File(_boxPhotoPath);
  if (file.existsSync()) return;

  await tester.runAsync(() async {
    const size = ui.Size(480, 480);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final stroke = ui.Paint()
      ..color = const ui.Color(0xFFB2B6BC)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 3;

    // Backdrop, carton body, header band.
    canvas
      ..drawRect(
        ui.Offset.zero & size,
        ui.Paint()..color = const ui.Color(0xFFCED0D4),
      )
      ..drawRRect(
        ui.RRect.fromRectAndRadius(
          const ui.Rect.fromLTRB(40, 90, 440, 390),
          const ui.Radius.circular(18),
        ),
        ui.Paint()..color = const ui.Color(0xFFFAFAFC),
      )
      ..drawRRect(
        ui.RRect.fromRectAndRadius(
          const ui.Rect.fromLTRB(40, 90, 440, 390),
          const ui.Radius.circular(18),
        ),
        stroke,
      )
      ..drawRect(
        const ui.Rect.fromLTRB(43, 93, 437, 178),
        ui.Paint()..color = const ui.Color(0xFFE2E9F5),
      )
      // Product name bar and two text lines.
      ..drawRect(
        const ui.Rect.fromLTRB(70, 210, 410, 258),
        ui.Paint()..color = const ui.Color(0xFF2E58C8),
      )
      ..drawRect(
        const ui.Rect.fromLTRB(70, 282, 340, 312),
        ui.Paint()..color = const ui.Color(0xFF969BA2),
      )
      ..drawRect(
        const ui.Rect.fromLTRB(70, 326, 300, 348),
        ui.Paint()..color = const ui.Color(0xFFB2B6BC),
      )
      // Approval-number block.
      ..drawRect(
        const ui.Rect.fromLTRB(300, 300, 410, 372),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      )
      ..drawRect(
        const ui.Rect.fromLTRB(300, 300, 410, 372),
        ui.Paint()
          ..color = const ui.Color(0xFF787C82)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 2,
      );

    final image = await recorder.endRecording().toImage(480, 480);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) {
      throw StateError('Could not encode the synthetic medicine-box photo.');
    }
    await file.writeAsBytes(data.buffer.asUint8List());
  });
}

/// Opens the real recognition dialog over the current page.
Future<void> _showRecognizeDialog(
  WidgetTester tester,
  MedicineScanMethod method,
  String methodLabel,
) async {
  await _ensureBoxPhoto(tester);

  // `Image.file` decodes through a real async file read, which never completes
  // inside the fake-async test zone — the 60x60 thumbnail would capture blank.
  // Run the decode for real first; the dialog's `Image.file` then hits the
  // populated image cache synchronously.
  final provider = FileImage(File(_boxPhotoPath));
  await tester.runAsync(() => precacheImage(provider, _hostContext(tester)));

  unawaited(
    showAppDialog<void>(
      context: _hostContext(tester),
      barrierDismissible: false,
      // `DialogShell` 断言禁止「scrollable: false 且没有 maxHeight」：内容一旦
      // 高于弹窗上限就会静默溢出底边。识别结果列表是可变长的，这里给有界高度；
      // 保留 `scrollable: false` 是因为列表自己要滚，外层滚动层会和它抢手势。
      scrollable: false,
      maxHeight: _frameHeight * 0.85,
      builder: (_) => MedicineRecognizeDialog(
        imagePath: _boxPhotoPath,
        method: method,
        methodLabel: methodLabel,
        results: simulatedBoxScanResults(),
        onRetake: () {},
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  final screenshotCatalog = CatalogLoader().load();
  final captured = <String>[];
  final renderedTexts = <String, List<String>>{};

  /// 声明了导出、但当页上找不到对应 key 的组件。
  ///
  /// 记下来而不是静默跳过：一个组件从页面里消失是个真问题（key 被改、
  /// 区块被条件隐藏），而这个工具的全部价值就是「声明了就有图」。
  final missingComponents = <String>[];
  final manifest = StringBuffer()
    ..writeln('# Luminous page-catalog screenshots (generated)')
    ..writeln()
    ..writeln('产物根下按 `png/<module>/<platform>/` 分层；')
    ..writeln('`<page>.png` 是首屏，`<page>-scrolled.png` 是翻页帧，')
    ..writeln('`long/` 放整页长截图，`components/` 是单区块裁剪。')
    ..writeln()
    ..writeln('| File | Group | Page | Route | Text widgets | Note |')
    ..writeln('| --- | --- | --- | --- | --- | --- |');

  setUpAll(() async {
    Directory(_outputDirRelative).createSync(recursive: true);
    _installPlatformStubs();
    await _loadFonts();
  });

  /// Shared capture body: frame, navigate, prime, prepare, dump text, shoot,
  /// record, then unmount and drain before the binding's invariant check.
  ///
  /// 每个页面产出（`<module>/<platform>/` 下）：
  /// 1. `<page>.png` — 首屏；
  /// 2. `<page>-scrolled.png`… — 首屏以下的整页翻页
  ///    （仅当内容溢出，每帧只露出新内容，见 [_pageTurnPlan]）；
  /// 3. `long/<page>.png` — 整页长截图（仅当内容溢出）。
  Future<void> capture(
    WidgetTester tester, {
    required _Placement placement,
    required String name,
    required String route,
    AssistantConversation? assistantConversation,
    Future<void> Function(WidgetTester tester)? prepare,

    /// extras 用：能拿到本次截图的 container，用来直接驱动 provider 状态。
    Future<void> Function(WidgetTester tester, ProviderContainer container)?
    prepareWithContainer,
    bool signedOut = false,
    bool longCapture = true,
    bool scrolledCapture = true,
    // 桌面档：1280x800 + 窗口 chrome。默认手机档，行为与改动前一致。
    bool desktop = false,
    // 打开实验开关 + 注入一份已生成的 surface 消息，用于截生成式 UI。
    bool generative = false,
    SurfaceLayout? recordLayout,

    /// 本页要额外导出的区块；空表示只出整页帧。
    List<ComponentCapture> components = const <ComponentCapture>[],
    required void Function(String relativePath, int textWidgetCount) record,
  }) async {
    _frame = desktop ? _desktopFrame : _phoneFrame;
    final dir = _dirFor(placement);
    final baseName = placement.page;
    _ensureOutputDir(dir);

    tester.view.physicalSize = Size(
      _frameWidth * _frameDpr,
      _frameHeight * _frameDpr,
    );
    tester.view.devicePixelRatio = _frameDpr;
    addTearDown(tester.view.reset);

    final container = await _pumpPage(
      tester,
      assistantConversation: assistantConversation,
      signedIn: !signedOut,
      desktopChrome: desktop,
      generative: generative,
      recordLayout: recordLayout,
    );

    // Navigate by route rather than tapping through the UI: the catalog is
    // ~45 pages, and taps would be far more brittle than `go`.
    final resolved = _resolveRoute(route);
    container.read(appRouterProvider).go(resolved);
    await _settle(tester);

    await _primeRoute(container, tester, resolved);

    if (prepare != null) {
      await prepare(tester);
      await _settle(tester);
    }
    if (prepareWithContainer != null) {
      await prepareWithContainer(tester, container);
      await _settle(tester);
    }

    // 生成式 UI 的冷启动恢复是异步的：`GenerativeSurfaceNotifier.build`
    // 先同步返回 `Idle`（不占位），再 await 一次缓存读取把状态推成 `Ready`。
    // `_settle` 在「当前没有待调度帧」时就返回，正好会卡在 Idle 与 Ready 之间，
    // 于是截到的是空态入口而不是重放出来的消息。这里显式多推几轮，让那次
    // 异步读取与其后的 setState 都落定。
    if (generative) {
      // 生成式区块的**声明**写进 KV 后，编排页那一行要等一次异步读取才显示
      // 用户填的名字。这里多推几轮让那次读取落定，否则截到的是「尚未配置」。
      //
      // 注意：这里**不等生成内容**。生成结果的渲染依赖一次真实异步读取，
      // `flutter_test` 的假时钟推不动它（`pump` 不推进真实 Future），在截图
      // 流程里无法稳定复现——页面侧的生成内容属于 widget 测试的领域，见
      // `test/generative/generative_surface_test.dart`。
      await _settle(tester);
      for (var i = 0; i < 12; i += 1) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // Record the rendered text instead of asserting on it. The catalog's
    // `expectVisible` strings describe the e2e fixture's copy, which this
    // generator deliberately does not use; the diagnostics below are what
    // proves a page captured populated content rather than a skeleton.
    //
    // Text-field content lives in `EditableText`, not `Text`, so a form that
    // prefill correctly would otherwise look empty here.
    void dumpRendered(String relativePath) {
      final rendered = <String>[];
      for (final element in find.byType(Text).evaluate()) {
        final data = (element.widget as Text).data;
        if (data != null && data.trim().isNotEmpty) {
          rendered.add(data.trim());
        }
      }
      for (final element in find.byType(EditableText).evaluate()) {
        final data = (element.widget as EditableText).controller.text;
        if (data.trim().isNotEmpty) {
          rendered.add(data.trim());
        }
      }
      renderedTexts[relativePath] = rendered;
      record(relativePath, rendered.length);
    }

    final firstFrame = '$dir/$baseName.png';
    dumpRendered(firstFrame);

    await expectLater(
      find.byType(LuminousApp),
      matchesGoldenFile(_goldenPath(dir, '$baseName.png')),
    );

    captured.add(firstFrame);

    // ── 组件帧：按 RepaintBoundary 精确截取 ─────────────────────────────
    //
    // 每个 `Exportable` 在自己的 key 上有一个重绘边界，截那个边界得到的
    // 就是组件自身的像素，不含页面背景、不含相邻区块。缺失的 key 记一条
    // 警告而不是让整轮失败：一个组件被删掉时，其余组件仍然该产出。
    //
    // 这里不用 `matchesGoldenFile`。它走 `OffsetLayer.toImage` 的默认
    // `pixelRatio: 1`，嵌套边界截出来是逻辑像素——搜索栏 420×56，边长只有
    // 页面帧（1344×2992）的三分之一。组件图是给页面引用的成品，不是回归
    // 基线，所以直接在 [tester.runAsync] 里按设备像素比取位图写文件。
    // `runAsync` 是必需的：`toImage` 在假时钟区里等不到合成，会挂住
    // （flutter/flutter#49317）。
    if (components.isNotEmpty) {
      final componentDir = '$dir/components';
      _ensureOutputDir(componentDir);
      for (final component in components) {
        if (component.only != null && component.only != route) continue;
        final finder = find.byKey(component.key);
        if (finder.evaluate().isEmpty) {
          missingComponents.add('$dir/${component.name}');
          continue;
        }
        final path = '$componentDir/${component.name}.png';
        dumpRendered(path);
        final boundary = tester.renderObject<RenderRepaintBoundary>(finder);
        final pixelRatio = tester.view.devicePixelRatio;
        final bytes = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: pixelRatio);
          try {
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            return data!.buffer.asUint8List();
          } finally {
            image.dispose();
          }
        });
        File(
          _outputPath(componentDir, '${component.name}.png'),
        ).writeAsBytesSync(bytes!);
        captured.add(path);
      }
    }

    // ── 滚动后的第二帧：直接滚到底 ───────────────────────────────────
    //
    // 此前每个页面只截首屏，标题以下的内容全部看不见：用药页新增的十个
    // 关系图卡片、回顾页的趋势区块、我的页的下半部分都不在证据范围内。
    //
    // 做法是**滚到 `maxScrollExtent`（页面底部）**再截一张，帧仍然保持设备
    // 比例。以前「滚到 55%」会让只溢出一点点的页面产出与首屏几乎逐像素相同的
    // 重复图；而按「剩余内容高度」改帧高虽然不重复，却破坏了截图档的比例。
    //
    // 溢出不足半屏的页面不产帧（见 [_bottomScrollOffset]）：那点位移截出来就是
    // 首屏复制，尾部由长截图覆盖。
    //
    // 桌面档不产出这一帧（`scrolledCapture`）：它证明的是「内容溢出一屏」，
    // 而桌面上这个结论本身就是要看的信号——如果五个 tab 在 1280×800 下
    // 仍然全部溢出，说明布局还没有利用宽屏，评审时应当直接看到「只有首屏
    // 一张图」，而不是被同名的第二帧稀释掉这个信号。
    if (scrolledCapture) {
      final bottom = _bottomScrollOffset(tester);
      if (bottom != null) {
        final actual = await _scrollPageTo(tester, bottom);
        if (actual != null) {
          final scrolledFrame = '$dir/$baseName-scrolled.png';
          dumpRendered(scrolledFrame);
          await expectLater(
            find.byType(LuminousApp),
            matchesGoldenFile(_goldenPath(dir, '$baseName-scrolled.png')),
          );
          captured.add(scrolledFrame);
        }
        await _scrollPageToTop(tester);
      }
    }

    // ── 整页长截图 ──────────────────────────────────────────────────
    //
    // 把帧高临时拉到「内容总高 + chrome」，一次性画出整页：这是「这个页面
    // 到底有多长」最省事的证据。
    //
    // 高度必须带上 chrome（底部 tab bar / 安全区）：只按内容高画帧，滚动视口
    // 会跟着缩小同样多，最后一屏的内容被骨架裁掉一截——以前的长截图就是这样
    // 把页面尾部切掉的。
    //
    // 只在内容确实溢出时产出；高度封顶 [_longMaxHeight]，防止异常布局
    // 生成一张打不开的图。
    final contentHeight = _pageContentHeight(tester);
    if (longCapture &&
        contentHeight != null &&
        contentHeight > _frameHeight * 1.05) {
      await _scrollPageToTop(tester);
      final longHeight = (contentHeight + _pageChromeHeight(tester)).clamp(
        _frameHeight,
        _longMaxHeight,
      );
      tester.view.physicalSize = Size(
        _frameWidth * _longDpr,
        longHeight * _longDpr,
      );
      tester.view.devicePixelRatio = _longDpr;
      await tester.pump();
      await _settle(tester);
      await _scrollPageToTop(tester);

      final longDir = '$dir/$_longDir';
      final longFile = '$longDir/$baseName.png';
      _ensureOutputDir(longDir);
      dumpRendered(longFile);
      await expectLater(
        find.byType(LuminousApp),
        matchesGoldenFile(_goldenPath(longDir, '$baseName.png')),
      );
      captured.add(longFile);

      // 还原常规帧，后面的 teardown 与其它断言都按原尺寸走。
      await _restoreFrameSize(tester);
    }

    // Unmount and drain before the binding's end-of-test invariant check.
    // `addTearDown(container.dispose)` runs *after* that check, so several
    // providers (and drift's connection) leave zero-duration timers behind
    // and the case fails with "A Timer is still pending" even though the
    // capture already succeeded.
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    // Pump both a zero-delay step (drains microtask-scheduled timers) and
    // real elapsed time (drains debounce / retry timers) before the
    // binding's end-of-test invariant check.
    await tester.pump(Duration.zero);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));
  }

  /// Per-page pre-capture steps that the const catalog cannot hold.
  ///
  /// `screenshotCatalog` is `const`, so a `prepare` closure cannot live on the
  /// entry. Anything that needs a tap before the frame is registered here by
  /// `$group/$id` instead, and `capture` merges it with the catalog's own
  /// `prepare` field.
  final Map<String, Future<void> Function(WidgetTester)> catalogPrepares = {
    // Every detail section starts collapsed, so a plain route capture shows only
    // the section headers. Opening "不良反应" is what makes the frame test the
    // reactions render path rather than the accordion chrome.
    'medicine/detail-drugbank-reactions': (tester) async {
      await tester.tap(find.text('不良反应').first);
      await tester.pumpAndSettle();
    },
  };

  Future<void> runCatalogPrepare(
    WidgetTester tester,
    String group,
    String id,
    Future<void> Function(WidgetTester)? catalogPrepare,
  ) async {
    if (catalogPrepare != null) {
      await catalogPrepare(tester);
    }
    final extra = catalogPrepares['$group/$id'];
    if (extra != null) {
      await extra(tester);
    }
  }

  // ── 桌面档：五个 tab 根页 ────────────────────────────────────────────
  //
  // 1280x800 落在 M3 `large` 档，侧边栏、分组、三层底色与桌面密度全部出现。
  // 落在 `<module>/desktop/`，与同一页面的手机档并排——同一个页面在两个尺寸
  // 下的差异，正是这一档要看的证据。
  //
  // 不产出翻页帧与长截图：桌面内容区一次能容纳更多，滚动帧的价值低于手机档；
  // 而 1280x800 的整页长截图会得到一张高度远超宽度的怪图。
  for (final target in screenshotCatalog.where((t) => t.group == _shellGroup)) {
    testWidgets(
      'generate desktop/${target.id}',
      (tester) => capture(
        tester,
        desktop: true,
        placement: _placementFor(
          target.group,
          target.id,
          platform: _Platform.desktop,
        ),
        name: target.id,
        route: target.route,
        prepare: (tester) =>
            runCatalogPrepare(tester, target.group, target.id, null),
        longCapture: false,
        scrolledCapture: false,
        record: (name, count) => manifest.writeln(
          '| `$name` | ${target.group} | ${target.id} | '
          '`${target.route}` | $count | desktop 1280x800${_frameKindLabel(name)} |',
        ),
      ),
      timeout: const Timeout(Duration(seconds: 45)),
    );
  }

  // ── 桌面档：全部二级页 ──────────────────────────────────────────────
  //
  // 手机档里的每一个二级页，在桌面档都有对应的一张，落在同一模块的
  // `desktop/` 目录下——与它自己的手机档同名，不再靠 `<group>-<id>` 前缀
  // 在扁平目录里避重。
  //
  // 这一档的价值不在「和手机档长得一样」，而在它暴露的问题：内容列是否与
  // 桌面壳对齐、长文行宽是否越过阅读上限、表单是否还在贴边。曾经的
  // `maxContentWidth`（桌面档 1600，而窗口只有 1280）就是被这一档看出来的
  // ——上限从未生效，二级页比一级页的内容宽出 200 余像素。
  for (final target in screenshotCatalog.where((t) => t.group != _shellGroup)) {
    final page = _pageFor(target.group, target.id);
    testWidgets(
      'generate desktop/${target.group}/${target.id}',
      (tester) => capture(
        tester,
        desktop: true,
        placement: _placementFor(
          target.group,
          target.id,
          platform: _Platform.desktop,
        ),
        name: page,
        route: target.route,
        prepare: (tester) =>
            runCatalogPrepare(tester, target.group, target.id, null),
        longCapture: false,
        scrolledCapture: false,
        record: (name, count) => manifest.writeln(
          '| `$name` | ${target.group} | ${target.id} | '
          '`${target.route}` | $count | desktop 1280x800（二级页）'
          '${_frameKindLabel(name)} |',
        ),
      ),
      timeout: const Timeout(Duration(seconds: 45)),
    );
  }

  for (var i = 0; i < screenshotCatalog.length; i += 1) {
    final target = screenshotCatalog[i];
    final placement = _placementFor(target.group, target.id);

    testWidgets(
      'generate ${target.group}/${target.id}',
      (tester) => capture(
        tester,
        placement: placement,
        name: placement.page,
        route: target.route,
        prepare: (tester) =>
            runCatalogPrepare(tester, target.group, target.id, null),
        components:
            _componentCaptures['${target.group}/${target.id}'] ??
            const <ComponentCapture>[],
        record: (name, count) => manifest.writeln(
          '| `$name` | ${target.group} | ${target.id} | '
          '`${target.route}` | $count | ${target.note ?? ''}'
          '${_frameKindLabel(name)} |',
        ),
      ),
      timeout: const Timeout(Duration(seconds: 45)),
    );
  }

  for (final extra in _extraCaptures) {
    testWidgets(
      'generate ${extra.group}/${extra.page}',
      (tester) => capture(
        tester,
        placement: _placementFor(extra.group, extra.page),
        name: extra.page,
        route: extra.route,
        assistantConversation: extra.assistantConversation,
        prepareWithContainer: extra.prepare,
        signedOut: extra.signedOut,
        recordLayout: extra.recordLayout,
        // extras 是「同一条路由的某个特定状态」：弹层/抽屉/候选面板本身不占
        // 整页，翻页帧只会是首屏的原样复制；整页长截图也会在同一路由上重复
        // 产出内容几乎相同的图（趋势的三个维度就是这样）。它们的价值只在
        // 首屏那一帧。插件展示页显式选择整页截图。
        longCapture: extra.longCapture,
        scrolledCapture: extra.scrolledCapture,
        record: (name, count) => manifest.writeln(
          '| `$name` | ${extra.group} | ${extra.page} | '
          '`${extra.route}` | $count | ${extra.note}'
          '${_frameKindLabel(name)} |',
        ),
      ),
      timeout: const Timeout(Duration(seconds: 45)),
    );
  }

  // ── 生成式 UI（实验开关打开）──────────────────────────────────────
  //
  // 生成式组件默认不出现：开关关闭时 `generative.<surface>` 根本不注册，
  // 打开但没生成过时 `GenerativeSurface` 返回 null 不占位。所以这一张必须
  // **同时**做三件事——开开关、写一份已生成的 KV 文档、把组件挂进布局。
  //
  // 手机与桌面各一张：生成式结果是流式消息重放出来的，两端都要能看。
  // 编排页上的自定义区块：那一行的名字是用户填的标题，尾部的笔形按钮是
  // 配置入口。这一张要证明的是「配置发生在编排页、而不是页面上」。
  testWidgets(
    'generate genui-customizer',
    (tester) => capture(
      tester,
      generative: true,
      placement: _placementFor('generative', 'customizer'),
      name: 'customizer',
      route: '/customize/today',
      longCapture: false,
      scrolledCapture: false,
      record: (name, count) => manifest.writeln(
        '| `$name` | generative | customize/today | '
        '`/customize/today` | $count | 编排页：自定义生成式区块的名称与编辑入口'
        '${_frameKindLabel(name)} |',
      ),
    ),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  // 生成式区块在页面上的形态：三张并排的小卡。
  //
  // 与编排页那张互补——那张证明「配置在哪」，这张证明「配置之后长什么样」。
  // 内容由 `GenerativeSlotPreview` 手绘（不经过 genui 的异步恢复链路），
  // 形状与真实生成结果同构。
  for (final desktop in [false, true]) {
    final label = desktop ? 'genui-today-desktop' : 'genui-today';
    testWidgets(
      'generate $label',
      (tester) => capture(
        tester,
        generative: true,
        desktop: desktop,
        placement: _placementFor(
          'generative',
          'today',
          platform: desktop ? _Platform.desktop : _Platform.phone,
        ),
        name: 'today',
        route: '/',
        longCapture: false,
        scrolledCapture: false,
        record: (name, count) => manifest.writeln(
          '| `$name` | generative | today | `/` | $count | '
          '生成式区块：三张并排小卡'
          '${_frameKindLabel(name)} |',
        ),
      ),
      timeout: const Timeout(Duration(seconds: 45)),
    );
  }

  tearDownAll(() {
    // Sync I/O only: async file work inside the test zone would need
    // `tester.runAsync` and is not worth the deadlock risk.
    final dir = Directory(_outputDirRelative)..createSync(recursive: true);
    File('${dir.path}/MANIFEST.md').writeAsStringSync(manifest.toString());

    // Per-page text dump: the cheap way to prove a capture is populated rather
    // than a skeleton, an empty state, or an error card.
    final diagnostics = StringBuffer();
    for (final entry in renderedTexts.entries) {
      diagnostics
        ..writeln('=== ${entry.key} (${entry.value.length} text widgets)')
        ..writeln(entry.value.join(' | '))
        ..writeln();
    }
    File(
      '${dir.path}/_rendered_text.txt',
    ).writeAsStringSync(diagnostics.toString());

    // A declared component that is not on its page is a real defect: the key
    // was renamed, or the block is now conditionally hidden. Failing the whole
    // run would let one stale declaration block every other capture, so it is
    // reported as one line per missing name and nothing else is written.
    if (missingComponents.isNotEmpty) {
      final report = StringBuffer()
        ..writeln('## Components declared but not found')
        ..writeln()
        ..writeln('These keys are in `_componentCaptures` but the page did not')
        ..writeln('render them. Rename the key in source, or drop the entry.')
        ..writeln();
      for (final name in missingComponents) {
        report.writeln('- `$name`');
      }
      File(
        '${dir.path}/_missing_components.txt',
      ).writeAsStringSync(report.toString());
    }
  });
}
