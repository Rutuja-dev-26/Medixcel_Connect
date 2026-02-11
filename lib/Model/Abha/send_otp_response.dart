/// sCode : 200
/// sMessage : "OTP sent successfully"
/// sData : {"txnId":"1e6af351-90e0-428e-bbbb-06e2ae1b21a8","message":"OTP is sent to Mobile number ending with ******3057","status_code":200,"request-id":"0b69f21a-d13c-44ba-a885-11d2809af01f"}

class SendOtpResponse {
  SendOtpResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  SendOtpResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
SendOtpResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => SendOtpResponse(  sCode: sCode ?? _sCode,
  sMessage: sMessage ?? _sMessage,
  sData: sData ?? _sData,
);
  num? get sCode => _sCode;
  String? get sMessage => _sMessage;
  SData? get sData => _sData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sCode'] = _sCode;
    map['sMessage'] = _sMessage;
    if (_sData != null) {
      map['sData'] = _sData?.toJson();
    }
    return map;
  }

}

/// txnId : "1e6af351-90e0-428e-bbbb-06e2ae1b21a8"
/// message : "OTP is sent to Mobile number ending with ******3057"
/// status_code : 200
/// request-id : "0b69f21a-d13c-44ba-a885-11d2809af01f"

class SData {
  SData({
      String? txnId, 
      String? message, 
      num? statusCode, 
      String? requestid,}){
    _txnId = txnId;
    _message = message;
    _statusCode = statusCode;
    _requestid = requestid;
}

  SData.fromJson(dynamic json) {
    _txnId = json['txnId'];
    _message = json['message'];
    _statusCode = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _txnId;
  String? _message;
  num? _statusCode;
  String? _requestid;
SData copyWith({  String? txnId,
  String? message,
  num? statusCode,
  String? requestid,
}) => SData(  txnId: txnId ?? _txnId,
  message: message ?? _message,
  statusCode: statusCode ?? _statusCode,
  requestid: requestid ?? _requestid,
);
  String? get txnId => _txnId;
  String? get message => _message;
  num? get statusCode => _statusCode;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['txnId'] = _txnId;
    map['message'] = _message;
    map['status_code'] = _statusCode;
    map['request-id'] = _requestid;
    return map;
  }

}