import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/safety/domain/repositories/check.dart';

/// Typed capability token for the safety risk-check engine repository.
const PluginServiceToken<MedicineRiskCheckRepository>
safetyRiskRepositoryToken = PluginServiceToken<MedicineRiskCheckRepository>(
  'safety.risk_repository',
);
