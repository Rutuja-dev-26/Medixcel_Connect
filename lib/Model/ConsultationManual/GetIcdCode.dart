/// sCode : 200
/// sMessage : "ICD Codes fetched successfully"
/// sData : {"icd_codes":[{"id":"3A01","value":"3A01","description":"Megaloblastic anaemia due to vitamin B12 deficiency","class_sub":"3A01","type":"N","relevance_score":"2"},{"id":"E67.2","value":"E67.2","description":"Megavitamin-B6 syndrome","class_sub":"E67.2","type":"T","relevance_score":"2"},{"id":"K59.3","value":"K59.3","description":"Megacolon, not elsewhere classified","class_sub":"K59.3","type":"T","relevance_score":"2"},{"id":"Q04.5","value":"Q04.5","description":"Megalencephaly","class_sub":"Q04.5","type":"T","relevance_score":"2"},{"id":"3A01.Z","value":"3A01.Z","description":"Megaloblastic anaemia due to vitamin B12 deficiency, unspecified","class_sub":"3A01.","type":"N","relevance_score":"2"},{"id":"5B90.3","value":"5B90.3","description":"MegavitaminB6 syndrome","class_sub":"5B90.","type":"N","relevance_score":"2"},{"id":"B57.31","value":"B57.31","description":"Megaesophagus in Chagas' disease","class_sub":"B57.3","type":"N","relevance_score":"2"},{"id":"B57.32","value":"B57.32","description":"Megacolon in Chagas' disease","class_sub":"B57.3","type":"N","relevance_score":"2"},{"id":"DB11.0","value":"DB11.0","description":"Megaloappendix","class_sub":"DB11.","type":"N","relevance_score":"2"},{"id":"DB32.2","value":"DB32.2","description":"Megacolon","class_sub":"DB32.","type":"N","relevance_score":"2"},{"id":"K23.1*","value":"K23.1*","description":"Megaoesophagus in Chagas disease","class_sub":"K23.1","type":"T","relevance_score":"2"},{"id":"K93.1*","value":"K93.1*","description":"Megacolon in Chagas disease","class_sub":"K93.1","type":"T","relevance_score":"2"},{"id":"LA05.1","value":"LA05.1","description":"Megalencephaly","class_sub":"LA05.","type":"N","relevance_score":"2"},{"id":"LB31.7","value":"LB31.7","description":"Megacystismegaureter","class_sub":"LB31.","type":"N","relevance_score":"2"},{"id":"N28.82","value":"N28.82","description":"Megaloureter","class_sub":"N28.8","type":"N","relevance_score":"2"},{"id":"XM0FD1","value":"XM0FD1","description":"Meglitinide","class_sub":"XM0FD","type":"N","relevance_score":"2"},{"id":"XM2TP0","value":"XM2TP0","description":"Meglumine antimonate","class_sub":"XM2TP","type":"N","relevance_score":"2"},{"id":"XM3344","value":"XM3344","description":"Megestrol and ethinylestradiol","class_sub":"XM334","type":"N","relevance_score":"2"},{"id":"XM44B6","value":"XM44B6","description":"Meglutol","class_sub":"XM44B","type":"N","relevance_score":"2"},{"id":"XM7DW4","value":"XM7DW4","description":"Megahallucinogen","class_sub":"XM7DW","type":"N","relevance_score":"2"}]}

class GetIcdCode {
  GetIcdCode({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  GetIcdCode.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
GetIcdCode copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => GetIcdCode(  sCode: sCode ?? _sCode,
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

/// icd_codes : [{"id":"3A01","value":"3A01","description":"Megaloblastic anaemia due to vitamin B12 deficiency","class_sub":"3A01","type":"N","relevance_score":"2"},{"id":"E67.2","value":"E67.2","description":"Megavitamin-B6 syndrome","class_sub":"E67.2","type":"T","relevance_score":"2"},{"id":"K59.3","value":"K59.3","description":"Megacolon, not elsewhere classified","class_sub":"K59.3","type":"T","relevance_score":"2"},{"id":"Q04.5","value":"Q04.5","description":"Megalencephaly","class_sub":"Q04.5","type":"T","relevance_score":"2"},{"id":"3A01.Z","value":"3A01.Z","description":"Megaloblastic anaemia due to vitamin B12 deficiency, unspecified","class_sub":"3A01.","type":"N","relevance_score":"2"},{"id":"5B90.3","value":"5B90.3","description":"MegavitaminB6 syndrome","class_sub":"5B90.","type":"N","relevance_score":"2"},{"id":"B57.31","value":"B57.31","description":"Megaesophagus in Chagas' disease","class_sub":"B57.3","type":"N","relevance_score":"2"},{"id":"B57.32","value":"B57.32","description":"Megacolon in Chagas' disease","class_sub":"B57.3","type":"N","relevance_score":"2"},{"id":"DB11.0","value":"DB11.0","description":"Megaloappendix","class_sub":"DB11.","type":"N","relevance_score":"2"},{"id":"DB32.2","value":"DB32.2","description":"Megacolon","class_sub":"DB32.","type":"N","relevance_score":"2"},{"id":"K23.1*","value":"K23.1*","description":"Megaoesophagus in Chagas disease","class_sub":"K23.1","type":"T","relevance_score":"2"},{"id":"K93.1*","value":"K93.1*","description":"Megacolon in Chagas disease","class_sub":"K93.1","type":"T","relevance_score":"2"},{"id":"LA05.1","value":"LA05.1","description":"Megalencephaly","class_sub":"LA05.","type":"N","relevance_score":"2"},{"id":"LB31.7","value":"LB31.7","description":"Megacystismegaureter","class_sub":"LB31.","type":"N","relevance_score":"2"},{"id":"N28.82","value":"N28.82","description":"Megaloureter","class_sub":"N28.8","type":"N","relevance_score":"2"},{"id":"XM0FD1","value":"XM0FD1","description":"Meglitinide","class_sub":"XM0FD","type":"N","relevance_score":"2"},{"id":"XM2TP0","value":"XM2TP0","description":"Meglumine antimonate","class_sub":"XM2TP","type":"N","relevance_score":"2"},{"id":"XM3344","value":"XM3344","description":"Megestrol and ethinylestradiol","class_sub":"XM334","type":"N","relevance_score":"2"},{"id":"XM44B6","value":"XM44B6","description":"Meglutol","class_sub":"XM44B","type":"N","relevance_score":"2"},{"id":"XM7DW4","value":"XM7DW4","description":"Megahallucinogen","class_sub":"XM7DW","type":"N","relevance_score":"2"}]

class SData {
  SData({
      List<IcdCodes>? icdCodes,}){
    _icdCodes = icdCodes;
}

  SData.fromJson(dynamic json) {
    if (json['icd_codes'] != null) {
      _icdCodes = [];
      json['icd_codes'].forEach((v) {
        _icdCodes?.add(IcdCodes.fromJson(v));
      });
    }
  }
  List<IcdCodes>? _icdCodes;
SData copyWith({  List<IcdCodes>? icdCodes,
}) => SData(  icdCodes: icdCodes ?? _icdCodes,
);
  List<IcdCodes>? get icdCodes => _icdCodes;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_icdCodes != null) {
      map['icd_codes'] = _icdCodes?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// id : "3A01"
/// value : "3A01"
/// description : "Megaloblastic anaemia due to vitamin B12 deficiency"
/// class_sub : "3A01"
/// type : "N"
/// relevance_score : "2"

class IcdCodes {
  IcdCodes({
      String? id, 
      String? value, 
      String? description, 
      String? classSub, 
      String? type, 
      String? relevanceScore,}){
    _id = id;
    _value = value;
    _description = description;
    _classSub = classSub;
    _type = type;
    _relevanceScore = relevanceScore;
}

  IcdCodes.fromJson(dynamic json) {
    _id = json['id'];
    _value = json['value'];
    _description = json['description'];
    _classSub = json['class_sub'];
    _type = json['type'];
    _relevanceScore = json['relevance_score'];
  }
  String? _id;
  String? _value;
  String? _description;
  String? _classSub;
  String? _type;
  String? _relevanceScore;
IcdCodes copyWith({  String? id,
  String? value,
  String? description,
  String? classSub,
  String? type,
  String? relevanceScore,
}) => IcdCodes(  id: id ?? _id,
  value: value ?? _value,
  description: description ?? _description,
  classSub: classSub ?? _classSub,
  type: type ?? _type,
  relevanceScore: relevanceScore ?? _relevanceScore,
);
  String? get id => _id;
  String? get value => _value;
  String? get description => _description;
  String? get classSub => _classSub;
  String? get type => _type;
  String? get relevanceScore => _relevanceScore;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['value'] = _value;
    map['description'] = _description;
    map['class_sub'] = _classSub;
    map['type'] = _type;
    map['relevance_score'] = _relevanceScore;
    return map;
  }

}