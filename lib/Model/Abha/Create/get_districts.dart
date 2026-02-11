/// sCode : 200
/// sMessage : "Districts fetched successfully"
/// sData : [{"code":603,"name":"NICOBARS"},{"code":632,"name":"NORTH AND MIDDLE ANDAMAN"},{"code":602,"name":"SOUTH ANDAMANS"}]

class GetDistricts {
  GetDistricts({
      num? sCode, 
      String? sMessage, 
      List<SDataDistricts>? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  GetDistricts.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    if (json['sData'] != null) {
      _sData = [];
      json['sData'].forEach((v) {
        _sData?.add(SDataDistricts.fromJson(v));
      });
    }
  }
  num? _sCode;
  String? _sMessage;
  List<SDataDistricts>? _sData;
GetDistricts copyWith({  num? sCode,
  String? sMessage,
  List<SDataDistricts>? sData,
}) => GetDistricts(  sCode: sCode ?? _sCode,
  sMessage: sMessage ?? _sMessage,
  sData: sData ?? _sData,
);
  num? get sCode => _sCode;
  String? get sMessage => _sMessage;
  List<SDataDistricts>? get sData => _sData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sCode'] = _sCode;
    map['sMessage'] = _sMessage;
    if (_sData != null) {
      map['sData'] = _sData?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// code : 603
/// name : "NICOBARS"

class SDataDistricts {
  SDataDistricts({
      num? code, 
      String? name,}){
    _code = code;
    _name = name;
}

  SDataDistricts.fromJson(dynamic json) {
    _code = json['code'];
    _name = json['name'];
  }
  num? _code;
  String? _name;
  SDataDistricts copyWith({  num? code,
  String? name,
}) => SDataDistricts(  code: code ?? _code,
  name: name ?? _name,
);
  num? get code => _code;
  String? get name => _name;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['name'] = _name;
    return map;
  }

}