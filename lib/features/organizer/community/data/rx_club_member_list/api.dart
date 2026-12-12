import 'dart:convert';
import 'package:aarongonzales01/features/organizer/community/model/club_members_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class ClubMemberListApi {
  static final ClubMemberListApi _singleton = ClubMemberListApi._internal();
  ClubMemberListApi._internal();
  static ClubMemberListApi get instance => _singleton;

  Future<ClubMembersListModel> getClubMemberList({
    required String clubSlug,
    String? scope,
  }) async {
    try {
      Response response = await getHttp(
        Endpoints.clubMembersList(clubSlug, scope: scope),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = ClubMembersListModel.fromRawJson(
          json.encode(response.data),
        );
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
