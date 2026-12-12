import 'dart:convert';
import 'package:aarongonzales01/features/user/shop/model/make_wish_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class MakeWishListApi {
  static final MakeWishListApi _singleton = MakeWishListApi._internal();
  MakeWishListApi._internal();
  static MakeWishListApi get instance => _singleton;

  Future<MakeWishListModel> makeWishList(String slug) async {
    try {
      Response response = await postHttp(Endpoints.makeWishList(slug));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data
            : json.decode(json.encode(response.data));
        final model = MakeWishListModel.fromJson(data);
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}

