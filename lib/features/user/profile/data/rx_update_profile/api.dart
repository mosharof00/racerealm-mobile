// ignore_for_file: non_constant_identifier_names

import 'dart:convert';
import 'package:aarongonzales01/features/user/profile/model/update_profile_model.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class UpdateProfileApi {
  static final UpdateProfileApi _singleton = UpdateProfileApi._internal();
  UpdateProfileApi._internal();
  static UpdateProfileApi get instance => _singleton;

  Future<UpdateProfileModel> updateProfile({
    String? firstName,
    String? email,
    String? phone,
    String? location,
    String? gender,
    String? dateOfBirth,
    String? organization_name,
    String? avatarPath,
    int? push_notification,
    int? email_notification,
    int? dailyStepGoal,
    double? targetWeight,
    bool showToast = true,
    String? customSuccessMessage,
  }) async {
    try {
      final Map<String, dynamic> formDataMap = {};

      if (firstName != null && firstName.isNotEmpty) {
        formDataMap["first_name"] = firstName;
      }
      if (email != null && email.isNotEmpty) {
        formDataMap["email"] = email;
      }
      if (phone != null && phone.isNotEmpty) {
        formDataMap["phone"] = phone;
        formDataMap["phone_number"] = phone;
      }
      if (location != null && location.isNotEmpty) {
        formDataMap["location"] = location;
      }
      if (gender != null && gender.isNotEmpty) {
        formDataMap["gender"] = gender;
      }
      if (dateOfBirth != null && dateOfBirth.isNotEmpty) {
        formDataMap["date_of_birth"] = dateOfBirth;
      }
      if (organization_name != null && organization_name.isNotEmpty) {
        formDataMap["organization_name"] = organization_name;
      }
      if (push_notification != null) {
        formDataMap["push_notification"] = push_notification;
      }
      if (email_notification != null) {
        formDataMap["email_notification"] = email_notification;
      }
      if (dailyStepGoal != null) {
        formDataMap["daily_step_goal"] = dailyStepGoal;
      }
      if (targetWeight != null) {
        formDataMap["target_weight"] = targetWeight;
      }

      if (avatarPath != null && avatarPath.isNotEmpty) {
        formDataMap["avatar"] = await MultipartFile.fromFile(
          avatarPath,
          filename: avatarPath.split('/').last,
        );
      }

      final data = FormData.fromMap(formDataMap);

      Response response = await postHttp(Endpoints.updateProfile(), data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = UpdateProfileModel.fromRawJson(
          json.encode(response.data),
        );
        if (showToast) {
          final String message = customSuccessMessage ??
              response.data['message'] ??
              "Profile updated successfully.";
          ToastUtil.showShortToast(message);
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
