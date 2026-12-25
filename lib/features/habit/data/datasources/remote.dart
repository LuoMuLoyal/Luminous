import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Remote data source for `/api/v1/habits`.
class HabitRemoteDataSource {
  HabitRemoteDataSource({required this.api});

  final lucent.HabitApi api;

  Future<lucent.HabitListResponse> listHabits({
    bool? active,
    int? limit,
  }) async {
    final response = await api.listHabits(
      active: active == null ? null : (active ? 'true' : 'false'),
      limit: limit,
    );
    return _requireData(response.data, operation: 'listHabits');
  }

  Future<lucent.HabitResponse> createHabit(
    lucent.CreateHabitRequest request,
  ) async {
    final response = await api.createHabit(createHabitRequest: request);
    return _requireData(response.data, operation: 'createHabit');
  }

  Future<lucent.HabitResponse> updateHabit(
    String id,
    lucent.UpdateHabitRequest request,
  ) async {
    final response = await api.updateHabit(id: id, updateHabitRequest: request);
    return _requireData(response.data, operation: 'updateHabit');
  }

  Future<void> deleteHabit(String id) async {
    await api.deleteHabit(id: id);
  }

  Future<lucent.HabitCheckinListResponse> listHabitCheckins({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) async {
    final response = await api.listHabitCheckins(
      from: formatWireDateKey(from),
      to: formatWireDateKey(to),
      limit: limit,
    );
    return _requireData(response.data, operation: 'listHabitCheckins');
  }

  Future<lucent.HabitCheckinResponse> saveHabitCheckin({
    required String habitId,
    required DateTime date,
    required int count,
  }) async {
    final response = await api.saveHabitCheckin(
      habitId: habitId,
      date: formatWireDateKey(date),
      saveHabitCheckinRequest: lucent.SaveHabitCheckinRequest(count: count),
    );
    return _requireData(response.data, operation: 'saveHabitCheckin');
  }

  Future<void> deleteHabitCheckin({
    required String habitId,
    required DateTime date,
  }) async {
    await api.deleteHabitCheckin(
      habitId: habitId,
      date: formatWireDateKey(date),
    );
  }

  T _requireData<T>(T? data, {required String operation}) {
    if (data == null) {
      throw LucentFailure.network(
        message: 'Empty response body ($operation)',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return data;
  }
}
