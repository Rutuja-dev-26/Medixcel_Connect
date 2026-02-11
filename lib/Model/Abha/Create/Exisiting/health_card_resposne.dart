/// sCode : 200
/// sMessage : "Health Card fetched successfully"
/// sData : {"content":"iVB","format":"image/png","status_code":200,"request-id":"5cb074f3-ab6b-4fce-96fc-2ff4caa4c0da"}

class HealthCardResposne {
  HealthCardResposne({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  HealthCardResposne.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
HealthCardResposne copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => HealthCardResposne(  sCode: sCode ?? _sCode,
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

/// content : "iVB"
/// format : "image/png"
/// status_code : 200
/// request-id : "5cb074f3-ab6b-4fce-96fc-2ff4caa4c0da"

class SData {
  SData({
      String? content, 
      String? format, 
      num? statusCode, 
      String? requestid,}){
    _content = content;
    _format = format;
    _statusCode = statusCode;
    _requestid = requestid;
}

  SData.fromJson(dynamic json) {
    _content = json['content'];
    _format = json['format'];
    _statusCode = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _content;
  String? _format;
  num? _statusCode;
  String? _requestid;
SData copyWith({  String? content,
  String? format,
  num? statusCode,
  String? requestid,
}) => SData(  content: content ?? _content,
  format: format ?? _format,
  statusCode: statusCode ?? _statusCode,
  requestid: requestid ?? _requestid,
);
  String? get content => _content;
  String? get format => _format;
  num? get statusCode => _statusCode;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['content'] = _content;
    map['format'] = _format;
    map['status_code'] = _statusCode;
    map['request-id'] = _requestid;
    return map;
  }

}