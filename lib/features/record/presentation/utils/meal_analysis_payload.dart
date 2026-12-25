import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/utils/type_conversion.dart';
import 'package:luminous/features/record/presentation/utils/meal_analysis_view_data.dart';

/// 解析餐食分析对象（`GET /api/v1/user/meal/:recordId` 的 `analysis`）。
///
/// 形状不匹配时返回 null，读路径不抛错。
MealAnalysisViewData? parseMealAnalysisViewData(
  Map<String, dynamic>? analysis,
) {
  if (analysis == null) return null;

  final status = asString(analysis['analysisStatus']);
  if (status == null) return null;

  return MealAnalysisViewData(
    status: status,
    failureReason: asString(analysis['failureReason']),
    calorieRange: _parseCalorieRange(analysis['calorieRange']),
    macros: _parseMacros(analysis['macros']),
    dishes: _parseDishes(analysis['dishes']),
    items: _parseItems(analysis['items']),
  );
}

/// 把生成客户端的餐食分析 DTO 映射为详情页视图数据。
MealAnalysisViewData? mealAnalysisViewDataFromDto(
  lucent.MealAnalysisResponseAnalysis? analysis,
) {
  if (analysis == null) return null;
  return parseMealAnalysisViewData(analysis.toJson());
}

/// 可编辑菜名列表（编辑页与详情页用）；详情 payload 为 `{ dishes }`。
List<String> parseMealDishNames(Map<String, dynamic>? payload) {
  return _parseDishes(
    payload?['dishes'],
  ).map((dish) => dish.name).toList(growable: false);
}

MealCalorieRangeViewData? _parseCalorieRange(Object? value) {
  final data = asMap(value);
  if (data == null) return null;
  final min = asNum(data['min'])?.round();
  final max = asNum(data['max'])?.round();
  if (min == null || max == null) return null;
  return MealCalorieRangeViewData(
    min: min,
    max: max,
    bucket: asString(data['bucket']),
  );
}

MealMacrosViewData? _parseMacros(Object? value) {
  final data = asMap(value);
  if (data == null) return null;
  double? read(String key) {
    final n = asNum(data[key]);
    return n != null && n.isFinite && n >= 0 ? n.toDouble() : null;
  }

  final macros = MealMacrosViewData(
    carbsG: read('carbsG'),
    proteinG: read('proteinG'),
    fatG: read('fatG'),
    fiberG: read('fiberG'),
  );
  return macros.isEmpty ? null : macros;
}

List<MealDishViewData> _parseDishes(Object? value) {
  return asList(value)
      .map(asMap)
      .whereType<Map<String, dynamic>>()
      .map((item) {
        final name = asString(item['name'])?.trim();
        if (name == null || name.isEmpty) return null;
        return MealDishViewData(name: name, source: asString(item['source']));
      })
      .whereType<MealDishViewData>()
      .toList(growable: false);
}

List<MealInsightViewData> _parseItems(Object? value) {
  return asList(value)
      .map(asMap)
      .whereType<Map<String, dynamic>>()
      .map((item) {
        final headline = asString(item['headline'])?.trim();
        final detail = asString(item['detail'])?.trim();
        if (headline == null || headline.isEmpty) return null;
        if (detail == null || detail.isEmpty) return null;
        return MealInsightViewData(
          rank: asNum(item['rank'])?.toInt() ?? 0,
          kind: asString(item['kind']),
          polarity: asString(item['polarity']),
          headline: headline,
          detail: detail,
        );
      })
      .whereType<MealInsightViewData>()
      .toList(growable: false)
    ..sort((a, b) => a.rank.compareTo(b.rank));
}
