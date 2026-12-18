import 'package:fpdart/fpdart.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Erases the user's saved cross-conversation assistant memories.
///
/// Memory is stored server-side at user scope, so this is the only
/// memory-deletion operation the settings page needs.
abstract interface class AssistantMemoryRepository {
  /// Clears all saved memories and returns how many rows the server reports
  /// deleted (the Mem0 bulk erase may report 0 because it cannot count).
  TaskEither<LucentFailure, int> clearMemory();
}
