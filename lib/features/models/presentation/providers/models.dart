import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/features/models/presentation/providers/data_access.dart';
import 'package:luminous/shared/domain/failure.dart';

class ModelsState {
  const ModelsState({
    required this.providers,
    required this.models,
    required this.selection,
  });

  static const empty = ModelsState(
    providers: <AssistantModelProvider>[],
    models: <AssistantModel>[],
    selection: AssistantModelSelection.deploymentDefault,
  );

  final List<AssistantModelProvider> providers;
  final List<AssistantModel> models;
  final AssistantModelSelection selection;

  ModelsState copyWith({
    List<AssistantModelProvider>? providers,
    List<AssistantModel>? models,
    AssistantModelSelection? selection,
  }) {
    return ModelsState(
      providers: providers ?? this.providers,
      models: models ?? this.models,
      selection: selection ?? this.selection,
    );
  }

  List<AssistantModel> modelsFor(String providerId) => models
      .where((model) => model.providerId == providerId)
      .toList(growable: false);

  AssistantModelProvider? providerFor(String id) {
    for (final provider in providers) {
      if (provider.id == id) return provider;
    }
    return null;
  }

  AssistantModel? modelFor(String? id) {
    if (id == null) return null;
    for (final model in models) {
      if (model.id == id) return model;
    }
    return null;
  }
}

class ModelsController extends AsyncNotifier<ModelsState> {
  @override
  Future<ModelsState> build() async {
    final session = ref.watch(authSessionProvider);
    if (!session.canAccessProtectedData) return ModelsState.empty;
    return _fetchAll();
  }

  Future<ModelsState> _fetchAll() async {
    final repo = ref.read(assistantModelsRepositoryProvider);
    final providers = <AssistantModelProvider>[];
    String? providerCursor;
    for (var page = 0; page < 20; page += 1) {
      final result = await repo.listProviders(cursor: providerCursor).run();
      final value = result.fold((failure) => throw failure, (page) => page);
      providers.addAll(value.items);
      providerCursor = value.nextCursor;
      if (providerCursor == null) break;
    }
    final models = <AssistantModel>[];
    String? modelCursor;
    for (var page = 0; page < 20; page += 1) {
      final result = await repo.listConfiguredModels(cursor: modelCursor).run();
      final value = result.fold((failure) => throw failure, (page) => page);
      models.addAll(value.items);
      modelCursor = value.nextCursor;
      if (modelCursor == null) break;
    }
    final selection = (await repo.getSelection().run()).fold(
      (failure) => throw failure,
      (value) => value,
    );
    return ModelsState(
      providers: List.unmodifiable(providers),
      models: List.unmodifiable(models),
      selection: selection,
    );
  }

  Future<void> reload() async {
    final previous = state.value;
    try {
      final next = await _fetchAll();
      state = AsyncData(next);
    } catch (error, stackTrace) {
      if (previous == null) {
        state = AsyncError(error, stackTrace);
      } else {
        state = AsyncError(error, stackTrace);
      }
    }
  }

  Future<ModelCatalogPage> loadCatalog({String? query, String? cursor}) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .listCatalog(query: query, cursor: cursor)
        .run();
    return result.fold((failure) => throw failure, (value) => value);
  }

  Future<ModelCatalogTemplate> loadCatalogTemplate(String key) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .getCatalogTemplate(key)
        .run();
    return result.fold((failure) => throw failure, (value) => value);
  }

  Future<void> select({
    required String? modelId,
    required String? reasoningEffort,
  }) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .putSelection(modelId: modelId, reasoningEffort: reasoningEffort)
        .run();
    final selection = result.fold((failure) => throw failure, (value) => value);
    final current = state.value ?? ModelsState.empty;
    state = AsyncData(current.copyWith(selection: selection));
  }

  Future<AssistantModelProvider> createProvider(
    ModelProviderDraft draft,
  ) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .createProvider(draft)
        .run();
    final provider = result.fold((failure) => throw failure, (value) => value);
    await reload();
    return provider;
  }

  Future<void> deleteProvider(String id) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .deleteProvider(id)
        .run();
    result.fold((failure) => throw failure, (_) {});
    await reload();
  }

  Future<void> createConnection(
    String providerId,
    ModelConnectionDraft draft,
  ) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .createConnection(providerId, draft)
        .run();
    result.fold((failure) => throw failure, (_) {});
    await reload();
  }

  Future<void> deleteConnection(String id) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .deleteConnection(id)
        .run();
    result.fold((failure) => throw failure, (_) {});
    await reload();
  }

  Future<AssistantModel> createModel(ModelDraft draft) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .createConfiguredModel(draft)
        .run();
    final model = result.fold((failure) => throw failure, (value) => value);
    await reload();
    return model;
  }

  Future<void> deleteModel(String id) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .deleteConfiguredModel(id)
        .run();
    result.fold((failure) => throw failure, (_) {});
    await reload();
  }

  Future<AssistantModel> addManualModel({
    required String providerId,
    required String wireModelId,
    required String displayName,
    required String protocol,
  }) {
    return createModel(
      ModelDraft(
        providerId: providerId,
        wireModelId: wireModelId,
        displayName: displayName,
        protocol: protocol,
      ),
    );
  }

  Future<ModelProviderTestResult> testProvider(String id) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .testProvider(id)
        .run();
    return result.fold((failure) => throw failure, (value) => value);
  }

  Future<AssistantModelTestResult> testModel(String id) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .testConfiguredModel(id)
        .run();
    return result.fold((failure) => throw failure, (value) => value);
  }

  Future<ModelDiscoveryResult> discoverModels(ModelDiscoveryDraft draft) async {
    final result = await ref
        .read(assistantModelsRepositoryProvider)
        .discoverModels(draft)
        .run();
    return result.fold((failure) => throw failure, (value) => value);
  }
}

final modelsControllerProvider =
    AsyncNotifierProvider<ModelsController, ModelsState>(ModelsController.new);

/// Human-readable error message fallback for repository failures.
String modelsErrorMessage(Object error) {
  if (error is LucentFailure) return error.message;
  return error.toString();
}
