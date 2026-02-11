import 'dart:async';
import 'package:dio/dio.dart';
import '../networking/dio_client.dart';
class Patientcontroller extends DioClient {

  Future<Response?> addPatient(jsonData, token) async {
    return await requestPOST(
      path: '/addPatient',
      body: jsonData,
      token: token,
    );
  }
  Future<Response?> getPatientList(jsonData, token) async {
    return await requestGET(
      path: '/patient/list',
      body: jsonData,
      token: token,
    );
  }
}