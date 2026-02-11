import 'dart:async';
import 'package:dio/dio.dart';

import '../networking/dio_client.dart';

class BillController extends DioClient {
  Future<Response?> getAllBills(jsonData, token) async =>
      await requestPOST(path: "/bills", body: jsonData, token: token);

  Future<Response?> viewBillDetails(String token, String billId) async {
    return await requestGET(
      path: "/bills/view/$billId",
      token: token,
    );
  }

  Future<Response?> billPrints(String token, String billId) async {
    return await requestGET(
      path: "/bills/print/$billId",
      token: token,
    );
  }

  Future<Response?> addBillPayment(jsonData,String token, String id) async {
    return await requestPOST(
      path: "/bills/payment/$id",
        body: jsonData,
        token: token
    );
  }
}
