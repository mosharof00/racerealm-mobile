import 'package:aarongonzales01/features/user/shop/model/make_wish_list_model.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'api.dart';

final class MakeWishListRx extends RxResponseInt<MakeWishListModel> {
  final api = MakeWishListApi.instance;

  MakeWishListRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  ValueStream<MakeWishListModel> get getMakeWishListData => dataFetcher.stream;

  Future<MakeWishListModel?> makeWishList(String slug) async {
    if (isLoading.value) return null;
    isLoading.value = true;

    try {
      final res = await api.makeWishList(slug);
      handleSuccessWithReturn(res);
      if (res.data?.isWishlisted != null) {
        wishListRxObj.updateWishlistStatus(slug, res.data!.isWishlisted!);
      }
      if (res.message != null && res.message!.isNotEmpty) {
        ToastUtil.showShortToast(res.message!);
      }
      return res;
    } catch (error) {
      handleErrorWithReturn(error);
      return null;
    } finally {
      isLoading.value = false;
    }
  }
}
