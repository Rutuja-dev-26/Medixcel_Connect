import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../networking/dio_client.dart';


class AppSettingController extends DioClient {
  Future<Response?> getAppSettingDetails(token) async {
    return await requestGET(
      path: '/settings/application_settings',
      token: token,
    );
  }
  Future<Response?> saveAppSettingDetails(json,token) async {
    return await requestPOST(
      path: '/settings/application_settings/save',
      body: json,
      token: token,
    );
  }
  Future<Response?> fetchAppVersion(json,token) async {
    return await requestGET(
      path: '/settings/app_version',
      body: json,
      token: token,
    );
  }
}