import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:developer';
import 'api_endpoints.dart';

class DioClient {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

  final Dio dioPrescription = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.prescriptionBaseUrl,
      connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

  final Dio dioSync = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrlSync,
      connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

  Future<Response?> requestPOST({
    required String path,
    dynamic body,
    required String token,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      var response = await dio.post(path,
          queryParameters: queryParameters,
          data: body,
          options: Options(
            headers: {
              'Content-Type': 'application/json',
              "Authorization": "Bearer ${token}"
            },
          ));

      if (kDebugMode) {
        log(jsonEncode(response.data), name: '$path - ${response.statusCode}');
      }
      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError${ex.message}');
      throw Exception((ex.message));
    }
  }

  Future<Response?> requestPOSTPrescription({
    required String path,
    required FormData body,
    required String token,
  }) async {
    try {
      var response = await dioPrescription.post(
        path,
        data: body,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            // ❗ DO NOT set Content-Type manually
          },
        ),
      );

      if (kDebugMode) {
        log(jsonEncode(response.data),
            name: '$path - ${response.statusCode}');
      }

      return response;
    } on DioException catch (ex) {
      print("STATUS: ${ex.response?.statusCode}");
      print("ERROR: ${ex.response?.data}");
      rethrow;
    }
  }

  Future<Response?> requestGET({
    required String path,
    required String token,
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      var response = await dio.get(
        path,
        queryParameters: queryParameters,
        data: body,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError: ${ex.message}');
      throw Exception(ex.message);
    }
  }

  Future<Response?> requestPostForSync({
    required String path,
    required dynamic body,
  }) async {
    try {
      var response = await dioSync.post(
        path,
        data: body,
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );
      final fullUrl = '${dioSync.options.baseUrl}$path';
      print("Full Request URL: $fullUrl");
      if (kDebugMode) {
        log(jsonEncode(response.data), name: '$path - ${response.statusCode}');
      }

      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('DioError: ${ex.message}');
      throw Exception(ex.message);
    }
  }
}
