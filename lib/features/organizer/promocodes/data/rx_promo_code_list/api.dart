import 'dart:convert';
import 'package:aarongonzales01/features/organizer/promocodes/model/promo_code_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class PromoCodeListApi {
  static final PromoCodeListApi _singleton = PromoCodeListApi._internal();
  PromoCodeListApi._internal();
  static PromoCodeListApi get instance => _singleton;

  Future<PromoCodeListModel> fetchPromoCodeList({
    String? status,
    int? perPage,
    int? page,
  }) async {
    try {
      Response response = await getHttp(
        Endpoints.promoCodeList(
          status: status,
          perPage: perPage,
          page: page,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data
            : json.decode(response.data.toString());
        return PromoCodeListModel.fromJson(data);
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
