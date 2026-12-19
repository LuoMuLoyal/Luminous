import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Domain boundary for Lucent medicine stock/taper/history (`/api/v1/meds`).
abstract interface class MedsRepository {
  TaskEither<LucentFailure, MedStockListData> listStock();

  TaskEither<LucentFailure, MedStockItem> saveStock(
    String medId,
    SaveStockInput input,
  );

  TaskEither<LucentFailure, void> deleteStock(String medId);

  TaskEither<LucentFailure, TaperData> getTaper(String medId);

  TaskEither<LucentFailure, TaperData> saveTaper(
    String medId,
    SaveTaperInput input,
  );

  TaskEither<LucentFailure, void> deleteTaper(String medId);

  TaskEither<LucentFailure, DoseHistoryData> getDoseHistory(DateTime month);
}
