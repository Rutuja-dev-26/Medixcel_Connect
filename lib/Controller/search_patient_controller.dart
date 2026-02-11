import 'dart:async';
import 'package:dio/dio.dart';

import '../networking/dio_client.dart';


class SearchPatientController extends DioClient {

  Future<Response?> SearchPatient(jsonData, token) async {
    return await requestPOST(
      path: '/searchPatient',
      body: jsonData,
      token: token,
    );
  }

  Future<Response?> getProfileImage(token, patientId) async {
    return await requestGET(
      path: '/patient/profile_image/$patientId',
      token: token,
    );
  }
}