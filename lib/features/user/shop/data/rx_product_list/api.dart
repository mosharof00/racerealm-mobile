import 'package:aarongonzales01/features/user/shop/model/product_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class ProductListApi {
  static final ProductListApi _singleton = ProductListApi._internal();
  ProductListApi._internal();
  static ProductListApi get instance => _singleton;

  Future<ProducListModel> getProductList({
    int? perPage,
    int? page,
    String? search,
    String? categorySlug,
  }) async {
    try {
      Response response = await getHttp(
        Endpoints.productList(
          perPage: perPage,
          page: page,
          search: search,
          categorySlug: categorySlug,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = ProducListModel.fromJson(response.data);
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
