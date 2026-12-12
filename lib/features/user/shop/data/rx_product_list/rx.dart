import 'package:aarongonzales01/features/user/shop/model/product_list_model.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'api.dart';

final class ProductListRx extends RxResponseInt<ProducListModel> {
  final api = ProductListApi.instance;

  ProductListRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  ValueStream<ProducListModel> get getProductListData =>
      dataFetcher.stream;

  Future<ProducListModel?> fetchProductList({
    int perPage = 15,
    int page = 1,
    String? search,
    String? categorySlug,
  }) async {
    isLoading.value = true;
    try {
      final data = await api.getProductList(
        perPage: perPage,
        page: page,
        search: search,
        categorySlug: categorySlug,
      );
      handleSuccessWithReturn(data);
      return data;
    } catch (error) {
      handleErrorWithReturn(error);
      return null;
    } finally {
      isLoading.value = false;
    }
  }
}
