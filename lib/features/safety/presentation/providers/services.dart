import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/safety/domain/repositories/check.dart';
import 'package:luminous/features/safety/domain/repositories/relations.dart';

/// Typed capability token for the safety risk-check engine repository.
const PluginServiceToken<MedicineRiskCheckRepository>
safetyRiskRepositoryToken = PluginServiceToken<MedicineRiskCheckRepository>(
  'safety.risk_repository',
);

/// Typed capability token for the medication relations repository.
const PluginServiceToken<MedicineRelationsRepository>
medicineRelationsRepositoryToken =
    PluginServiceToken<MedicineRelationsRepository>(
      'safety.relations_repository',
    );
