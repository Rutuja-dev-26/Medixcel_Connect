/// sCode : 200
/// sMessage : "OTP verified successfully"
/// sData : {"txnId":"a49c4c1c-e61c-4eb5-a5ee-c15fb8e41f86","message":"OTP Verified Successfully","authResult":"success","users":[{"abhaAddress":"rohitchavan1112@sbx","fullName":"Anil nagulkar","status":"ACTIVE","kycStatus":"PENDING"}],"tokens":{"token":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5ODkyNDQ0OTUzIiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInN5c3RlbSI6IkFCSEEtQSIsIm1vYmlsZSI6Ijk4OTI0NDQ5NTMiLCJ0eXAiOiJUcmFuc2ZlciIsImV4cCI6MTc0NDI2Njc0OSwiaWF0IjoxNzQ0MjY2NDQ5LCJhYmhhQWRkcmVzcyI6WyJyb2hpdGNoYXZhbjExMTJAc2J4Il0sImxvZ2luU3ViamVjdCI6Ik1PQklMRV9MT0dJTiIsInR4bklkIjoiYTQ5YzRjMWMtZTYxYy00ZWI1LWE1ZWUtYzE1ZmI4ZTQxZjg2In0.nauYCvgATq67WCiSW3_Ly-Xl-xGdJ-jXC35E5UKrxajlyNtkDKKN4g8iziOVLoHZREAtHOyGu278Sax7ujc5d7bEkS1EhqJlEAlvpcwvvL9ONTCwZikhN5Ju0q6k_PNMy8qyvZWB1FLwdf_y0ysIXJ_-_OdXf9VWlMyqBvu8kU-tumKVHD78QkhbpB8dcvsg7oVewJZTAglFR4oaaLjabHMinqEcVoRgmGaKGDgWpo-lUXIC7F2G-yERBTWxcpQIkllFUWOJJrElr071_jXgoyyDjNmlrssFrpsJ-tA2fibFqerYu3FxbwSOm2nHfsYd15ZKnSw0-2F5hVlnQH5bKQ","expiresIn":300,"switchProfileEnabled":false},"status_code":200,"tracking_id":"51e28d9d-f10f-4d22-b1a1-b886e418f86c"}

class VerifyOtpMobile {
  VerifyOtpMobile({
    num? sCode,
    String? sMessage,
    SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
  }

  VerifyOtpMobile.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
  VerifyOtpMobile copyWith({  num? sCode,
    String? sMessage,
    SData? sData,
  }) => VerifyOtpMobile(  sCode: sCode ?? _sCode,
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

/// txnId : "a49c4c1c-e61c-4eb5-a5ee-c15fb8e41f86"
/// message : "OTP Verified Successfully"
/// authResult : "success"
/// users : [{"abhaAddress":"rohitchavan1112@sbx","fullName":"Anil nagulkar","status":"ACTIVE","kycStatus":"PENDING"}]
/// tokens : {"token":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5ODkyNDQ0OTUzIiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInN5c3RlbSI6IkFCSEEtQSIsIm1vYmlsZSI6Ijk4OTI0NDQ5NTMiLCJ0eXAiOiJUcmFuc2ZlciIsImV4cCI6MTc0NDI2Njc0OSwiaWF0IjoxNzQ0MjY2NDQ5LCJhYmhhQWRkcmVzcyI6WyJyb2hpdGNoYXZhbjExMTJAc2J4Il0sImxvZ2luU3ViamVjdCI6Ik1PQklMRV9MT0dJTiIsInR4bklkIjoiYTQ5YzRjMWMtZTYxYy00ZWI1LWE1ZWUtYzE1ZmI4ZTQxZjg2In0.nauYCvgATq67WCiSW3_Ly-Xl-xGdJ-jXC35E5UKrxajlyNtkDKKN4g8iziOVLoHZREAtHOyGu278Sax7ujc5d7bEkS1EhqJlEAlvpcwvvL9ONTCwZikhN5Ju0q6k_PNMy8qyvZWB1FLwdf_y0ysIXJ_-_OdXf9VWlMyqBvu8kU-tumKVHD78QkhbpB8dcvsg7oVewJZTAglFR4oaaLjabHMinqEcVoRgmGaKGDgWpo-lUXIC7F2G-yERBTWxcpQIkllFUWOJJrElr071_jXgoyyDjNmlrssFrpsJ-tA2fibFqerYu3FxbwSOm2nHfsYd15ZKnSw0-2F5hVlnQH5bKQ","expiresIn":300,"switchProfileEnabled":false}
/// status_code : 200
/// tracking_id : "51e28d9d-f10f-4d22-b1a1-b886e418f86c"

class SData {
  SData({
    String? txnId,
    String? message,
    String? authResult,
    List<Users>? users,
    Tokens? tokens,
    num? statusCode,
    String? trackingId,}){
    _txnId = txnId;
    _message = message;
    _authResult = authResult;
    _users = users;
    _tokens = tokens;
    _statusCode = statusCode;
    _trackingId = trackingId;
  }

  SData.fromJson(dynamic json) {
    _txnId = json['txnId'];
    _message = json['message'];
    _authResult = json['authResult'];
    if (json['users'] != null) {
      _users = [];
      json['users'].forEach((v) {
        _users?.add(Users.fromJson(v));
      });
    }
    _tokens = json['tokens'] != null ? Tokens.fromJson(json['tokens']) : null;
    _statusCode = json['status_code'];
    _trackingId = json['tracking_id'];
  }
  String? _txnId;
  String? _message;
  String? _authResult;
  List<Users>? _users;
  Tokens? _tokens;
  num? _statusCode;
  String? _trackingId;
  SData copyWith({  String? txnId,
    String? message,
    String? authResult,
    List<Users>? users,
    Tokens? tokens,
    num? statusCode,
    String? trackingId,
  }) => SData(  txnId: txnId ?? _txnId,
    message: message ?? _message,
    authResult: authResult ?? _authResult,
    users: users ?? _users,
    tokens: tokens ?? _tokens,
    statusCode: statusCode ?? _statusCode,
    trackingId: trackingId ?? _trackingId,
  );
  String? get txnId => _txnId;
  String? get message => _message;
  String? get authResult => _authResult;
  List<Users>? get users => _users;
  Tokens? get tokens => _tokens;
  num? get statusCode => _statusCode;
  String? get trackingId => _trackingId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['txnId'] = _txnId;
    map['message'] = _message;
    map['authResult'] = _authResult;
    if (_users != null) {
      map['users'] = _users?.map((v) => v.toJson()).toList();
    }
    if (_tokens != null) {
      map['tokens'] = _tokens?.toJson();
    }
    map['status_code'] = _statusCode;
    map['tracking_id'] = _trackingId;
    return map;
  }

}

/// token : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5ODkyNDQ0OTUzIiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInN5c3RlbSI6IkFCSEEtQSIsIm1vYmlsZSI6Ijk4OTI0NDQ5NTMiLCJ0eXAiOiJUcmFuc2ZlciIsImV4cCI6MTc0NDI2Njc0OSwiaWF0IjoxNzQ0MjY2NDQ5LCJhYmhhQWRkcmVzcyI6WyJyb2hpdGNoYXZhbjExMTJAc2J4Il0sImxvZ2luU3ViamVjdCI6Ik1PQklMRV9MT0dJTiIsInR4bklkIjoiYTQ5YzRjMWMtZTYxYy00ZWI1LWE1ZWUtYzE1ZmI4ZTQxZjg2In0.nauYCvgATq67WCiSW3_Ly-Xl-xGdJ-jXC35E5UKrxajlyNtkDKKN4g8iziOVLoHZREAtHOyGu278Sax7ujc5d7bEkS1EhqJlEAlvpcwvvL9ONTCwZikhN5Ju0q6k_PNMy8qyvZWB1FLwdf_y0ysIXJ_-_OdXf9VWlMyqBvu8kU-tumKVHD78QkhbpB8dcvsg7oVewJZTAglFR4oaaLjabHMinqEcVoRgmGaKGDgWpo-lUXIC7F2G-yERBTWxcpQIkllFUWOJJrElr071_jXgoyyDjNmlrssFrpsJ-tA2fibFqerYu3FxbwSOm2nHfsYd15ZKnSw0-2F5hVlnQH5bKQ"
/// expiresIn : 300
/// switchProfileEnabled : false

class Tokens {
  Tokens({
    String? token,
    num? expiresIn,
    bool? switchProfileEnabled,}){
    _token = token;
    _expiresIn = expiresIn;
    _switchProfileEnabled = switchProfileEnabled;
  }

  Tokens.fromJson(dynamic json) {
    _token = json['token'];
    _expiresIn = json['expiresIn'];
    _switchProfileEnabled = json['switchProfileEnabled'];
  }
  String? _token;
  num? _expiresIn;
  bool? _switchProfileEnabled;
  Tokens copyWith({  String? token,
    num? expiresIn,
    bool? switchProfileEnabled,
  }) => Tokens(  token: token ?? _token,
    expiresIn: expiresIn ?? _expiresIn,
    switchProfileEnabled: switchProfileEnabled ?? _switchProfileEnabled,
  );
  String? get token => _token;
  num? get expiresIn => _expiresIn;
  bool? get switchProfileEnabled => _switchProfileEnabled;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['token'] = _token;
    map['expiresIn'] = _expiresIn;
    map['switchProfileEnabled'] = _switchProfileEnabled;
    return map;
  }

}

/// abhaAddress : "rohitchavan1112@sbx"
/// fullName : "Anil nagulkar"
/// status : "ACTIVE"
/// kycStatus : "PENDING"

class Users {
  Users({
    String? abhaAddress,
    String? fullName,
    String? status,
    String? kycStatus,}){
    _abhaAddress = abhaAddress;
    _fullName = fullName;
    _status = status;
    _kycStatus = kycStatus;
  }

  Users.fromJson(dynamic json) {
    _abhaAddress = json['abhaAddress'];
    _fullName = json['fullName'];
    _status = json['status'];
    _kycStatus = json['kycStatus'];
  }
  String? _abhaAddress;
  String? _fullName;
  String? _status;
  String? _kycStatus;
  Users copyWith({  String? abhaAddress,
    String? fullName,
    String? status,
    String? kycStatus,
  }) => Users(  abhaAddress: abhaAddress ?? _abhaAddress,
    fullName: fullName ?? _fullName,
    status: status ?? _status,
    kycStatus: kycStatus ?? _kycStatus,
  );
  String? get abhaAddress => _abhaAddress;
  String? get fullName => _fullName;
  String? get status => _status;
  String? get kycStatus => _kycStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['abhaAddress'] = _abhaAddress;
    map['fullName'] = _fullName;
    map['status'] = _status;
    map['kycStatus'] = _kycStatus;
    return map;
  }

}