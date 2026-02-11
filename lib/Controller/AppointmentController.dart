import 'dart:async';
import 'package:dio/dio.dart';

import '../networking/dio_client.dart';


class Appointmentcontroller extends DioClient {

  Future<Response?> getAppointments(jsonData,token) async =>
      await requestPOST(
          path: "/getAppointments",
          body: jsonData,
          token:token
      );

  Future<Response?> extractPrescription(jsonData,  token)  async =>
      await requestPOSTPrescription(
          path: "/prescription",
          body: jsonData,
          token:token
      );

  Future<Response?> getAppointmentData(jsonData,token) async =>
      await requestPOST(
          path: "/getAppointmentData",
          body: jsonData,
          token:token

      );
  Future<Response?> cancelAppointment(jsonData,token) async =>
      await requestPOST(
          path: "/cancelAppointment",
          body: jsonData,
          token:token

      );
  Future<Response?> uploadAndSaveAppointmentData(jsonData,token) async =>
      await requestPOST(
          path: "/uploadAttachments",
          body: jsonData,
          token:token

      );

  Future<Response?> getAvailableDatesForClinic(token) async =>
      await requestGET(
          path: "/getAvailableDatesForClinic",
          token:token
      );

  Future<Response?> getAvailableServices(token) async =>
      await requestGET(
          path: "/getAvailableServices",
          token:token
      );

  Future<Response?> getAllowedTimesForDateForClinic(jsonData,token) async =>
      await requestPOST(
          path: "/getAllowedTimesForDateForClinic",
          body: jsonData,
          token:token

      );

  Future<Response?> addAppointment(jsonData,token) async =>
      await requestPOST(
          path: "/addAppointment",
          body: jsonData,
          token:token

      );

  Future<Response?> getPrescription(jsonData,token) async =>
      await requestGET(
          path: "/prescriptions",
          body: jsonData,
          token:token

      );

  Future<Response?> getAppointmentVC(String appointmentId, String token) async {
    final url = "/appointment/voice_analyser/$appointmentId";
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

  Future<Response?> getAppointmentDetailsVC(String id, String token) async {
    final url = "/appointment/voice_analyser/details/$id";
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