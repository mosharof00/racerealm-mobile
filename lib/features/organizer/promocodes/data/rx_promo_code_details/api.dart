import 'dart:convert';
import 'package:aarongonzales01/features/organizer/promocodes/model/promo_code_details_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class PromoCodeDetailsApi {
  static final PromoCodeDetailsApi _singleton = PromoCodeDetailsApi._internal();
  PromoCodeDetailsApi._internal();
  static PromoCodeDetailsApi get instance => _singleton;

  Future<PromoCodeDetailsModel> fetchPromoCodeDetails(String slug) async {
    try {
      Response response = await getHttp(Endpoints.showPromoCodeDetails(slug));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data
            : json.decode(response.data.toString());
        return PromoCodeDetailsModel.fromJson(data);
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
