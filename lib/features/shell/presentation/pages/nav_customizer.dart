import 'dart:async';

import 'package:drag_and_drop_lists/drag_and_drop_lists.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/design/tokens/lucide_icon_bridge.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/dialog/icon_picker_sheet.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/domain/services/nav_rules.dart';
import 'package:luminous/features/shell/presentation/providers/nav_config.dart';
import 'package:luminous/features/shell/presentation/providers/nav_draft.dart';
import 'package:luminous/features/shell/presentation/tab.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// 底部导航编排页。
///
/// 明确的编辑态：所有改动先进入 `navDraftProvider`，点「保存」才写回；
/// 取消/返回在有改动时确认放弃。列表分「显示在导航栏 / 隐藏」两段，
/// 支持拖拽（优先 `drag_and_drop_lists`；若依赖不可用则行内上移/下移）。
class NavCustomizerPage extends ConsumerStatefulWidget {
  const NavCustomizerPage({super.key});

  @override
  ConsumerState<NavCustomizerPage> createState() => _NavCustomizerPageState();
}

class _NavCustomizerPageState extends ConsumerState<NavCustomizerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(navDraftProvider.notifier).begin();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final saved = ref.watch(navConfigProvider);
    final draft = ref.watch(navDraftProvider);

    if (draft == null) {
      return PageScaffold(
        title: l10n.shellNavCustomizeTitle,
        child: const Center(child: FProgress()),
      );
    }

    final rows = ref.watch(navDraftRowsProvider);
    final visibleRows = rows.where((row) => row.isVisible).toList()
      ..sort((a, b) => a.placement.order.compareTo(b.placement.order));
    final hiddenRows = rows.where((row) => !row.isVisible).toList()
      ..sort((a, b) => a.placement.order.compareTo(b.placement.order));
    final dirty = _isDirty(saved, draft);
    final assistantVisible = visibleRows.any(
      (row) => row.id == TabId.assistant,
    );

    final content = SingleChildScrollView(
      child: ResponsiveContentFrame(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: _pageVerticalPadding(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.shellNavCustomizeDescription,
                style: context.theme.typography.body.sm.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              if (assistantVisible)
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.md),
                  child: _HintBanner(
                    key: const Key('nav-assistant-hint'),
                    text: l10n.shellNavAssistantTodayHint,
                  ),
                ),
              _buildDragLists(
                context: context,
                l10n: l10n,
                visibleRows: visibleRows,
                hiddenRows: hiddenRows,
              ),
              const SizedBox(height: Spacing.xl2),
              SectionLabel(label: l10n.shellNavAppearanceSection),
              SizedBox(height: context.titleContentGap),
              _AppearanceSection(
                appearance: draft.appearance,
                onChanged: _changeAppearance,
              ),
              const SizedBox(height: Spacing.xl),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FButton(
                  variant: FButtonVariant.outline,
                  size: FButtonSizeVariant.sm,
                  onPress: () => _confirmRestoreDefaults(context),
                  child: Text(l10n.shellNavRestoreDefaults),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.shellNavResetSaveHint,
                style: context.theme.typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_handleCancel(context));
      },
      child: PageScaffold(
        title: l10n.shellNavCustomizeTitle,
        leading: FButton(
          key: const Key('nav-customizer-cancel'),
          variant: FButtonVariant.ghost,
          size: FButtonSizeVariant.sm,
          onPress: () => unawaited(_handleCancel(context)),
          child: Text(l10n.shellNavCancelAction),
        ),
        actions: [
          FButton(
            key: const Key('nav-customizer-save'),
            size: FButtonSizeVariant.sm,
            onPress: dirty ? () => _save(context) : null,
            child: Text(l10n.shellNavSave),
          ),
        ],
        child: content,
      ),
    );
  }

  bool _isDirty(NavConfig saved, NavConfig draft) {
    final normalizedSaved = saved.copyWith(
      tabs: completeNavConfig(saved, shellTabDefaultOrder),
    );
    final normalizedDraft = draft.copyWith(
      tabs: completeNavConfig(draft, shellTabDefaultOrder),
    );
    return normalizedSaved != normalizedDraft;
  }

  Future<void> _save(BuildContext context) async {
    final resolution = ref.read(navDraftProvider.notifier).commit();
    final violation = resolution.rejection;
    if (violation != null) {
      unawaited(
        Toast.show(
          context,
          _violationMessage(AppLocalizations.of(context)!, violation),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    _leave(context);
  }

  Future<void> _handleCancel(BuildContext context) async {
    final saved = ref.read(navConfigProvider);
    final draft = ref.read(navDraftProvider) ?? saved;
    if (_isDirty(saved, draft)) {
      final l10n = AppLocalizations.of(context)!;
      final confirmed = await showDangerConfirmationDialog(
        context: context,
        title: l10n.shellNavDiscardTitle,
        message: l10n.shellNavDiscardMessage,
        confirmLabel: l10n.shellNavDiscardConfirm,
        cancelLabel: l10n.shellNavContinueEditing,
      );
      if (!confirmed || !context.mounted) return;
    }
    ref.read(navDraftProvider.notifier).discard();
    if (!context.mounted) return;
    _leave(context);
  }

  void _leave(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.home);
      }
    });
  }

  Future<void> _confirmRestoreDefaults(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDangerConfirmationDialog(
      context: context,
      title: l10n.shellNavResetConfirmTitle,
      message: l10n.shellNavResetConfirmMessage,
      confirmLabel: l10n.shellNavResetConfirmAction,
      cancelLabel: l10n.shellNavCancelAction,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(navDraftProvider.notifier).restoreDefaults();
  }

  NavResolution _rename(TabId tabId, String? label) {
    final resolution = ref.read(navDraftProvider.notifier).rename(tabId, label);
    final violation = resolution.rejection;
    if (violation != null && mounted) {
      unawaited(
        Toast.show(
          context,
          _violationMessage(AppLocalizations.of(context)!, violation),
        ),
      );
    }
    return resolution;
  }

  Future<void> _pickIcon(TabId tabId, IconData currentIcon) async {
    final picked = await showAppIconPicker(context, currentIcon: currentIcon);
    if (picked == null || !mounted) return;
    final name = LucideIconBridge.nameOf(picked);
    if (name == null) return;
    final resolution = ref.read(navDraftProvider.notifier).setIcon(tabId, name);
    final violation = resolution.rejection;
    if (violation != null && mounted) {
      unawaited(
        Toast.show(
          context,
          _violationMessage(AppLocalizations.of(context)!, violation),
        ),
      );
    }
  }

  void _changeAppearance(NavAppearance appearance) {
    final resolution = ref
        .read(navDraftProvider.notifier)
        .setAppearance(appearance);
    final violation = resolution.rejection;
    if (violation != null && mounted) {
      unawaited(
        Toast.show(
          context,
          _violationMessage(AppLocalizations.of(context)!, violation),
        ),
      );
    }
  }

  void _reorderItem(
    ResolvedTab tab,
    int oldListIndex,
    int newListIndex,
    int newItemIndex,
  ) {
    final state = ref.read(navDraftProvider);
    if (state?.tabs == null) return;
    final l10n = AppLocalizations.of(context)!;
    final beforeVisible = state!.tabs!.where((t) => t.isVisible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final movingToVisible = newListIndex == 0;
    final wasHidden = !tab.isVisible;

    final resolution = ref
        .read(navDraftProvider.notifier)
        .moveTab(tab.id, toVisible: movingToVisible, toIndex: newItemIndex);
    final violation = resolution.rejection;
    if (violation != null) {
      unawaited(Toast.show(context, _violationMessage(l10n, violation)));
      return;
    }
    if (movingToVisible &&
        wasHidden &&
        beforeVisible.length >= maxVisibleTabs) {
      final displaced = beforeVisible.last;
      unawaited(
        Toast.show(
          context,
          l10n.shellNavOverflowToast(
            displaced.tabId == TabId.assistant
                ? l10n.tabAssistant
                : _tabLabel(ref, displaced.tabId, l10n),
          ),
        ),
      );
    }
  }

  String _tabLabel(WidgetRef ref, TabId id, AppLocalizations l10n) {
    for (final tab in ref.read(navDraftRowsProvider)) {
      if (tab.id == id) return tab.label(l10n);
    }
    return id.value;
  }

  Widget _buildDragLists({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<ResolvedTab> visibleRows,
    required List<ResolvedTab> hiddenRows,
  }) {
    DragAndDropItem itemFor(ResolvedTab row) {
      return DragAndDropItem(
        key: ValueKey<String>('nav-drag-${row.id.value}'),
        child: _NavRowTile(
          key: ValueKey<String>('nav-row-${row.id.value}'),
          row: row,
          l10n: l10n,
          onIconTap: () => unawaited(_pickIcon(row.id, row.icon())),
          onRename: (label) => _rename(row.id, label),
          onMoveUp: () => _moveInSection(row, -1),
          onMoveDown: () => _moveInSection(row, 1),
          onToggleVisible: () => _toggleVisible(row, l10n),
        ),
      );
    }

    Widget header(String title, String count) =>
        _SectionHeader(title: title, trailing: count);

    // `DragAndDropLists` is non-scrollable inside the page scroll view.
    return DragAndDropLists(
      key: const Key('nav-drag-lists'),
      disableScrolling: true,
      removeTopPadding: true,
      itemDivider: const Divider(height: 1),
      itemDecorationWhileDragging: BoxDecoration(
        color: context.theme.colors.card,
        borderRadius: BorderRadius.circular(
          context.theme.style.borderRadius.lg.topLeft.x,
        ),
        boxShadow: [
          BoxShadow(
            color: context.theme.colors.foreground.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      lastItemTargetHeight: 12,
      lastListTargetSize: 0,
      listDivider: const SizedBox(height: Spacing.lg),
      itemDragHandle: DragHandle(
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            SemanticIcons.actionDragHandle,
            color: SemanticColor.neutral.solid(context),
            size: IconSizeTokens.md,
          ),
        ),
      ),
      onItemReorder: (oldItemIndex, oldListIndex, newItemIndex, newListIndex) {
        final list = oldListIndex == 0 ? visibleRows : hiddenRows;
        if (oldItemIndex < 0 || oldItemIndex >= list.length) return;
        _reorderItem(
          list[oldItemIndex],
          oldListIndex,
          newListIndex,
          newItemIndex,
        );
      },
      onListReorder: (_, _) {},
      children: [
        DragAndDropList(
          canDrag: false,
          children: [for (final row in visibleRows) itemFor(row)],
          header: header(
            l10n.shellNavVisibleSection,
            l10n.shellNavVisibleCount(visibleRows.length, maxVisibleTabs),
          ),
          decoration: BoxDecoration(
            border: Border.all(color: SemanticColor.neutral.border(context)),
            borderRadius: BorderRadius.circular(
              context.theme.style.borderRadius.lg.topLeft.x,
            ),
          ),
          lastTarget: const SizedBox(height: 12),
        ),
        DragAndDropList(
          canDrag: false,
          children: [for (final row in hiddenRows) itemFor(row)],
          header: header(l10n.shellNavHiddenSection, '${hiddenRows.length}'),
          decoration: BoxDecoration(
            border: Border.all(color: SemanticColor.neutral.border(context)),
            borderRadius: BorderRadius.circular(
              context.theme.style.borderRadius.lg.topLeft.x,
            ),
          ),
          lastTarget: hiddenRows.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(Spacing.md),
                  child: Text(
                    l10n.shellNavHiddenEmptyHint,
                    style: context.theme.typography.body.xs.copyWith(
                      color: SemanticColor.neutral.solid(context),
                    ),
                  ),
                )
              : null,
        ),
      ],
    );
  }

  void _moveInSection(ResolvedTab row, int delta) {
    final l10n = AppLocalizations.of(context)!;
    final resolution = ref.read(navDraftProvider.notifier).move(row.id, delta);
    final violation = resolution.rejection;
    if (violation != null) {
      unawaited(Toast.show(context, _violationMessage(l10n, violation)));
    }
  }

  void _toggleVisible(ResolvedTab row, AppLocalizations l10n) {
    final state = ref.read(navDraftProvider);
    if (state?.tabs == null) return;
    final visible = state!.tabs!.where((t) => t.isVisible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final hidden = state.tabs!.where((t) => !t.isVisible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final resolution = ref
        .read(navDraftProvider.notifier)
        .moveTab(
          row.id,
          toVisible: !row.isVisible,
          toIndex: row.isVisible ? hidden.length : visible.length,
        );
    final violation = resolution.rejection;
    if (violation != null) {
      unawaited(Toast.show(context, _violationMessage(l10n, violation)));
      return;
    }
    if (!row.isVisible && visible.length >= maxVisibleTabs) {
      final displaced = visible.last;
      unawaited(
        Toast.show(
          context,
          l10n.shellNavOverflowToast(
            displaced.tabId == TabId.assistant
                ? l10n.tabAssistant
                : _tabLabel(ref, displaced.tabId, l10n),
          ),
        ),
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            trailing,
            style: context.theme.typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _HintBanner extends StatelessWidget {
  const _HintBanner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: SemanticColor.info.subtle(context),
        borderRadius: BorderRadius.circular(
          context.theme.style.borderRadius.lg.topLeft.x,
        ),
        border: Border.all(color: SemanticColor.info.border(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            SemanticIcons.assistantEntry,
            size: IconSizeTokens.sm,
            color: SemanticColor.info.solid(context),
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(
              text,
              style: context.theme.typography.body.xs.copyWith(
                color: SemanticColor.info.solid(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavRowTile extends StatefulWidget {
  const _NavRowTile({
    super.key,
    required this.row,
    required this.l10n,
    required this.onIconTap,
    required this.onRename,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onToggleVisible,
  });

  final ResolvedTab row;
  final AppLocalizations l10n;
  final VoidCallback onIconTap;
  final NavResolution Function(String? label) onRename;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onToggleVisible;

  @override
  State<_NavRowTile> createState() => _NavRowTileState();
}

class _NavRowTileState extends State<_NavRowTile> {
  bool _editing = false;
  String? _error;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_editing) {
      _controller.text = widget.row.label(widget.l10n);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() {
      _editing = true;
      _error = null;
      _controller.text = widget.row.label(widget.l10n);
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
  }

  void _commitEditing() {
    if (!_editing) return;
    final raw = _controller.text.trim();
    final value = raw.isEmpty ? null : raw;
    if (value != null) {
      final validation = validateTabLabel(value);
      if (!validation.isAccepted) {
        setState(() {
          _error = switch (validation.errorCode!) {
            TabLabelErrorCode.empty => widget.l10n.shellNavErrorEmpty,
            TabLabelErrorCode.tooLong => widget.l10n.shellNavErrorTooLong(
              maxTabLabelGraphemes,
            ),
            TabLabelErrorCode.forbiddenCharacters =>
              widget.l10n.shellNavErrorForbiddenCharacters,
          };
        });
        return;
      }
    }
    final resolution = widget.onRename(value);
    if (!resolution.isAccepted) {
      setState(() {
        _error = _violationMessage(widget.l10n, resolution.rejection!);
      });
      return;
    }
    setState(() {
      _editing = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final row = widget.row;

    return Semantics(
      container: true,
      label: row.label(l10n),
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.shellNavMoveUp): widget.onMoveUp,
        CustomSemanticsAction(label: l10n.shellNavMoveDown): widget.onMoveDown,
        CustomSemanticsAction(
          label: row.isVisible
              ? l10n.shellNavHideFromNav
              : l10n.shellNavShowInNav,
        ): widget.onToggleVisible,
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsetsDirectional.only(start: Spacing.md, end: 48),
        child: Row(
          children: [
            FTooltip(
              tipBuilder: (context, controller) =>
                  Text(l10n.shellNavChangeIcon),
              child: FButton.icon(
                key: ValueKey<String>('nav-icon-${row.id.value}'),
                variant: FButtonVariant.ghost,
                size: FButtonSizeVariant.sm,
                onPress: widget.onIconTap,
                semanticsLabel: l10n.shellNavChangeIcon,
                child: Icon(row.icon(), color: context.theme.colors.foreground),
              ),
            ),
            const SizedBox(width: Spacing.xs),
            Expanded(
              child: _editing
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FTextField(
                          key: ValueKey<String>(
                            'nav-name-field-${row.id.value}',
                          ),
                          control: FTextFieldControl.managed(
                            controller: _controller,
                          ),
                          autofocus: true,
                          hint: l10n.shellNavLabelHint,
                          onEditingComplete: _commitEditing,
                          onTapOutside: (_) => _commitEditing(),
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: Spacing.xs),
                            child: Text(
                              _error!,
                              style: context.theme.typography.body.xs.copyWith(
                                color: SemanticColor.destructive.solid(context),
                              ),
                            ),
                          ),
                      ],
                    )
                  : Semantics(
                      button: true,
                      label: l10n.shellNavEditName,
                      child: FTappable(
                        key: ValueKey<String>('nav-name-${row.id.value}'),
                        onPress: _startEditing,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: Spacing.sm,
                              ),
                              child: Text(
                                row.label(l10n),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.theme.typography.body.sm
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            if (_editing)
              FButton.icon(
                key: ValueKey<String>('nav-name-save-${row.id.value}'),
                variant: FButtonVariant.ghost,
                size: FButtonSizeVariant.sm,
                onPress: _commitEditing,
                semanticsLabel: l10n.shellNavSave,
                child: const Icon(SemanticIcons.statusDone),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection({required this.appearance, required this.onChanged});

  final NavAppearance appearance;
  final ValueChanged<NavAppearance> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;

    String presetLabel(NavGlassPreset preset) => switch (preset) {
      NavGlassPreset.frosted => l10n.shellNavGlassPresetFrosted,
      NavGlassPreset.clear => l10n.shellNavGlassPresetClear,
      NavGlassPreset.soft => l10n.shellNavGlassPresetSoft,
      NavGlassPreset.custom => l10n.shellNavGlassPresetCustom,
    };

    Widget sliderTile({
      required Key key,
      required String label,
      required String valueText,
      required double value,
      required ValueChanged<double> onChanged,
      String? hint,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  valueText,
                  style: theme.typography.body.sm.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
              ],
            ),
            if (hint != null)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: Text(
                  hint,
                  style: theme.typography.body.xs.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
              ),
            const SizedBox(height: Spacing.sm),
            FSlider(
              key: key,
              control: FSliderControl.liftedContinuous(
                value: FSliderValue(max: value.clamp(0.0, 1.0)),
                onChange: (next) => onChanged(next.max.clamp(0.0, 1.0)),
              ),
            ),
          ],
        ),
      );
    }

    final blurValue =
        ((appearance.blurSigma - navGlassBlurMin) /
                (navGlassBlurMax - navGlassBlurMin))
            .clamp(0.0, 1.0);
    final fillValue =
        ((appearance.fillOpacity - navGlassFillMin) /
                (navGlassFillMax - navGlassFillMin))
            .clamp(0.0, 1.0);
    final borderValue =
        ((appearance.borderOpacity - navGlassBorderMin) /
                (navGlassBorderMax - navGlassBorderMin))
            .clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FTileGroup(
          physics: const NeverScrollableScrollPhysics(),
          divider: FItemDivider.full,
          children: [
            FTile(
              title: Text(l10n.shellNavGlassTitle),
              subtitle: Text(l10n.shellNavGlassSubtitle),
              suffix: FSwitch(
                key: const Key('nav-glass-switch'),
                value: appearance.glassEnabled,
                onChange: (enabled) =>
                    onChanged(appearance.copyWith(glassEnabled: enabled)),
              ),
            ),
          ],
        ),
        if (appearance.glassEnabled) ...[
          const SizedBox(height: Spacing.lg),
          SectionLabel(label: l10n.shellNavGlassPresets),
          SizedBox(height: context.titleContentGap),
          FTileGroup(
            physics: const NeverScrollableScrollPhysics(),
            divider: FItemDivider.full,
            children: [
              for (final preset in const [
                NavGlassPreset.frosted,
                NavGlassPreset.clear,
                NavGlassPreset.soft,
              ])
                FTile(
                  key: ValueKey<String>('nav-glass-preset-${preset.name}'),
                  title: Text(presetLabel(preset)),
                  onPress: () => onChanged(appearance.applyPreset(preset)),
                  suffix: preset == appearance.preset
                      ? Icon(
                          SemanticIcons.statusDone,
                          color: SemanticColor.primary.solid(context),
                          size: IconSizeTokens.sm,
                        )
                      : null,
                ),
              if (appearance.preset == NavGlassPreset.custom)
                FTile(
                  key: const Key('nav-glass-preset-custom'),
                  title: Text(l10n.shellNavGlassPresetCustom),
                  suffix: Icon(
                    SemanticIcons.statusDone,
                    color: SemanticColor.primary.solid(context),
                    size: IconSizeTokens.sm,
                  ),
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          FCard(
            child: Column(
              children: [
                sliderTile(
                  key: const Key('nav-glass-blur'),
                  label: l10n.shellNavGlassBlurLabel,
                  valueText: '${appearance.blurSigma.round()}',
                  hint: l10n.shellNavGlassBlurHint,
                  value: blurValue,
                  onChanged: (value) {
                    final next =
                        navGlassBlurMin +
                        value * (navGlassBlurMax - navGlassBlurMin);
                    onChanged(
                      appearance
                          .copyWith(blurSigma: next.roundToDouble())
                          .resolvePresetFromValues(),
                    );
                  },
                ),
                sliderTile(
                  key: const Key('nav-glass-fill'),
                  label: l10n.shellNavGlassFillLabel,
                  valueText: '${(appearance.fillOpacity * 100).round()}%',
                  value: fillValue,
                  onChanged: (value) {
                    final next =
                        navGlassFillMin +
                        value * (navGlassFillMax - navGlassFillMin);
                    onChanged(
                      appearance
                          .copyWith(
                            fillOpacity: (next * 100).roundToDouble() / 100,
                          )
                          .resolvePresetFromValues(),
                    );
                  },
                ),
                sliderTile(
                  key: const Key('nav-glass-border'),
                  label: l10n.shellNavGlassBorderLabel,
                  valueText: '${(appearance.borderOpacity * 100).round()}%',
                  value: borderValue,
                  onChanged: (value) {
                    final next =
                        navGlassBorderMin +
                        value * (navGlassBorderMax - navGlassBorderMin);
                    onChanged(
                      appearance
                          .copyWith(
                            borderOpacity: (next * 100).roundToDouble() / 100,
                          )
                          .resolvePresetFromValues(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

String _violationMessage(AppLocalizations l10n, NavRuleViolation violation) {
  return switch (violation) {
    NavRuleViolation.tooFewVisible => l10n.shellNavErrorTooFewVisible(
      minVisibleTabs,
    ),
    NavRuleViolation.tooManyVisible => l10n.shellNavErrorTooFewVisible(
      maxVisibleTabs,
    ),
    NavRuleViolation.invalidAppearance => l10n.shellNavErrorForbiddenCharacters,
    NavRuleViolation.invalidLabel => l10n.shellNavErrorTooLong(
      maxTabLabelGraphemes,
    ),
    NavRuleViolation.unknownIcon => l10n.shellNavErrorForbiddenCharacters,
    NavRuleViolation.unknownTabId ||
    NavRuleViolation.duplicateTabId => l10n.shellNavErrorForbiddenCharacters,
  };
}

double _pageVerticalPadding(BuildContext context) {
  return MediaQuery.sizeOf(context).width < Breakpoints.mobile
      ? Spacing.xl2
      : Spacing.xl3;
}
