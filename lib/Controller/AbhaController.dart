import 'dart:async';
import 'package:dio/dio.dart';

import '../networking/dio_client.dart';

class AbhaController extends DioClient {

  //Link Abha
  Future<Response?> fetch_modes(jsonData,String token) async {
    return await requestGET(
        path: "/abha/linking/fetch_modes",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> sendOtp(jsonData,String token) async {
    return await requestGET(
        path: "/abha/linking/auth/otp",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> verifyOtp(jsonData,String token) async {
    return await requestGET(
        path: "/abha/linking/auth/otp/verify",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> linkAbhaProfile(jsonData,String token) async {
    return await requestGET(
        path: "/abha/linking/auth/abha_profile",
        body: jsonData,
        token: token
    );
  }

  //Link Existing
  Future<Response?> searchAvailability(jsonData,String token) async {
    return await requestGET(
        path: "/abha/search_availability",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> sendOTPLinkExisting(jsonData,String token) async {
    return await requestGET(
        path: "/abha/link_existing/otp",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> verifyOTPLinkExisting(jsonData,String token) async {
    return await requestGET(
        path: "/abha/link_existing/otp/verify",
        body: jsonData,
        token: token
    );
  }
  Future<Response?> healthCardLinkExisting(jsonData,String token) async {
    return await requestGET(
        path: "/abha/health_card",
        body: jsonData,
        token: token
    );
  }
  Future<Response?> profileLinkExisting(jsonData,String token) async {
    return await requestGET(
        path: "/abha/profile",
        body: jsonData,
        token: token
    );
  }

  //Auto auth
  Future<Response?> initiateAuth(jsonData,String token) async {
    return await requestGET(
        path: "/abha/initiate/auth",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> fetchAuthStatus(jsonData,String token) async {
    return await requestGET(
        path: "/abha/fetch/auth/status",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> confirmAuth(jsonData,String token) async {
    return await requestGET(
        path: "/abha/confirm/auth",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> generateToken(jsonData,String token) async {
    return await requestGET(
        path: "/abha/generate/token",
        body: jsonData,
        token: token
    );
  }

  Future<Response?> generateTokenStatus(jsonData,String token) async {
    return await requestGET(
        path: "/abha/generate/token/status",
        body: jsonData,
        token: token
    );
  }


  //Create new abha
  Future<Response?> getStates(String token) async {
    return await requestGET(
        path: "/abha/mobile/states",
        //  body: jsonData,
        token: token
    );
  }

  Future<Response?> getDistricts(jsonData,String token) async {
    return await requestGET(
        path: "/abha/mobile/districts/${jsonData['stateId']}",
        body: jsonData,
        token: token
    );
  }



  //Create aadhaar aadhar
  static var aadharSendOTP = '/abha/aadhaar/sendotp';
  static var aadharVerifyOTP = '/abha/aadhaar/verifyotp';
  var aadharMobileUpdate = '/abha/aadhaar/mobile/update';
  var aadharMobileVerify = '/abha/aadhaar/mobile/verify';
  static var aadhaarCreate = '/abha/aadhaar/create';


  static var mobileSendotp = '/abha/mobile/sendotp';
  static var mobileReSendotp = '/abha/mobile/resendotp';
  static var mobileVerifyotp = '/abha/mobile/verifyotp';
  static var mobileLinkExisting = '/abha/mobile/link_existing';
  static var mobileProfile = '/abha/mobile/profile';
  static var mobileHealthCard = '/abha/mobile/health_card';
  static var mobileSubmitDetails = '/abha/mobile/submit_details';
  static var mobileCreateAbhaAddress = '/abha/mobile/create_abha_address';

  Future<Response?> aadhaarCreateABHA(path,jsonData,String token) async {
    return await requestGET(
        path: path,
        body: jsonData,
        token: token
    );
  }


//Create aadhaar Mobile
/* var aadharSendOTP = '/abha/aadhaar/sendotp';
  Future<Response?> mobileCreateABHA(path,jsonData,String token) async {
    return await requestGET(
        path: path,
        body: jsonData,
        token: token
    );
  }*/
}
