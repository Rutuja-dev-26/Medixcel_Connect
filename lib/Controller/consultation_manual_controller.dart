import 'dart:async';
import 'package:dio/dio.dart';
import '../networking/dio_client.dart';

class ConsultationManualController extends DioClient {
  Future<Response?> getICDCodes(jsonData,token) async =>
      await requestPOST(
          path: "/icdcodes",
          body: jsonData,
          token: token
      );

  Future<Response?> getPrescriptionsMedicine(jsonData,token) async =>
      await requestGET(
          path: "/prescriptions",
          body: jsonData,
          token: token
      );

  Future<Response?> saveManualConsultationDetails(String appointmentId,jsonData,token) async =>
      await requestPOST(
          path: "/appointment/save/$appointmentId",
          body: jsonData,
          token: token
      );

  Future<Response?> getVitals(String appointmentId, String token) async {
    final url = "/vitals?appointment_id=$appointmentId";
    print("Request URL: $url");
    try {
      final response = await requestGET(
        path: url,
        token: token,
      );
      print("Response Status Code: ${response?.statusCode}");
      print("Response Data: ${response?.data}");
      return response;
    } catch (e) {
      print("Error: $e");
      return null;
    }
  }


}