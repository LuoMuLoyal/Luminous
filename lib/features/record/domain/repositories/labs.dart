import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Domain boundary for Lucent lab reports and trends (`/api/v1/labs`).
abstract interface class LabsRepository {
  TaskEither<LucentFailure, LabReportListData> listLabs({
    DateTime? from,
    DateTime? to,
    int? limit,
  });

  TaskEither<LucentFailure, LabReport> createLab(CreateLabInput input);

  TaskEither<LucentFailure, LabReport> getLab(String id);

  TaskEither<LucentFailure, LabReport> updateLab(
    String id,
    UpdateLabInput input,
  );

  TaskEither<LucentFailure, void> deleteLab(String id);

  TaskEither<LucentFailure, LabTrendData> listLabTrends({
    DateTime? from,
    DateTime? to,
    String? name,
    int? limit,
  });
}
