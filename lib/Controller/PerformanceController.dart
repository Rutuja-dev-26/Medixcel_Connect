import 'dart:async';
import 'package:dio/dio.dart';

import '../networking/dio_client.dart';


class Performancecontroller extends DioClient {

  Future<Response?> getAppointmentStats(token) async =>
      await requestGET(
          path: "/stats/appointments",
          token:token
      );

  Future<Response?> getRevenueStats(token) async =>
      await requestGET(
          path: "/stats/revenue",
          token:token
      );

  Future<Response?> getPatientStats(token) async =>
      await requestGET(
          path: "/stats/patients",
          token:token
      );

  Future<Response?> getChartStats(token) async =>
      await requestGET(
          path: "/stats/charts",
          token:token
      );

}