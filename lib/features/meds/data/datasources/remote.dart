import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Remote data source for `/api/v1/meds`.
class MedsRemoteDataSource {
  MedsRemoteDataSource({required this.api});

  final lucent.MedsApi api;

  Future<lucent.StockListResponse> listStock() async {
    final response = await api.listStock();
    return _requireData(response.data, operation: 'listStock');
  }

  Future<lucent.StockItem> saveStock(
    String medId,
    lucent.SaveStockRequest request,
  ) async {
    final response = await api.saveStock(
      medId: medId,
      saveStockRequest: request,
    );
    return _requireData(response.data, operation: 'saveStock');
  }

  Future<void> deleteStock(String medId) async {
    await api.deleteStock(medId: medId);
  }

  Future<lucent.TaperResponse> getTaper(String medId) async {
    final response = await api.getTaper(medId: medId);
    return _requireData(response.data, operation: 'getTaper');
  }

  Future<lucent.TaperResponse> saveTaper(
    String medId,
    lucent.SaveTaperRequest request,
  ) async {
    final response = await api.saveTaper(
      medId: medId,
      saveTaperRequest: request,
    );
    return _requireData(response.data, operation: 'saveTaper');
  }

  Future<void> deleteTaper(String medId) async {
    await api.deleteTaper(medId: medId);
  }

  Future<lucent.DoseHistoryResponse> getDoseHistory(String month) async {
    final response = await api.getDoseHistory(month: month);
    return _requireData(response.data, operation: 'getDoseHistory');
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

/// Formats a month as the `YYYY-MM` wire key used by dose history.
String formatWireMonthKey(DateTime month) =>
    formatWireDateKey(DateTime(month.year, month.month, 1)).substring(0, 7);
