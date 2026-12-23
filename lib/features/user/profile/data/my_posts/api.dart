import 'dart:convert';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class MyPostsApi {
  static final MyPostsApi _singleton = MyPostsApi._internal();
  MyPostsApi._internal();
  static MyPostsApi get instance => _singleton;

  Future<GetFeedListModel> getMyPosts({int? perPage, int? page}) async {
    try {
      Response response = await getHttp(Endpoints.myPost(perPage: perPage, page: page));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        GetFeedListModel model;
        if (data is Map<String, dynamic>) {
          model = GetFeedListModel.fromJson(data);
        } else if (data is String) {
          model = GetFeedListModel.fromRawJson(data);
        } else {
          model = GetFeedListModel.fromJson(json.decode(json.encode(data)));
        }
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
