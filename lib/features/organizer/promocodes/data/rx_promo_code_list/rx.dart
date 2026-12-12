import 'dart:developer';
import 'package:aarongonzales01/features/organizer/promocodes/model/promo_code_list_model.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'api.dart';

final class PromoCodeListRx extends RxResponseInt<PromoCodeListModel> {
  final api = PromoCodeListApi.instance;

  PromoCodeListRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  ValueStream<PromoCodeListModel> get getPromoCodeListData => dataFetcher.stream;

  Future<bool> fetchPromoCodeList({
    String? status,
    int? perPage,
    int? page,
  }) async {
    isLoading.value = true;
    try {
      final data = await api.fetchPromoCodeList(
        status: status,
        perPage: perPage,
        page: page,
      );
      handleSuccessWithReturn(data);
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
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        ToastUtil.showNoInternetToast();
        log(error.toString());
        dataFetcher.sink.addError(error);
        return;
      }
    }
    log(error.toString());
    dataFetcher.sink.addError(error);
  }
}
