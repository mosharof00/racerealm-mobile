import 'dart:developer';
import 'package:aarongonzales01/features/user/profile/model/get_event_leader_board_by_rank_model.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:rxdart/rxdart.dart';
import 'api.dart';

final class GetEventLeaderBoardByRangRx
    extends RxResponseInt<GetEventLeaderBoardByRangModel> {
  final api = GetEventLeaderBoardByRangApi.instance;

  GetEventLeaderBoardByRangRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);
  final ValueNotifier<bool> isLoadMore = ValueNotifier(false);

  int currentPage = 1;
  bool hasMoreData = true;

  ValueStream<GetEventLeaderBoardByRangModel>
      get getEventLeaderBoardByRangData => dataFetcher.stream;

  Future<void> fetchEventLeaderBoardByRank({
    required String eventSlug,
    String? search,
    String? gender,
    String? ageGroup,
    int perPage = 20,
    bool isLoadMoreAction = false,
  }) async {
    if (isLoadMoreAction) {
      if (isLoadMore.value || !hasMoreData) return;
      isLoadMore.value = true;
    } else {
      if (isLoading.value) return;
      isLoading.value = true;
      currentPage = 1;
      hasMoreData = true;
    }

    try {
      final res = await api.getEventLeaderBoardByRank(
        eventSlug: eventSlug,
        search: search,
        gender: gender,
        ageGroup: ageGroup,
        page: currentPage,
        perPage: perPage,
      );
      final newLeaderboard = res.data?.leaderboard ?? [];

      if (isLoadMoreAction) {
        if (newLeaderboard.isEmpty) {
          hasMoreData = false;
        } else {
          final currentModel = dataFetcher.value;
          final updatedList = List<Leaderboard>.from(
            currentModel.data?.leaderboard ?? [],
          )..addAll(newLeaderboard);
          final updatedData = currentModel.data?.copyWith(
                leaderboard: updatedList,
                pagination: res.data?.pagination,
              ) ??
              Data(leaderboard: updatedList, pagination: res.data?.pagination);
          final updatedModel = currentModel.copyWith(data: updatedData);
          dataFetcher.sink.add(updatedModel);
          currentPage++;
          if (newLeaderboard.length < perPage ||
              (res.data?.pagination?.lastPage != null &&
                  currentPage > res.data!.pagination!.lastPage!)) {
            hasMoreData = false;
          }
        }
      } else {
        dataFetcher.sink.add(res);
        currentPage = 2;
        if (newLeaderboard.length < perPage ||
            (res.data?.pagination?.lastPage != null &&
                (res.data?.pagination?.currentPage ?? 1) >=
                    res.data!.pagination!.lastPage!)) {
          hasMoreData = false;
        }
      }
    } catch (error) {
      handleErrorWithReturn(error);
    } finally {
      if (isLoadMoreAction) {
        isLoadMore.value = false;
      } else {
        isLoading.value = false;
      }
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
      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        if (responseData.containsKey('errors')) {
          final errors = responseData['errors'];
          if (errors is List && errors.isNotEmpty) {
            final firstError = errors.first;
            if (firstError is List && firstError.isNotEmpty) {
              ToastUtil.showShortToast(firstError.first.toString());
              log(error.toString());
              dataFetcher.sink.addError(error);
              return;
            } else if (firstError != null) {
              ToastUtil.showShortToast(firstError.toString());
              log(error.toString());
              dataFetcher.sink.addError(error);
              return;
            }
          } else if (errors is Map && errors.isNotEmpty) {
            final firstErrorList = errors.values.first;
            if (firstErrorList is List && firstErrorList.isNotEmpty) {
              ToastUtil.showShortToast(firstErrorList.first.toString());
              log(error.toString());
              dataFetcher.sink.addError(error);
              return;
            }
          }
        }
        final message = responseData['message'];
        if (message != null && message.toString().isNotEmpty) {
          ToastUtil.showShortToast(message.toString());
          log(error.toString());
          dataFetcher.sink.addError(error);
          return;
        }
      }
    }
    log(error.toString());
    dataFetcher.sink.addError(error);
  }
}
