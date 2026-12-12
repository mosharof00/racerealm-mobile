import 'dart:developer';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api.dart';

final class AcceptJoinRequestRx extends RxResponseInt<Map<String, dynamic>> {
  final api = AcceptJoinRequestApi.instance;

  AcceptJoinRequestRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  Future<bool> acceptJoinRequestRx(String clubSlug, String username) async {
    if (isLoading.value) return false;
    isLoading.value = true;

    try {
      final res = await api.acceptJoinRequest(clubSlug, username);
      dataFetcher.sink.add(res);
      if (res["message"] != null) {
        ToastUtil.showShortToast(res["message"]);
      }
      return true;
    } catch (error) {
      handleErrorWithReturn(error);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  handleErrorWithReturn(dynamic error) {
    if (error is DioException) {
      if (error.response?.data is Map && error.response?.data["message"] != null) {
        ToastUtil.showShortToast(error.response!.data["message"]);
      } else if (error.response?.data is Map && error.response?.data["error"] != null) {
        ToastUtil.showShortToast(error.response!.data["error"]);
      }
    }
    log(error.toString());
    dataFetcher.sink.addError(error);
    return false;
  }
}
