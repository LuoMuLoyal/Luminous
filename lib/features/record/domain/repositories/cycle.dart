import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Domain boundary for Lucent cycle events (`/api/v1/cycle`).
abstract interface class CycleRepository {
  TaskEither<LucentFailure, CycleListData> listCycle({
    required DateTime from,
    required DateTime to,
    int? limit,
  });

  TaskEither<LucentFailure, CycleEntry> createCycle(CreateCycleInput input);

  TaskEither<LucentFailure, CycleEntry> getCycle(String id);

  TaskEither<LucentFailure, CycleEntry> updateCycle(
    String id,
    UpdateCycleInput input,
  );

  TaskEither<LucentFailure, void> deleteCycle(String id);
}
