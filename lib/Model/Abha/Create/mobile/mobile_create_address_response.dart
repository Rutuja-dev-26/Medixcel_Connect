/// sCode : 200
/// sMessage : "ABHA address created successfully"
/// sData : {"txnId":"51e12ad0-69bd-404f-8a43-c8825de6e3c1","message":"ABHA Address Created Successfully","phrDetails":{"firstName":"rohit","middleName":"","lastName":"chavan","fullName":"rohit chavan","dayOfBirth":"14","monthOfBirth":"04","yearOfBirth":"2000","dateOfBirth":"14-04-2000","gender":"M","email":"chavanrohit1993@gmail.com","mobile":"9892444953","address":"Mumbai","stateName":"MAHARASHTRA","districtName":"MUMBAI","pinCode":"400709","abhaAddress":["rohitchavan1112@sbx","rohitchavan0414@sbx"],"stateCode":"27","districtCode":"482"},"tokens":{"token":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiZ2VuZGVyIjoiTSIsInR5cCI6IlRyYW5zYWN0aW9uIiwiaGVhbHRoSWROdW1iZXIiOm51bGwsImFiaGFBZGRyZXNzIjoicm9oaXRjaGF2YW4wNDE0QHNieCIsIm1vbnRoT2ZCaXJ0aCI6IjA0Iiwic3RhdGVOYW1lIjoiTUFIQVJBU0hUUkEiLCJkYXlPZkJpcnRoIjoiMTQiLCJwaHJNb2JpbGUiOiI5ODkyNDQ0OTUzIiwiZXhwIjoxNzQ0Mjg0MTY0LCJpYXQiOjE3NDQyODIzNjQsInBockFkZHJlc3MiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiZW1haWwiOiJjaGF2YW5yb2hpdDE5OTNAZ21haWwuY29tIiwibG9naW5TdWJqZWN0IjoiTU9CSUxFX0xPR0lOIiwieWVhck9mQmlydGgiOiIyMDAwIiwiaXNLeWNWZXJpZmllZCI6IlBFTkRJTkciLCJwaW5jb2RlIjoiNDAwNzA5IiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInJlcXVlc3RlcklkIjoiUEhSLVdFQiIsImRpc3RyaWN0TmFtZSI6Ik1VTUJBSSIsIm1vYmlsZSI6Ijk4OTI0NDQ5NTMiLCJmdWxsTmFtZSI6InJvaGl0IGNoYXZhbiIsImFkZHJlc3NMaW5lIjoiTXVtYmFpIiwic3lzdGVtIjoiQUJIQS1BIiwidHhuSWQiOiI1MWUxMmFkMC02OWJkLTQwNGYtOGE0My1jODgyNWRlNmUzYzEifQ.ER-HEX9aqa3cadjISH9rtli0kjqN_LTqi3_OpZMWN2hsYmyri88w-hP5xnNQ_v97IkoouwjMA302uTj_UvY17g-PWJ8_vsRvXequOfkSw60Cev0KKxl6nyfwobbl9OilIoC_Eyt8WZCeLCL-0poBJJQo_DSbSBVlulOjs9S5qwxuxDPUcohVhXoGuEWQvPpek34So_uBAp1_cyKjo34wHSf7Am-1_ZAZaAeyfKuRVQKDxeaLcJxpznQHNYqwWU9FC06zoP9SHnc0Bx9VxQimZp54yk-PYHSm8426NPF59Ls0WNRVjosXFIWSc7dVmC8pw8UolGQk80ZPCF02RH5ghQ","expiresIn":1800,"refreshToken":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInN5c3RlbSI6IkFCSEEtQUREUkVTUy1OIiwidHlwIjoiUmVmcmVzaCIsImV4cCI6MTc0NTU3ODM2NCwiaWF0IjoxNzQ0MjgyMzY0LCJsb2dpblN1YmplY3QiOiJNT0JJTEVfTE9HSU4ifQ.yfD_p2pcP4ckDGtGCnT2JQU6j8WL0wHG8i_Zd7LHeD5iz_q33sLC2HwFVlh02M66mvviH_NuZCLqE9tOV4qd3W_W5yDPpo_31MbQ2pM3siHWPy6eVgDHLeRGdWZC-RbOf3wLedTP8Zo-Y2Q3HswCnYA61DU58A6__XoLZdN-G4HUuwqAmydMhh23cF5jgUZi7CkvVsK85R8LFBQ_MIgv-zP4gf2B5H2mHSxhv2GUDC7X4y2uj_IsG0ob5cNMuhQIi1fjwfjFAvDjnTkpVs12IlYHwHRmzMGmFvIFKZgbvZGFubq5BUQHdRATJWaTA6uaRJ4aCEn1_6qQW41734jkkQ","refreshExpiresIn":1296000,"switchProfileEnabled":true},"status_code":200,"tracking_id":"cb8da7e1-4e0e-446d-acd2-19894dcbb567"}

class MobileCreateAddressResponse {
  MobileCreateAddressResponse({
    num? sCode,
    String? sMessage,
    SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
  }

  MobileCreateAddressResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
  MobileCreateAddressResponse copyWith({  num? sCode,
    String? sMessage,
    SData? sData,
  }) => MobileCreateAddressResponse(  sCode: sCode ?? _sCode,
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

/// txnId : "51e12ad0-69bd-404f-8a43-c8825de6e3c1"
/// message : "ABHA Address Created Successfully"
/// phrDetails : {"firstName":"rohit","middleName":"","lastName":"chavan","fullName":"rohit chavan","dayOfBirth":"14","monthOfBirth":"04","yearOfBirth":"2000","dateOfBirth":"14-04-2000","gender":"M","email":"chavanrohit1993@gmail.com","mobile":"9892444953","address":"Mumbai","stateName":"MAHARASHTRA","districtName":"MUMBAI","pinCode":"400709","abhaAddress":["rohitchavan1112@sbx","rohitchavan0414@sbx"],"stateCode":"27","districtCode":"482"}
/// tokens : {"token":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiZ2VuZGVyIjoiTSIsInR5cCI6IlRyYW5zYWN0aW9uIiwiaGVhbHRoSWROdW1iZXIiOm51bGwsImFiaGFBZGRyZXNzIjoicm9oaXRjaGF2YW4wNDE0QHNieCIsIm1vbnRoT2ZCaXJ0aCI6IjA0Iiwic3RhdGVOYW1lIjoiTUFIQVJBU0hUUkEiLCJkYXlPZkJpcnRoIjoiMTQiLCJwaHJNb2JpbGUiOiI5ODkyNDQ0OTUzIiwiZXhwIjoxNzQ0Mjg0MTY0LCJpYXQiOjE3NDQyODIzNjQsInBockFkZHJlc3MiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiZW1haWwiOiJjaGF2YW5yb2hpdDE5OTNAZ21haWwuY29tIiwibG9naW5TdWJqZWN0IjoiTU9CSUxFX0xPR0lOIiwieWVhck9mQmlydGgiOiIyMDAwIiwiaXNLeWNWZXJpZmllZCI6IlBFTkRJTkciLCJwaW5jb2RlIjoiNDAwNzA5IiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInJlcXVlc3RlcklkIjoiUEhSLVdFQiIsImRpc3RyaWN0TmFtZSI6Ik1VTUJBSSIsIm1vYmlsZSI6Ijk4OTI0NDQ5NTMiLCJmdWxsTmFtZSI6InJvaGl0IGNoYXZhbiIsImFkZHJlc3NMaW5lIjoiTXVtYmFpIiwic3lzdGVtIjoiQUJIQS1BIiwidHhuSWQiOiI1MWUxMmFkMC02OWJkLTQwNGYtOGE0My1jODgyNWRlNmUzYzEifQ.ER-HEX9aqa3cadjISH9rtli0kjqN_LTqi3_OpZMWN2hsYmyri88w-hP5xnNQ_v97IkoouwjMA302uTj_UvY17g-PWJ8_vsRvXequOfkSw60Cev0KKxl6nyfwobbl9OilIoC_Eyt8WZCeLCL-0poBJJQo_DSbSBVlulOjs9S5qwxuxDPUcohVhXoGuEWQvPpek34So_uBAp1_cyKjo34wHSf7Am-1_ZAZaAeyfKuRVQKDxeaLcJxpznQHNYqwWU9FC06zoP9SHnc0Bx9VxQimZp54yk-PYHSm8426NPF59Ls0WNRVjosXFIWSc7dVmC8pw8UolGQk80ZPCF02RH5ghQ","expiresIn":1800,"refreshToken":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInN5c3RlbSI6IkFCSEEtQUREUkVTUy1OIiwidHlwIjoiUmVmcmVzaCIsImV4cCI6MTc0NTU3ODM2NCwiaWF0IjoxNzQ0MjgyMzY0LCJsb2dpblN1YmplY3QiOiJNT0JJTEVfTE9HSU4ifQ.yfD_p2pcP4ckDGtGCnT2JQU6j8WL0wHG8i_Zd7LHeD5iz_q33sLC2HwFVlh02M66mvviH_NuZCLqE9tOV4qd3W_W5yDPpo_31MbQ2pM3siHWPy6eVgDHLeRGdWZC-RbOf3wLedTP8Zo-Y2Q3HswCnYA61DU58A6__XoLZdN-G4HUuwqAmydMhh23cF5jgUZi7CkvVsK85R8LFBQ_MIgv-zP4gf2B5H2mHSxhv2GUDC7X4y2uj_IsG0ob5cNMuhQIi1fjwfjFAvDjnTkpVs12IlYHwHRmzMGmFvIFKZgbvZGFubq5BUQHdRATJWaTA6uaRJ4aCEn1_6qQW41734jkkQ","refreshExpiresIn":1296000,"switchProfileEnabled":true}
/// status_code : 200
/// tracking_id : "cb8da7e1-4e0e-446d-acd2-19894dcbb567"

class SData {
  SData({
    String? txnId,
    String? message,
    PhrDetails? phrDetails,
    Tokens? tokens,
    num? statusCode,
    String? trackingId,}){
    _txnId = txnId;
    _message = message;
    _phrDetails = phrDetails;
    _tokens = tokens;
    _statusCode = statusCode;
    _trackingId = trackingId;
  }

  SData.fromJson(dynamic json) {
    _txnId = json['txnId'];
    _message = json['message'];
    _phrDetails = json['phrDetails'] != null ? PhrDetails.fromJson(json['phrDetails']) : null;
    _tokens = json['tokens'] != null ? Tokens.fromJson(json['tokens']) : null;
    _statusCode = json['status_code'];
    _trackingId = json['tracking_id'];
  }
  String? _txnId;
  String? _message;
  PhrDetails? _phrDetails;
  Tokens? _tokens;
  num? _statusCode;
  String? _trackingId;
  SData copyWith({  String? txnId,
    String? message,
    PhrDetails? phrDetails,
    Tokens? tokens,
    num? statusCode,
    String? trackingId,
  }) => SData(  txnId: txnId ?? _txnId,
    message: message ?? _message,
    phrDetails: phrDetails ?? _phrDetails,
    tokens: tokens ?? _tokens,
    statusCode: statusCode ?? _statusCode,
    trackingId: trackingId ?? _trackingId,
  );
  String? get txnId => _txnId;
  String? get message => _message;
  PhrDetails? get phrDetails => _phrDetails;
  Tokens? get tokens => _tokens;
  num? get statusCode => _statusCode;
  String? get trackingId => _trackingId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['txnId'] = _txnId;
    map['message'] = _message;
    if (_phrDetails != null) {
      map['phrDetails'] = _phrDetails?.toJson();
    }
    if (_tokens != null) {
      map['tokens'] = _tokens?.toJson();
    }
    map['status_code'] = _statusCode;
    map['tracking_id'] = _trackingId;
    return map;
  }

}

/// token : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiZ2VuZGVyIjoiTSIsInR5cCI6IlRyYW5zYWN0aW9uIiwiaGVhbHRoSWROdW1iZXIiOm51bGwsImFiaGFBZGRyZXNzIjoicm9oaXRjaGF2YW4wNDE0QHNieCIsIm1vbnRoT2ZCaXJ0aCI6IjA0Iiwic3RhdGVOYW1lIjoiTUFIQVJBU0hUUkEiLCJkYXlPZkJpcnRoIjoiMTQiLCJwaHJNb2JpbGUiOiI5ODkyNDQ0OTUzIiwiZXhwIjoxNzQ0Mjg0MTY0LCJpYXQiOjE3NDQyODIzNjQsInBockFkZHJlc3MiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiZW1haWwiOiJjaGF2YW5yb2hpdDE5OTNAZ21haWwuY29tIiwibG9naW5TdWJqZWN0IjoiTU9CSUxFX0xPR0lOIiwieWVhck9mQmlydGgiOiIyMDAwIiwiaXNLeWNWZXJpZmllZCI6IlBFTkRJTkciLCJwaW5jb2RlIjoiNDAwNzA5IiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInJlcXVlc3RlcklkIjoiUEhSLVdFQiIsImRpc3RyaWN0TmFtZSI6Ik1VTUJBSSIsIm1vYmlsZSI6Ijk4OTI0NDQ5NTMiLCJmdWxsTmFtZSI6InJvaGl0IGNoYXZhbiIsImFkZHJlc3NMaW5lIjoiTXVtYmFpIiwic3lzdGVtIjoiQUJIQS1BIiwidHhuSWQiOiI1MWUxMmFkMC02OWJkLTQwNGYtOGE0My1jODgyNWRlNmUzYzEifQ.ER-HEX9aqa3cadjISH9rtli0kjqN_LTqi3_OpZMWN2hsYmyri88w-hP5xnNQ_v97IkoouwjMA302uTj_UvY17g-PWJ8_vsRvXequOfkSw60Cev0KKxl6nyfwobbl9OilIoC_Eyt8WZCeLCL-0poBJJQo_DSbSBVlulOjs9S5qwxuxDPUcohVhXoGuEWQvPpek34So_uBAp1_cyKjo34wHSf7Am-1_ZAZaAeyfKuRVQKDxeaLcJxpznQHNYqwWU9FC06zoP9SHnc0Bx9VxQimZp54yk-PYHSm8426NPF59Ls0WNRVjosXFIWSc7dVmC8pw8UolGQk80ZPCF02RH5ghQ"
/// expiresIn : 1800
/// refreshToken : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiJyb2hpdGNoYXZhbjA0MTRAc2J4IiwiY2xpZW50SWQiOiJQVFBMXzE2MjY5OCIsInN5c3RlbSI6IkFCSEEtQUREUkVTUy1OIiwidHlwIjoiUmVmcmVzaCIsImV4cCI6MTc0NTU3ODM2NCwiaWF0IjoxNzQ0MjgyMzY0LCJsb2dpblN1YmplY3QiOiJNT0JJTEVfTE9HSU4ifQ.yfD_p2pcP4ckDGtGCnT2JQU6j8WL0wHG8i_Zd7LHeD5iz_q33sLC2HwFVlh02M66mvviH_NuZCLqE9tOV4qd3W_W5yDPpo_31MbQ2pM3siHWPy6eVgDHLeRGdWZC-RbOf3wLedTP8Zo-Y2Q3HswCnYA61DU58A6__XoLZdN-G4HUuwqAmydMhh23cF5jgUZi7CkvVsK85R8LFBQ_MIgv-zP4gf2B5H2mHSxhv2GUDC7X4y2uj_IsG0ob5cNMuhQIi1fjwfjFAvDjnTkpVs12IlYHwHRmzMGmFvIFKZgbvZGFubq5BUQHdRATJWaTA6uaRJ4aCEn1_6qQW41734jkkQ"
/// refreshExpiresIn : 1296000
/// switchProfileEnabled : true

class Tokens {
  Tokens({
    String? token,
    num? expiresIn,
    String? refreshToken,
    num? refreshExpiresIn,
    bool? switchProfileEnabled,}){
    _token = token;
    _expiresIn = expiresIn;
    _refreshToken = refreshToken;
    _refreshExpiresIn = refreshExpiresIn;
    _switchProfileEnabled = switchProfileEnabled;
  }

  Tokens.fromJson(dynamic json) {
    _token = json['token'];
    _expiresIn = json['expiresIn'];
    _refreshToken = json['refreshToken'];
    _refreshExpiresIn = json['refreshExpiresIn'];
    _switchProfileEnabled = json['switchProfileEnabled'];
  }
  String? _token;
  num? _expiresIn;
  String? _refreshToken;
  num? _refreshExpiresIn;
  bool? _switchProfileEnabled;
  Tokens copyWith({  String? token,
    num? expiresIn,
    String? refreshToken,
    num? refreshExpiresIn,
    bool? switchProfileEnabled,
  }) => Tokens(  token: token ?? _token,
    expiresIn: expiresIn ?? _expiresIn,
    refreshToken: refreshToken ?? _refreshToken,
    refreshExpiresIn: refreshExpiresIn ?? _refreshExpiresIn,
    switchProfileEnabled: switchProfileEnabled ?? _switchProfileEnabled,
  );
  String? get token => _token;
  num? get expiresIn => _expiresIn;
  String? get refreshToken => _refreshToken;
  num? get refreshExpiresIn => _refreshExpiresIn;
  bool? get switchProfileEnabled => _switchProfileEnabled;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['token'] = _token;
    map['expiresIn'] = _expiresIn;
    map['refreshToken'] = _refreshToken;
    map['refreshExpiresIn'] = _refreshExpiresIn;
    map['switchProfileEnabled'] = _switchProfileEnabled;
    return map;
  }

}

/// firstName : "rohit"
/// middleName : ""
/// lastName : "chavan"
/// fullName : "rohit chavan"
/// dayOfBirth : "14"
/// monthOfBirth : "04"
/// yearOfBirth : "2000"
/// dateOfBirth : "14-04-2000"
/// gender : "M"
/// email : "chavanrohit1993@gmail.com"
/// mobile : "9892444953"
/// address : "Mumbai"
/// stateName : "MAHARASHTRA"
/// districtName : "MUMBAI"
/// pinCode : "400709"
/// abhaAddress : ["rohitchavan1112@sbx","rohitchavan0414@sbx"]
/// stateCode : "27"
/// districtCode : "482"

class PhrDetails {
  PhrDetails({
    String? firstName,
    String? middleName,
    String? lastName,
    String? fullName,
    String? dayOfBirth,
    String? monthOfBirth,
    String? yearOfBirth,
    String? dateOfBirth,
    String? gender,
    String? email,
    String? mobile,
    String? address,
    String? stateName,
    String? districtName,
    String? pinCode,
    List<String>? abhaAddress,
    String? stateCode,
    String? districtCode,}){
    _firstName = firstName;
    _middleName = middleName;
    _lastName = lastName;
    _fullName = fullName;
    _dayOfBirth = dayOfBirth;
    _monthOfBirth = monthOfBirth;
    _yearOfBirth = yearOfBirth;
    _dateOfBirth = dateOfBirth;
    _gender = gender;
    _email = email;
    _mobile = mobile;
    _address = address;
    _stateName = stateName;
    _districtName = districtName;
    _pinCode = pinCode;
    _abhaAddress = abhaAddress;
    _stateCode = stateCode;
    _districtCode = districtCode;
  }

  PhrDetails.fromJson(dynamic json) {
    _firstName = json['firstName'];
    _middleName = json['middleName'];
    _lastName = json['lastName'];
    _fullName = json['fullName'];
    _dayOfBirth = json['dayOfBirth'];
    _monthOfBirth = json['monthOfBirth'];
    _yearOfBirth = json['yearOfBirth'];
    _dateOfBirth = json['dateOfBirth'];
    _gender = json['gender'];
    _email = json['email'];
    _mobile = json['mobile'];
    _address = json['address'];
    _stateName = json['stateName'];
    _districtName = json['districtName'];
    _pinCode = json['pinCode'];
    _abhaAddress = json['abhaAddress'] != null ? json['abhaAddress'].cast<String>() : [];
    _stateCode = json['stateCode'];
    _districtCode = json['districtCode'];
  }
  String? _firstName;
  String? _middleName;
  String? _lastName;
  String? _fullName;
  String? _dayOfBirth;
  String? _monthOfBirth;
  String? _yearOfBirth;
  String? _dateOfBirth;
  String? _gender;
  String? _email;
  String? _mobile;
  String? _address;
  String? _stateName;
  String? _districtName;
  String? _pinCode;
  List<String>? _abhaAddress;
  String? _stateCode;
  String? _districtCode;
  PhrDetails copyWith({  String? firstName,
    String? middleName,
    String? lastName,
    String? fullName,
    String? dayOfBirth,
    String? monthOfBirth,
    String? yearOfBirth,
    String? dateOfBirth,
    String? gender,
    String? email,
    String? mobile,
    String? address,
    String? stateName,
    String? districtName,
    String? pinCode,
    List<String>? abhaAddress,
    String? stateCode,
    String? districtCode,
  }) => PhrDetails(  firstName: firstName ?? _firstName,
    middleName: middleName ?? _middleName,
    lastName: lastName ?? _lastName,
    fullName: fullName ?? _fullName,
    dayOfBirth: dayOfBirth ?? _dayOfBirth,
    monthOfBirth: monthOfBirth ?? _monthOfBirth,
    yearOfBirth: yearOfBirth ?? _yearOfBirth,
    dateOfBirth: dateOfBirth ?? _dateOfBirth,
    gender: gender ?? _gender,
    email: email ?? _email,
    mobile: mobile ?? _mobile,
    address: address ?? _address,
    stateName: stateName ?? _stateName,
    districtName: districtName ?? _districtName,
    pinCode: pinCode ?? _pinCode,
    abhaAddress: abhaAddress ?? _abhaAddress,
    stateCode: stateCode ?? _stateCode,
    districtCode: districtCode ?? _districtCode,
  );
  String? get firstName => _firstName;
  String? get middleName => _middleName;
  String? get lastName => _lastName;
  String? get fullName => _fullName;
  String? get dayOfBirth => _dayOfBirth;
  String? get monthOfBirth => _monthOfBirth;
  String? get yearOfBirth => _yearOfBirth;
  String? get dateOfBirth => _dateOfBirth;
  String? get gender => _gender;
  String? get email => _email;
  String? get mobile => _mobile;
  String? get address => _address;
  String? get stateName => _stateName;
  String? get districtName => _districtName;
  String? get pinCode => _pinCode;
  List<String>? get abhaAddress => _abhaAddress;
  String? get stateCode => _stateCode;
  String? get districtCode => _districtCode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['firstName'] = _firstName;
    map['middleName'] = _middleName;
    map['lastName'] = _lastName;
    map['fullName'] = _fullName;
    map['dayOfBirth'] = _dayOfBirth;
    map['monthOfBirth'] = _monthOfBirth;
    map['yearOfBirth'] = _yearOfBirth;
    map['dateOfBirth'] = _dateOfBirth;
    map['gender'] = _gender;
    map['email'] = _email;
    map['mobile'] = _mobile;
    map['address'] = _address;
    map['stateName'] = _stateName;
    map['districtName'] = _districtName;
    map['pinCode'] = _pinCode;
    map['abhaAddress'] = _abhaAddress;
    map['stateCode'] = _stateCode;
    map['districtCode'] = _districtCode;
    return map;
  }

}