import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/features/record/presentation/utils/meal_analysis_payload.dart';
import 'package:luminous/features/record/presentation/utils/meal_analysis_view_data.dart';

/// Full meal analysis for one daily record (`GET /api/v1/user/meal/:recordId`).
final mealAnalysisProvider = FutureProvider.autoDispose
    .family<MealAnalysisViewData?, String>((ref, recordId) async {
      final response = await ref
          .watch(mealRemoteDataSourceProvider)
          .get(recordId);
      return mealAnalysisViewDataFromDto(response.analysis);
    });
