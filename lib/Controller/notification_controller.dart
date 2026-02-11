import 'dart:async';
import 'package:dio/dio.dart';

import '../networking/dio_client.dart';


class NotificationController extends DioClient {
  Future<Response?> getPrescheduledAppointments(jsonData,token) async =>
      await requestPOST(
          path: "/appointment/prescheduled",
          body: jsonData,
        token: token,
      );
  Future<Response?> getUpcomingAppointments(jsonData,token) async =>
      await requestGET(
          path: "/appointment/upcoming",
          body: jsonData,
        token: token,
      );
}