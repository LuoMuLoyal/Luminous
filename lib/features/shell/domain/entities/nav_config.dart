/// 底部导航的用户配置模型。
///
/// 三分模型里的**配置**层：注册表（`TabRegistry`）决定系统里有哪些 tab，
/// 本文档决定用户挂了哪些、什么顺序、叫什么名字、用什么图标、是否可见，
/// 渲染层（`ShellPage`）只消费解析后的结果。
///
/// 全部是纯值类型，无框架依赖、无 I/O（`domain_purity`）。
library;

/// 导航配置的当前 schema 版本。
///
/// 每次破坏性改字段就 +1，并在 `nav_rules.dart` 的迁移链里补一段。
/// 读到**未知版本**时整体回退默认，不猜、不部分修复——半修好的导航比默认导航
/// 更难解释，而且用户看不出哪里坏了。
const int currentNavSchemaVersion = 1;

/// tab 的稳定身份。
///
/// 用字符串而不是 `enum`：身份会被持久化，也允许以后出现「由后端下发的 tab」，
/// 那时 `enum` 就得先扩一个 `unknown` 分支。字符串 id 一经发布永不改名。
extension type const TabId(String value) {
  static const today = TabId('today');
  static const record = TabId('record');
  static const medicine = TabId('medicine');
  static const review = TabId('review');
  static const mine = TabId('mine');

  /// Special optional tab; the only non-regular tab that may enter the nav.
  static const assistant = TabId('assistant');
}

/// Tabs hidden by default when a config has no explicit placement for them.
const Set<TabId> defaultHiddenTabIds = <TabId>{TabId.assistant};

/// Visual presets for the glassmorphism navigation bar.
enum NavGlassPreset { frosted, clear, soft, custom }

/// Resolved glass tuning for one preset.
class NavGlassPresetSpec {
  const NavGlassPresetSpec({
    required this.blurSigma,
    required this.fillOpacity,
    required this.borderOpacity,
  });

  final double blurSigma;
  final double fillOpacity;
  final double borderOpacity;
}

/// Built-in glass presets. Kept in domain so UI and renderer share one table.
const Map<NavGlassPreset, NavGlassPresetSpec> navGlassPresets = {
  NavGlassPreset.frosted: NavGlassPresetSpec(
    blurSigma: 24,
    fillOpacity: 0.72,
    borderOpacity: 0.14,
  ),
  NavGlassPreset.clear: NavGlassPresetSpec(
    blurSigma: 14,
    fillOpacity: 0.42,
    borderOpacity: 0.18,
  ),
  NavGlassPreset.soft: NavGlassPresetSpec(
    blurSigma: 30,
    fillOpacity: 0.82,
    borderOpacity: 0.10,
  ),
};

const double navGlassBlurMin = 0;
const double navGlassBlurMax = 40;
const double navGlassFillMin = 0.20;
const double navGlassFillMax = 0.95;
const double navGlassBorderMin = 0;
const double navGlassBorderMax = 0.40;

/// Glassmorphism settings for the mobile bottom navigation bar.
class NavAppearance {
  const NavAppearance({
    this.glassEnabled = false,
    this.preset = NavGlassPreset.frosted,
    this.blurSigma = 24,
    this.fillOpacity = 0.72,
    this.borderOpacity = 0.14,
  });

  static const defaults = NavAppearance();

  final bool glassEnabled;
  final NavGlassPreset preset;
  final double blurSigma;
  final double fillOpacity;
  final double borderOpacity;

  bool get isDefault => this == defaults;

  bool get isValid =>
      blurSigma.isFinite &&
      blurSigma >= navGlassBlurMin &&
      blurSigma <= navGlassBlurMax &&
      fillOpacity.isFinite &&
      fillOpacity >= navGlassFillMin &&
      fillOpacity <= navGlassFillMax &&
      borderOpacity.isFinite &&
      borderOpacity >= navGlassBorderMin &&
      borderOpacity <= navGlassBorderMax;

  NavAppearance copyWith({
    bool? glassEnabled,
    NavGlassPreset? preset,
    double? blurSigma,
    double? fillOpacity,
    double? borderOpacity,
  }) {
    return NavAppearance(
      glassEnabled: glassEnabled ?? this.glassEnabled,
      preset: preset ?? this.preset,
      blurSigma: blurSigma ?? this.blurSigma,
      fillOpacity: fillOpacity ?? this.fillOpacity,
      borderOpacity: borderOpacity ?? this.borderOpacity,
    );
  }

  NavAppearance applyPreset(NavGlassPreset next) {
    if (next == NavGlassPreset.custom) {
      return copyWith(preset: next);
    }
    final spec = navGlassPresets[next];
    if (spec == null) return this;
    return NavAppearance(
      glassEnabled: glassEnabled,
      preset: next,
      blurSigma: spec.blurSigma,
      fillOpacity: spec.fillOpacity,
      borderOpacity: spec.borderOpacity,
    );
  }

  /// Values changed by hand: mark preset as custom unless it still exactly
  /// matches one of the built-in presets.
  NavAppearance resolvePresetFromValues() {
    for (final entry in navGlassPresets.entries) {
      final spec = entry.value;
      if (blurSigma == spec.blurSigma &&
          fillOpacity == spec.fillOpacity &&
          borderOpacity == spec.borderOpacity) {
        return copyWith(preset: entry.key);
      }
    }
    return copyWith(preset: NavGlassPreset.custom);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'glassEnabled': glassEnabled,
    'preset': preset.name,
    'blurSigma': blurSigma,
    'fillOpacity': fillOpacity,
    'borderOpacity': borderOpacity,
  };

  static NavAppearance? fromJson(Object? raw) {
    if (raw == null) return defaults;
    if (raw is! Map) return null;
    final enabled = raw['glassEnabled'];
    if (enabled is! bool) return null;
    final presetName = raw['preset'];
    final preset = NavGlassPreset.values
        .where((value) => value.name == presetName)
        .firstOrNull;
    if (preset == null) return null;
    final blur = raw['blurSigma'];
    final fill = raw['fillOpacity'];
    final border = raw['borderOpacity'];
    if (blur is! num || fill is! num || border is! num) return null;
    final appearance = NavAppearance(
      glassEnabled: enabled,
      preset: preset,
      blurSigma: blur.toDouble(),
      fillOpacity: fill.toDouble(),
      borderOpacity: border.toDouble(),
    );
    if (!appearance.isValid) return null;
    return appearance;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NavAppearance &&
          glassEnabled == other.glassEnabled &&
          preset == other.preset &&
          blurSigma == other.blurSigma &&
          fillOpacity == other.fillOpacity &&
          borderOpacity == other.borderOpacity;

  @override
  int get hashCode =>
      Object.hash(glassEnabled, preset, blurSigma, fillOpacity, borderOpacity);
}

/// 单个 tab 的用户配置。
///
/// 所有字段都可缺省：缺省表示「跟随注册表默认」，不是「空」。
/// 这样注册表里改默认图标/默认文案能直接传导给没自定义过的用户，
/// 而不需要写一次迁移把所有配置刷一遍。
class TabPlacement {
  const TabPlacement({
    required this.tabId,
    required this.order,
    this.customLabel,
    this.iconName,
    this.isVisible = true,
  });

  /// 指向 `TabRegistry` 的 key。
  final TabId tabId;

  /// 在所属分组内的排序位。渲染前由 `nav_rules` 归一成连续整数。
  final int order;

  /// 用户自定义名称；null 表示用 ARB 文案。
  ///
  /// 这是 l10n 的**显式例外**：用户输入的字符串属于数据，与 `nickname` 同性质，
  /// 不进 ARB。见 `docs/reference/localization.md`。
  final String? customLabel;

  /// Lucide kebab 名（如 `heart-pulse`）；null 表示用注册表默认图标。
  ///
  /// 存名字而不是 `IconData`：`IconData.codePoint` 在 icon tree-shaking 下
  /// 不可信赖，落盘再读回来会变成豆腐块。解析走 `LucideIconBridge`，
  /// 查不到就回退注册表默认图标。
  final String? iconName;

  /// 是否显示在底栏 / 侧栏。隐藏不等于移除，配置仍然保留。
  final bool isVisible;

  TabPlacement copyWith({
    int? order,
    String? customLabel,
    bool clearCustomLabel = false,
    String? iconName,
    bool clearIconName = false,
    bool? isVisible,
  }) {
    return TabPlacement(
      tabId: tabId,
      order: order ?? this.order,
      customLabel: clearCustomLabel ? null : (customLabel ?? this.customLabel),
      iconName: clearIconName ? null : (iconName ?? this.iconName),
      isVisible: isVisible ?? this.isVisible,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TabPlacement &&
          tabId == other.tabId &&
          order == other.order &&
          customLabel == other.customLabel &&
          iconName == other.iconName &&
          isVisible == other.isVisible;

  @override
  int get hashCode =>
      Object.hash(tabId, order, customLabel, iconName, isVisible);

  /// 序列化。**只**在持久化边界使用；进渲染前必须还原成强类型。
  Map<String, Object?> toJson() => <String, Object?>{
    'tabId': tabId.value,
    'order': order,
    if (customLabel != null) 'customLabel': customLabel,
    if (iconName != null) 'iconName': iconName,
    'isVisible': isVisible,
  };

  /// 反序列化；结构不合法时返回 null，由调用方整体回退默认。
  static TabPlacement? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final tabId = raw['tabId'];
    final order = raw['order'];
    if (tabId is! String || tabId.isEmpty) return null;
    if (order is! int) return null;

    final customLabel = raw['customLabel'];
    if (customLabel != null && customLabel is! String) return null;

    final iconName = raw['iconName'];
    if (iconName != null && iconName is! String) return null;

    final isVisible = raw['isVisible'];
    if (isVisible != null && isVisible is! bool) return null;

    return TabPlacement(
      tabId: TabId(tabId),
      order: order,
      customLabel: customLabel as String?,
      iconName: iconName as String?,
      isVisible: isVisible as bool? ?? true,
    );
  }
}

/// 一份完整的导航配置。
///
/// **没有分组**：桌面侧栏的分组目前由注册表的默认分组决定，不开放给用户编排。
/// 这一点是刻意的——分组可配需要跨组拖拽编辑器（`drag_and_drop_lists`），
/// 是 4–6 天的纯 UI 成本，而它解决的诉求（「把用药挪到第三位」）用顺序就能满足。
/// 等真有人抱怨分组，再连同编辑器一起加，不在数据模型里预留半成品字段。
class NavConfig {
  const NavConfig({
    this.schemaVersion = currentNavSchemaVersion,
    this.tabs,
    this.appearance = NavAppearance.defaults,
  });

  final int schemaVersion;

  /// 用户的 tab 配置；null 表示「完全用注册表默认」。
  ///
  /// 一旦用户动过任何一项，这里就是整份配置（不是补丁）——补丁式合并会让
  /// 「恢复默认」变成两套语义，不值得。
  final List<TabPlacement>? tabs;

  /// 导航栏外观；默认传统形态。
  final NavAppearance appearance;

  bool get isDefault => tabs == null && appearance.isDefault;

  NavConfig copyWith({List<TabPlacement>? tabs, NavAppearance? appearance}) {
    return NavConfig(
      schemaVersion: currentNavSchemaVersion,
      tabs: tabs,
      appearance: appearance ?? this.appearance,
    );
  }

  /// 恢复默认配置。
  NavConfig resetToDefault() =>
      const NavConfig(schemaVersion: currentNavSchemaVersion);

  Map<String, Object?> toJson() => <String, Object?>{
    'schemaVersion': schemaVersion,
    if (tabs != null) 'tabs': [for (final tab in tabs!) tab.toJson()],
    if (!appearance.isDefault) 'appearance': appearance.toJson(),
  };

  /// 反序列化；**任何**结构问题都返回 null，由调用方整体回退默认。
  ///
  /// 未知 `schemaVersion` 同样返回 null：不猜、不部分修复。
  static NavConfig? fromJson(Object? raw) {
    if (raw is! Map) return null;

    final schemaVersion = raw['schemaVersion'];
    if (schemaVersion != currentNavSchemaVersion) return null;

    NavAppearance appearance = NavAppearance.defaults;
    if (raw.containsKey('appearance')) {
      final parsedAppearance = NavAppearance.fromJson(raw['appearance']);
      if (parsedAppearance == null) return null;
      appearance = parsedAppearance;
    }

    final tabs = raw['tabs'];
    if (tabs == null) {
      return NavConfig(
        schemaVersion: currentNavSchemaVersion,
        appearance: appearance,
      );
    }

    if (tabs is! List) return null;

    final parsed = <TabPlacement>[];
    final seen = <TabId>{};
    for (final entry in tabs) {
      final placement = TabPlacement.fromJson(entry);
      if (placement == null) return null;
      // 重复 tabId 是坏数据：两份配置指向同一个 tab，渲染顺序无法定义。
      if (!seen.add(placement.tabId)) return null;
      parsed.add(placement);
    }

    return NavConfig(
      schemaVersion: currentNavSchemaVersion,
      tabs: parsed,
      appearance: appearance,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NavConfig) return false;
    if (schemaVersion != other.schemaVersion) return false;
    if (appearance != other.appearance) return false;
    final a = tabs;
    final b = other.tabs;
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    schemaVersion,
    appearance,
    tabs == null ? null : Object.hashAll(tabs!),
  );
}
