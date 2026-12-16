import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/models/application/use_cases/model_selection.dart';
import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/features/models/presentation/providers/models.dart';
import 'package:luminous/features/models/presentation/widgets/model_labels.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ModelsAddPage extends ConsumerStatefulWidget {
  const ModelsAddPage({super.key});

  @override
  ConsumerState<ModelsAddPage> createState() => _ModelsAddPageState();
}

class _ModelsAddPageState extends ConsumerState<ModelsAddPage> {
  int _mode = 0;
  bool _loadingCatalog = true;
  bool _saving = false;
  bool _discovering = false;
  String? _catalogError;
  String _catalogQuery = '';
  List<ModelCatalogTemplateSummary> _catalog = const [];
  ModelCatalogTemplate? _template;
  bool _loadingTemplate = false;
  bool _showBuiltInApiKey = false;
  bool _showCustomApiKey = false;
  Timer? _searchDebounce;

  final Set<String> _selectedTemplateModels = <String>{};
  final TextEditingController _catalogSearchController =
      TextEditingController();
  final TextEditingController _builtInName = TextEditingController();
  final TextEditingController _builtInBaseUrl = TextEditingController();
  final TextEditingController _builtInApiKey = TextEditingController();

  final TextEditingController _customName = TextEditingController();
  final TextEditingController _customBaseUrl = TextEditingController();
  final TextEditingController _customApiKey = TextEditingController();
  final TextEditingController _modelId = TextEditingController();
  final TextEditingController _modelName = TextEditingController();
  String _customProtocol = 'openai-completions';
  final List<({String id, String? name})> _customModels =
      <({String id, String? name})>[];
  List<DiscoveredModel> _discovered = const [];
  String? _discoveryMessage;
  String? _formError;

  @override
  void initState() {
    super.initState();
    for (final controller in <TextEditingController>[
      _builtInName,
      _builtInBaseUrl,
      _builtInApiKey,
      _customName,
      _customBaseUrl,
      _customApiKey,
      _modelId,
      _modelName,
    ]) {
      controller.addListener(_onFieldChanged);
    }
    unawaited(Future<void>.microtask(_loadCatalog));
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  bool get _canSave {
    if (_saving) return false;
    if (_mode == 0) {
      final template = _template;
      if (template == null) return false;
      return template.summary.authMethods.contains('api_key') &&
          _builtInName.text.trim().isNotEmpty &&
          _builtInApiKey.text.trim().isNotEmpty &&
          _selectedTemplateModels.isNotEmpty;
    }
    return _customName.text.trim().isNotEmpty &&
        _customBaseUrl.text.trim().isNotEmpty &&
        _customModels.isNotEmpty;
  }

  void _saveCurrent() {
    final l10n = AppLocalizations.of(context)!;
    if (_mode == 0) {
      final template = _template;
      if (template != null) unawaited(_saveBuiltIn(template));
    } else {
      unawaited(_saveCustom(l10n));
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _catalogSearchController.dispose();
    _builtInName.dispose();
    _builtInBaseUrl.dispose();
    _builtInApiKey.dispose();
    _customName.dispose();
    _customBaseUrl.dispose();
    _customApiKey.dispose();
    _modelId.dispose();
    _modelName.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    setState(() {
      _loadingCatalog = true;
      _catalogError = null;
    });
    try {
      final page = await ref
          .read(modelsControllerProvider.notifier)
          .loadCatalog(query: _catalogQuery.isEmpty ? null : _catalogQuery);
      if (!mounted) return;
      setState(() {
        _catalog = page.items;
        _loadingCatalog = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _catalogError = modelsErrorMessage(error);
        _loadingCatalog = false;
      });
    }
  }

  Future<void> _selectTemplate(ModelCatalogTemplateSummary summary) async {
    setState(() {
      _loadingTemplate = true;
      _formError = null;
    });
    try {
      final detail = await ref
          .read(modelsControllerProvider.notifier)
          .loadCatalogTemplate(summary.key);
      if (!mounted) return;
      setState(() {
        _template = detail;
        _builtInName.text = detail.summary.name;
        _builtInBaseUrl.text = detail.summary.defaultBaseUrl ?? '';
        _builtInApiKey.clear();
        _selectedTemplateModels
          ..clear()
          ..addAll(detail.models.take(1).map((model) => model.id));
        _loadingTemplate = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _formError = modelsErrorMessage(error);
        _loadingTemplate = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PageScaffold(
      title: l10n.modelsAddTitle,
      actions: [
        FButton(
          key: const Key('models-add-save'),
          mainAxisSize: MainAxisSize.min,
          variant: FButtonVariant.ghost,
          onPress: _canSave ? _saveCurrent : null,
          child: Text(
            _saving ? l10n.modelsAddSavingAction : l10n.modelsAddSaveAction,
          ),
        ),
      ],
      child: SingleChildScrollView(
        child: ResponsiveContentFrame(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: settingsPageVerticalPadding(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FTabs(
                  key: const Key('models-add-mode-tabs'),
                  control: FTabControl.lifted(
                    index: _mode,
                    onChange: (index) => setState(() => _mode = index),
                    motion: const FTabMotion(),
                  ),
                  children: [
                    FTabEntry(
                      label: Text(l10n.modelsAddModeBuiltIn),
                      child: Padding(
                        padding: const EdgeInsets.only(top: Spacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.modelsAddModeBuiltInDescription,
                              style: context.theme.typography.body.sm.copyWith(
                                color: SemanticColor.neutral.solid(context),
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            ..._buildBuiltIn(context, l10n),
                          ],
                        ),
                      ),
                    ),
                    FTabEntry(
                      label: Text(l10n.modelsAddModeCustom),
                      child: Padding(
                        padding: const EdgeInsets.only(top: Spacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.modelsAddModeCustomDescription,
                              style: context.theme.typography.body.sm.copyWith(
                                color: SemanticColor.neutral.solid(context),
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            ..._buildCustom(context, l10n),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_formError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.sm),
                    child: Text(
                      _formError!,
                      style: context.theme.typography.body.xs.copyWith(
                        color: SemanticColor.destructive.solid(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBuiltIn(BuildContext context, AppLocalizations l10n) {
    if (_template != null) {
      return _buildTemplateForm(context, l10n, _template!);
    }
    return [
      FTextField(
        key: const Key('models-catalog-search'),
        control: FTextFieldControl.managed(
          controller: _catalogSearchController,
          onChange: (value) {
            _searchDebounce?.cancel();
            _searchDebounce = Timer(const Duration(milliseconds: 250), () {
              final next = value.text.trim();
              if (next == _catalogQuery) return;
              _catalogQuery = next;
              unawaited(_loadCatalog());
            });
          },
        ),
        hint: l10n.modelsAddSearchHint,
        textInputAction: TextInputAction.search,
        autocorrect: false,
        clearable: (value) => value.text.isNotEmpty,
        prefixBuilder: (context, style, variants) =>
            FTextField.prefixIconBuilder(
              context,
              style,
              variants,
              Icon(
                SemanticIcons.actionSearch,
                color: SemanticColor.neutral.solid(context),
              ),
            ),
        onSubmit: (value) {
          _searchDebounce?.cancel();
          _catalogQuery = value.trim();
          unawaited(_loadCatalog());
        },
      ),
      const SizedBox(height: Spacing.lg),
      if (_loadingCatalog || _loadingTemplate)
        IgnorePointer(
          child: InlineSkeleton(
            children: <Widget>[
              for (var i = 0; i < 3; i++)
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: context.theme.colors.background,
                    borderRadius: BorderRadius.circular(
                      context.theme.style.borderRadius.lg.topLeft.x,
                    ),
                  ),
                ),
            ],
          ),
        )
      else if (_catalogError != null)
        StateMessageView(
          title: l10n.modelsAddNoCatalogTitle,
          description: _catalogError!,
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () => unawaited(_loadCatalog()),
        )
      else if (_catalog.isEmpty)
        StateMessageView(
          title: l10n.modelsAddNoCatalogTitle,
          description: l10n.modelsAddNoCatalogDescription,
          icon: SemanticIcons.assistantKnowledge,
        )
      else
        FTileGroup(
          style: settingsTileGroup(context.theme),
          children: [
            for (final item in _catalog)
              FTile(
                key: Key('models-catalog-${item.key}'),
                title: Text(item.name),
                subtitle: Text(
                  [
                    if (item.defaultBaseUrl != null) item.defaultBaseUrl!,
                    l10n.modelsModelCountLabel(item.modelCount),
                    if (item.supportsOAuth) item.oauthName!,
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onPress: () => unawaited(_selectTemplate(item)),
              ),
          ],
        ),
    ];
  }

  List<Widget> _buildTemplateForm(
    BuildContext context,
    AppLocalizations l10n,
    ModelCatalogTemplate template,
  ) {
    final supportsApiKey = template.summary.authMethods.contains('api_key');
    final supportsOAuth = template.summary.authMethods.contains('oauth');
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              template.summary.name,
              style: context.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          FButton(
            variant: FButtonVariant.ghost,
            mainAxisSize: MainAxisSize.min,
            onPress: () => setState(() => _template = null),
            child: Text(l10n.modelsAddChangeTemplateAction),
          ),
        ],
      ),
      const SizedBox(height: Spacing.md),
      SectionLabel(label: l10n.modelsAddConnectionSection),
      const SizedBox(height: Spacing.xs),
      FTextField(
        key: const Key('models-template-name'),
        control: FTextFieldControl.managed(controller: _builtInName),
        label: Text(l10n.modelsAddDisplayNameLabel),
      ),
      const SizedBox(height: Spacing.sm),
      FTextField(
        key: const Key('models-template-base-url'),
        control: FTextFieldControl.managed(controller: _builtInBaseUrl),
        label: Text(l10n.modelsAddBaseUrlLabel),
      ),
      const SizedBox(height: Spacing.sm),
      if (supportsApiKey) ...[
        FTextField(
          key: const Key('models-template-api-key'),
          control: FTextFieldControl.managed(controller: _builtInApiKey),
          label: Text(l10n.modelsAddApiKeyLabel),
          obscureText: !_showBuiltInApiKey,
          autocorrect: false,
          enableSuggestions: false,
          description: Text(l10n.modelsAddApiKeyHint),
          suffixBuilder: (context, style, variants) => Padding(
            padding: style.obscureButtonPadding,
            child: FButton.icon(
              style: style.obscureButtonStyle,
              semanticsLabel: _showBuiltInApiKey
                  ? l10n.modelsSecretHideAction
                  : l10n.modelsSecretRevealAction,
              onPress: () =>
                  setState(() => _showBuiltInApiKey = !_showBuiltInApiKey),
              child: Icon(
                _showBuiltInApiKey
                    ? SemanticIcons.actionHideSecret
                    : SemanticIcons.actionRevealSecret,
              ),
            ),
          ),
        ),
      ] else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
          child: Text(
            supportsOAuth
                ? l10n.modelsAddOAuthUnavailable
                : l10n.modelsAddCloudUnavailable,
            style: context.theme.typography.body.xs.copyWith(
              color: SemanticColor.warning.solid(context),
            ),
          ),
        ),
      const SizedBox(height: Spacing.md),
      SectionLabel(label: l10n.modelsAddTemplateModelsLabel),
      const SizedBox(height: Spacing.xs),
      Wrap(
        spacing: Spacing.xs,
        runSpacing: Spacing.xs,
        children: [
          for (final model in template.models)
            FButton(
              key: Key('models-template-model-${model.id}'),
              mainAxisSize: MainAxisSize.min,
              variant: _selectedTemplateModels.contains(model.id)
                  ? FButtonVariant.primary
                  : FButtonVariant.outline,
              selected: _selectedTemplateModels.contains(model.id),
              prefix: _selectedTemplateModels.contains(model.id)
                  ? const Icon(FLucideIcons.check, size: 14)
                  : null,
              onPress: () => setState(() {
                if (!_selectedTemplateModels.add(model.id)) {
                  _selectedTemplateModels.remove(model.id);
                }
              }),
              child: Text(model.name),
            ),
        ],
      ),
    ];
  }

  Future<void> _saveBuiltIn(ModelCatalogTemplate template) async {
    final l10n = AppLocalizations.of(context)!;
    final draft = ModelProviderDraft(
      templateKey: template.summary.key,
      displayName: _builtInName.text.trim(),
      baseUrl: _builtInBaseUrl.text.trim().isEmpty
          ? null
          : _builtInBaseUrl.text.trim(),
      templateModelIds: _selectedTemplateModels.toList(growable: false),
      connection: ModelConnectionDraft(
        authMethod: 'api_key',
        apiKey: _builtInApiKey.text.trim(),
      ),
    );
    await _saveDraft(draft);
    if (!mounted) return;
    final key = validateProviderDraft(draft);
    if (key != null) {
      setState(() => _formError = validationErrorLabel(l10n, key));
      return;
    }
    if (draft.templateModelIds.isEmpty) {
      setState(() => _formError = l10n.modelsAddNoModelsError);
      return;
    }
  }

  List<Widget> _buildCustom(BuildContext context, AppLocalizations l10n) {
    return [
      SectionLabel(label: l10n.modelsAddConnectionSection),
      const SizedBox(height: Spacing.xs),
      FTextField(
        key: const Key('models-custom-name'),
        control: FTextFieldControl.managed(controller: _customName),
        label: Text(l10n.modelsAddDisplayNameLabel),
      ),
      const SizedBox(height: Spacing.sm),
      FSelect<String>.rich(
        key: const Key('models-custom-protocol'),
        label: Text(l10n.modelsAddProtocolLabel),
        format: (value) => modelProtocolLabel(value),
        control: FSelectControl.lifted(
          value: _customProtocol,
          onChange: (value) {
            if (value != null) setState(() => _customProtocol = value);
          },
        ),
        children: [
          for (final protocol in modelProtocols)
            FSelectItem.item(
              title: Text(modelProtocolLabel(protocol)),
              value: protocol,
            ),
        ],
      ),
      const SizedBox(height: Spacing.sm),
      FTextField(
        key: const Key('models-custom-base-url'),
        control: FTextFieldControl.managed(controller: _customBaseUrl),
        label: Text(l10n.modelsAddBaseUrlLabel),
      ),
      const SizedBox(height: Spacing.sm),
      FTextField(
        key: const Key('models-custom-api-key'),
        control: FTextFieldControl.managed(controller: _customApiKey),
        label: Text(l10n.modelsAddApiKeyLabel),
        obscureText: !_showCustomApiKey,
        autocorrect: false,
        enableSuggestions: false,
        description: Text(l10n.modelsAddApiKeyHint),
        suffixBuilder: (context, style, variants) => Padding(
          padding: style.obscureButtonPadding,
          child: FButton.icon(
            style: style.obscureButtonStyle,
            semanticsLabel: _showCustomApiKey
                ? l10n.modelsSecretHideAction
                : l10n.modelsSecretRevealAction,
            onPress: () =>
                setState(() => _showCustomApiKey = !_showCustomApiKey),
            child: Icon(
              _showCustomApiKey
                  ? SemanticIcons.actionHideSecret
                  : SemanticIcons.actionRevealSecret,
            ),
          ),
        ),
      ),
      const SizedBox(height: Spacing.md),
      SectionLabel(label: l10n.modelsAddTemplateModelsLabel),
      const SizedBox(height: Spacing.xs),
      Row(
        children: [
          Expanded(
            child: FTextField(
              key: const Key('models-custom-model-id'),
              control: FTextFieldControl.managed(controller: _modelId),
              label: Text(l10n.modelsAddManualModelLabel),
            ),
          ),
          const SizedBox(width: Spacing.sm),
          FButton(
            key: const Key('models-custom-discover'),
            mainAxisSize: MainAxisSize.min,
            variant: FButtonVariant.outline,
            onPress: _discovering ? null : () => unawaited(_discover(l10n)),
            child: Text(l10n.modelsAddDiscoverAction),
          ),
        ],
      ),
      if (_discoveryMessage != null) ...[
        const SizedBox(height: Spacing.xs),
        Text(
          _discoveryMessage!,
          style: context.theme.typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
      ],
      if (_discovered.isNotEmpty) ...[
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.xs,
          runSpacing: Spacing.xs,
          children: [
            for (final item in _discovered)
              FButton(
                mainAxisSize: MainAxisSize.min,
                variant: FButtonVariant.outline,
                onPress: () => setState(() {
                  if (!_customModels.any((model) => model.id == item.id)) {
                    _customModels.add((id: item.id, name: item.displayName));
                  }
                }),
                child: Text(item.displayName ?? item.id),
              ),
          ],
        ),
      ],
      const SizedBox(height: Spacing.sm),
      FTextField(
        key: const Key('models-custom-model-name'),
        control: FTextFieldControl.managed(controller: _modelName),
        label: Text(l10n.modelsAddManualModelDisplayLabel),
      ),
      const SizedBox(height: Spacing.xs),
      Align(
        alignment: Alignment.centerLeft,
        child: FButton(
          key: const Key('models-custom-add-model'),
          mainAxisSize: MainAxisSize.min,
          variant: FButtonVariant.outline,
          onPress: () {
            final id = _modelId.text.trim();
            if (id.isEmpty) return;
            setState(() {
              if (!_customModels.any((model) => model.id == id)) {
                final name = _modelName.text.trim();
                _customModels.add((id: id, name: name.isEmpty ? null : name));
              }
              _modelId.clear();
              _modelName.clear();
            });
          },
          child: Text(l10n.modelsAddAddModelAction),
        ),
      ),
      if (_customModels.isNotEmpty) ...[
        const SizedBox(height: Spacing.sm),
        SectionLabel(label: l10n.modelsAddTemplateModelsLabel),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.xs,
          runSpacing: Spacing.xs,
          children: [
            for (final model in _customModels)
              FButton(
                mainAxisSize: MainAxisSize.min,
                variant: FButtonVariant.outline,
                semanticsLabel: l10n.modelsAddRemoveModel,
                prefix: const Icon(FLucideIcons.x, size: 14),
                onPress: () => setState(() => _customModels.remove(model)),
                child: Text(model.name ?? model.id),
              ),
          ],
        ),
      ],
    ];
  }

  Future<void> _discover(AppLocalizations l10n) async {
    final baseUrl = _customBaseUrl.text.trim();
    if (baseUrl.isEmpty) {
      setState(() => _formError = l10n.modelsErrorBaseUrlRequired);
      return;
    }
    setState(() {
      _discovering = true;
      _discoveryMessage = null;
      _formError = null;
    });
    try {
      final result = await ref
          .read(modelsControllerProvider.notifier)
          .discoverModels(
            ModelDiscoveryDraft(
              baseUrl: baseUrl,
              protocol: _customProtocol,
              apiKey: _customApiKey.text.trim().isEmpty
                  ? null
                  : _customApiKey.text.trim(),
            ),
          );
      if (!mounted) return;
      setState(() {
        _discovering = false;
        if (!result.supported) {
          _discoveryMessage = l10n.modelsAddDiscoveryUnsupported;
          _discovered = const [];
        } else if (!result.ok) {
          _discoveryMessage = l10n.modelsProviderTestFailed(
            modelProbeFailureLabel(l10n, result.classification),
          );
          _discovered = const [];
        } else if (result.items.isEmpty) {
          _discoveryMessage = l10n.modelsAddDiscoveryEmpty;
          _discovered = const [];
        } else {
          _discovered = result.items;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _discovering = false;
        _discoveryMessage = userMessageFromError(
          error,
          fallback: l10n.modelsEmptyDescription,
          l10n: l10n,
        );
      });
    }
  }

  Future<void> _saveCustom(AppLocalizations l10n) async {
    final apiKey = _customApiKey.text.trim();
    final draft = ModelProviderDraft(
      displayName: _customName.text.trim(),
      protocol: _customProtocol,
      baseUrl: _customBaseUrl.text.trim(),
      templateModelIds: _customModels
          .map((model) => model.id)
          .toList(growable: false),
      connection: ModelConnectionDraft(
        authMethod: apiKey.isEmpty ? 'none' : 'api_key',
        apiKey: apiKey.isEmpty ? null : apiKey,
      ),
    );
    final validation = validateProviderDraft(draft);
    if (validation != null) {
      setState(() => _formError = validationErrorLabel(l10n, validation));
      return;
    }
    if (_customModels.isEmpty) {
      setState(() => _formError = l10n.modelsAddNoModelsError);
      return;
    }
    await _saveDraft(draft);
  }

  Future<void> _saveDraft(ModelProviderDraft draft) async {
    final l10n = AppLocalizations.of(context)!;
    final validation = validateProviderDraft(draft);
    if (validation != null) {
      setState(() => _formError = validationErrorLabel(l10n, validation));
      return;
    }
    if (draft.templateModelIds.isEmpty) {
      setState(() => _formError = l10n.modelsAddNoModelsError);
      return;
    }
    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      final provider = await ref
          .read(modelsControllerProvider.notifier)
          .createProvider(draft);
      // Custom models with display names are added through `/configured` so
      // the server prefills capabilities via the provider catalog path.
      if (draft.templateKey == null) {
        for (final model in _customModels) {
          await ref
              .read(modelsControllerProvider.notifier)
              .createModel(
                ModelDraft(
                  providerId: provider.id,
                  wireModelId: model.id,
                  displayName: model.name ?? model.id,
                  protocol: _customProtocol,
                ),
              );
        }
      }
      if (!mounted) return;
      await Toast.show(context, l10n.modelsAddSaved);
      if (!mounted) return;
      if (context.canPop()) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _formError = userMessageFromError(
          error,
          fallback: l10n.modelsEmptyDescription,
          l10n: l10n,
        );
      });
    }
  }
}
