import 'dart:developer';
import 'package:aarongonzales01/features/organizer/community/model/club_members_list_model.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'api.dart';

final class ClubMemberListRx extends RxResponseInt<ClubMembersListModel> {
  final api = ClubMemberListApi.instance;

  ClubMemberListRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  ValueStream<ClubMembersListModel> get getClubMemberListData =>
      dataFetcher.stream;

  Future<bool> fetchClubMemberList({
    required String slug,
    String? scope,
  }) async {
    if (isLoading.value) return false;
    isLoading.value = true;

    try {
      final res = await api.getClubMemberList(
        clubSlug: slug,
        scope: scope,
      );
      dataFetcher.sink.add(res);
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
      if (error.response?.statusCode == 400 || error.response?.statusCode == 404) {
        if (error.response?.data is Map && error.response?.data["error"] != null) {
          ToastUtil.showShortToast(error.response!.data["error"]);
        }
      }
    }
    log(error.toString());
    dataFetcher.sink.addError(error);
    return false;
  }
}
