import 'dart:convert';
import 'package:aarongonzales01/features/user/shop/model/wish_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class WishListApi {
  static final WishListApi _singleton = WishListApi._internal();
  WishListApi._internal();
  static WishListApi get instance => _singleton;

  Future<WishListModel> getWishList({String? search, int? page, int? perPage}) async {
    try {
      Response response = await getHttp(Endpoints.wishList(
        search: search,
        page: page,
        perPage: perPage,
      ));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data
            : json.decode(json.encode(response.data));
        final model = WishListModel.fromJson(data);
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}

