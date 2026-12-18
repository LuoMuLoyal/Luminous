import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/settings/domain/repositories/assistant_memory.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'assistant_memory.g.dart';

@riverpod
AssistantMemoryRepository assistantMemoryRepository(Ref ref) {
  return LucentAssistantMemoryRepository(
    api: ref.watch(lucentClientProvider).assistant,
  );
}

/// Lucent-backed implementation of [AssistantMemoryRepository].
///
/// Uses the generated `AssistantApi.clearMemory` client — no hand-written Dio
/// path — and maps every recoverable failure through [LucentErrorMapper].
class LucentAssistantMemoryRepository implements AssistantMemoryRepository {
  LucentAssistantMemoryRepository({required this.api});

  final lucent.AssistantApi api;

  @override
  TaskEither<LucentFailure, int> clearMemory() {
    return TaskEither.tryCatch(() async {
      final response = await api.clearMemory();
      final data = response.data;
      if (data == null) {
        throw StateError('clearMemory response was empty.');
      }
      return data.cleared.toInt();
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }
}
