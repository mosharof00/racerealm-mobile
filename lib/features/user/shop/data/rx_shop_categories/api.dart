import 'package:aarongonzales01/features/user/shop/model/shop_categories_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class ShopCategoriesApi {
  static final ShopCategoriesApi _singleton = ShopCategoriesApi._internal();
  ShopCategoriesApi._internal();
  static ShopCategoriesApi get instance => _singleton;

  Future<ShopCategoriesModel> getShopCategories() async {
    try {
      Response response = await getHttp(Endpoints.shopCategories());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = ShopCategoriesModel.fromJson(response.data);
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
