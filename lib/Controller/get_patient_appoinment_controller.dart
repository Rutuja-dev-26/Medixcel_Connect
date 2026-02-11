import 'dart:async';
import 'package:dio/dio.dart';

import '../networking/dio_client.dart';

class GetPatientAppointmentsController extends DioClient {
  Future<Response?> getPatientAppointments(String patientId, String token) async {
    final queryParameters = {
      'patient_id': patientId,
    };
    return await requestGET(
      path: "/getPatientAppointments",
      token: token,
      queryParameters: queryParameters,
    );
  }
  Future<Response?> getAppointmentData(String appointmentId, String token) async {
    final queryParameters = {
      'appointment_id': appointmentId,
    };
    return await requestPOST(
      path: "/getAppointmentData",
      token: token,
      queryParameters: queryParameters,
    );
  }
}
