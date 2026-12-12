import 'package:aarongonzales01/features/user/shop/model/shop_categories_model.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'api.dart';

final class ShopCategoriesRx extends RxResponseInt<ShopCategoriesModel> {
  final api = ShopCategoriesApi.instance;

  ShopCategoriesRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  ValueStream<ShopCategoriesModel> get getShopCategoriesData =>
      dataFetcher.stream;

  Future<ShopCategoriesModel?> fetchShopCategories() async {
    isLoading.value = true;
    try {
      final data = await api.getShopCategories();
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
