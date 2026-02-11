/// sCode : 200
/// sMessage : "Vitals fetched successfully"
/// sDatas : {"vital_data":[{"iVitalID":"1","is_readonly":"0","vital_short_code":"Temp","sVitalNo":"VTL-1","sVitalName":"Temperature","iOrder":"1","sVitalLabel":"Temperature","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"1","field_no":"FIELD-1","vital_id":"1","field_type_id":"3","field_unit":"F","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"3","is_readonly":"0","vital_short_code":"HR","sVitalNo":"VTL-3","sVitalName":"Pulse","iOrder":"2","sVitalLabel":"Pulse","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"3","field_no":"FIELD-3","vital_id":"3","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"4","is_readonly":"0","vital_short_code":"RR","sVitalNo":"VTL-4","sVitalName":"Respiration Rate","iOrder":"3","sVitalLabel":"Respiration Rate","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"4","field_no":"FIELD-4","vital_id":"4","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"14","is_readonly":"0","vital_short_code":"BP","sVitalNo":"VTL-14","sVitalName":"Blood Pressure","iOrder":"4","sVitalLabel":"Blood Pressure","iNoOfFields":"2","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"14","field_no":"FIELD-14","vital_id":"14","field_type_id":"3","field_unit":"mmHg","separator":"/","field_name":"Number Box"},{"field_id":"15","field_no":"FIELD-15","vital_id":"14","field_type_id":"3","field_unit":"mmHg","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"5","is_readonly":"0","vital_short_code":"Ht","sVitalNo":"VTL-5","sVitalName":"Height","iOrder":"5","sVitalLabel":"Height","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"5","field_no":"FIELD-5","vital_id":"5","field_type_id":"3","field_unit":"cm","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"6","is_readonly":"0","vital_short_code":"Wt","sVitalNo":"VTL-6","sVitalName":"Weight","iOrder":"6","sVitalLabel":"Weight","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"6","field_no":"FIELD-6","vital_id":"6","field_type_id":"3","field_unit":"kg","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"11","is_readonly":"0","vital_short_code":"BMI","sVitalNo":"VTL-11","sVitalName":"BMI","iOrder":"7","sVitalLabel":"BMI","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"11","field_no":"FIELD-11","vital_id":"11","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"13","is_readonly":"0","vital_short_code":"RBS","sVitalNo":"VTL-13","sVitalName":"Random Blood Sugar","iOrder":"8","sVitalLabel":"Random Blood Sugar","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"13","field_no":"FIELD-13","vital_id":"13","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]}],"vital_formulas":[{"sFormula":"{FIELD-11}={FIELD-6}/(({FIELD-5} / 100) * ({FIELD-5} / 100))"}]}

class GetVitals {
  GetVitals({
      num? sCode, 
      String? sMessage, 
      SDatas? sDatas,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sDatas = sDatas;
}

  GetVitals.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sDatas = json['sDatas'] != null ? SDatas.fromJson(json['sDatas']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SDatas? _sDatas;
GetVitals copyWith({  num? sCode,
  String? sMessage,
  SDatas? sDatas,
}) => GetVitals(  sCode: sCode ?? _sCode,
  sMessage: sMessage ?? _sMessage,
  sDatas: sDatas ?? _sDatas,
);
  num? get sCode => _sCode;
  String? get sMessage => _sMessage;
  SDatas? get sDatas => _sDatas;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sCode'] = _sCode;
    map['sMessage'] = _sMessage;
    if (_sDatas != null) {
      map['sDatas'] = _sDatas?.toJson();
    }
    return map;
  }

}

/// vital_data : [{"iVitalID":"1","is_readonly":"0","vital_short_code":"Temp","sVitalNo":"VTL-1","sVitalName":"Temperature","iOrder":"1","sVitalLabel":"Temperature","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"1","field_no":"FIELD-1","vital_id":"1","field_type_id":"3","field_unit":"F","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"3","is_readonly":"0","vital_short_code":"HR","sVitalNo":"VTL-3","sVitalName":"Pulse","iOrder":"2","sVitalLabel":"Pulse","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"3","field_no":"FIELD-3","vital_id":"3","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"4","is_readonly":"0","vital_short_code":"RR","sVitalNo":"VTL-4","sVitalName":"Respiration Rate","iOrder":"3","sVitalLabel":"Respiration Rate","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"4","field_no":"FIELD-4","vital_id":"4","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"14","is_readonly":"0","vital_short_code":"BP","sVitalNo":"VTL-14","sVitalName":"Blood Pressure","iOrder":"4","sVitalLabel":"Blood Pressure","iNoOfFields":"2","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"14","field_no":"FIELD-14","vital_id":"14","field_type_id":"3","field_unit":"mmHg","separator":"/","field_name":"Number Box"},{"field_id":"15","field_no":"FIELD-15","vital_id":"14","field_type_id":"3","field_unit":"mmHg","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"5","is_readonly":"0","vital_short_code":"Ht","sVitalNo":"VTL-5","sVitalName":"Height","iOrder":"5","sVitalLabel":"Height","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"5","field_no":"FIELD-5","vital_id":"5","field_type_id":"3","field_unit":"cm","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"6","is_readonly":"0","vital_short_code":"Wt","sVitalNo":"VTL-6","sVitalName":"Weight","iOrder":"6","sVitalLabel":"Weight","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"6","field_no":"FIELD-6","vital_id":"6","field_type_id":"3","field_unit":"kg","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"11","is_readonly":"0","vital_short_code":"BMI","sVitalNo":"VTL-11","sVitalName":"BMI","iOrder":"7","sVitalLabel":"BMI","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"11","field_no":"FIELD-11","vital_id":"11","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]},{"iVitalID":"13","is_readonly":"0","vital_short_code":"RBS","sVitalNo":"VTL-13","sVitalName":"Random Blood Sugar","iOrder":"8","sVitalLabel":"Random Blood Sugar","iNoOfFields":"1","iIsOutOfRangeAlertEnable":"0","iIsGraphSupported":"0","fields":[{"field_id":"13","field_no":"FIELD-13","vital_id":"13","field_type_id":"3","field_unit":"","separator":"No Separator","field_name":"Number Box"}]}]
/// vital_formulas : [{"sFormula":"{FIELD-11}={FIELD-6}/(({FIELD-5} / 100) * ({FIELD-5} / 100))"}]

class SDatas {
  SDatas({
      List<VitalData>? vitalData, 
      List<VitalFormulas>? vitalFormulas,}){
    _vitalData = vitalData;
    _vitalFormulas = vitalFormulas;
}

  SDatas.fromJson(dynamic json) {
    if (json['vital_data'] != null) {
      _vitalData = [];
      json['vital_data'].forEach((v) {
        _vitalData?.add(VitalData.fromJson(v));
      });
    }
    if (json['vital_formulas'] != null) {
      _vitalFormulas = [];
      json['vital_formulas'].forEach((v) {
        _vitalFormulas?.add(VitalFormulas.fromJson(v));
      });
    }
  }
  List<VitalData>? _vitalData;
  List<VitalFormulas>? _vitalFormulas;
SDatas copyWith({  List<VitalData>? vitalData,
  List<VitalFormulas>? vitalFormulas,
}) => SDatas(  vitalData: vitalData ?? _vitalData,
  vitalFormulas: vitalFormulas ?? _vitalFormulas,
);
  List<VitalData>? get vitalData => _vitalData;
  List<VitalFormulas>? get vitalFormulas => _vitalFormulas;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_vitalData != null) {
      map['vital_data'] = _vitalData?.map((v) => v.toJson()).toList();
    }
    if (_vitalFormulas != null) {
      map['vital_formulas'] = _vitalFormulas?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// sFormula : "{FIELD-11}={FIELD-6}/(({FIELD-5} / 100) * ({FIELD-5} / 100))"

class VitalFormulas {
  VitalFormulas({
      String? sFormula,}){
    _sFormula = sFormula;
}

  VitalFormulas.fromJson(dynamic json) {
    _sFormula = json['sFormula'];
  }
  String? _sFormula;
VitalFormulas copyWith({  String? sFormula,
}) => VitalFormulas(  sFormula: sFormula ?? _sFormula,
);
  String? get sFormula => _sFormula;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sFormula'] = _sFormula;
    return map;
  }

}

/// iVitalID : "1"
/// is_readonly : "0"
/// vital_short_code : "Temp"
/// sVitalNo : "VTL-1"
/// sVitalName : "Temperature"
/// iOrder : "1"
/// sVitalLabel : "Temperature"
/// iNoOfFields : "1"
/// iIsOutOfRangeAlertEnable : "0"
/// iIsGraphSupported : "0"
/// fields : [{"field_id":"1","field_no":"FIELD-1","vital_id":"1","field_type_id":"3","field_unit":"F","separator":"No Separator","field_name":"Number Box"}]

class VitalData {
  VitalData({
      String? iVitalID, 
      String? isReadonly, 
      String? vitalShortCode, 
      String? sVitalNo, 
      String? sVitalName, 
      String? iOrder, 
      String? sVitalLabel, 
      String? iNoOfFields, 
      String? iIsOutOfRangeAlertEnable, 
      String? iIsGraphSupported, 
      List<Fields>? fields,}){
    _iVitalID = iVitalID;
    _isReadonly = isReadonly;
    _vitalShortCode = vitalShortCode;
    _sVitalNo = sVitalNo;
    _sVitalName = sVitalName;
    _iOrder = iOrder;
    _sVitalLabel = sVitalLabel;
    _iNoOfFields = iNoOfFields;
    _iIsOutOfRangeAlertEnable = iIsOutOfRangeAlertEnable;
    _iIsGraphSupported = iIsGraphSupported;
    _fields = fields;
}

  VitalData.fromJson(dynamic json) {
    _iVitalID = json['iVitalID'];
    _isReadonly = json['is_readonly'];
    _vitalShortCode = json['vital_short_code'];
    _sVitalNo = json['sVitalNo'];
    _sVitalName = json['sVitalName'];
    _iOrder = json['iOrder'];
    _sVitalLabel = json['sVitalLabel'];
    _iNoOfFields = json['iNoOfFields'];
    _iIsOutOfRangeAlertEnable = json['iIsOutOfRangeAlertEnable'];
    _iIsGraphSupported = json['iIsGraphSupported'];
    if (json['fields'] != null) {
      _fields = [];
      json['fields'].forEach((v) {
        _fields?.add(Fields.fromJson(v));
      });
    }
  }
  String? _iVitalID;
  String? _isReadonly;
  String? _vitalShortCode;
  String? _sVitalNo;
  String? _sVitalName;
  String? _iOrder;
  String? _sVitalLabel;
  String? _iNoOfFields;
  String? _iIsOutOfRangeAlertEnable;
  String? _iIsGraphSupported;
  List<Fields>? _fields;
VitalData copyWith({  String? iVitalID,
  String? isReadonly,
  String? vitalShortCode,
  String? sVitalNo,
  String? sVitalName,
  String? iOrder,
  String? sVitalLabel,
  String? iNoOfFields,
  String? iIsOutOfRangeAlertEnable,
  String? iIsGraphSupported,
  List<Fields>? fields,
}) => VitalData(  iVitalID: iVitalID ?? _iVitalID,
  isReadonly: isReadonly ?? _isReadonly,
  vitalShortCode: vitalShortCode ?? _vitalShortCode,
  sVitalNo: sVitalNo ?? _sVitalNo,
  sVitalName: sVitalName ?? _sVitalName,
  iOrder: iOrder ?? _iOrder,
  sVitalLabel: sVitalLabel ?? _sVitalLabel,
  iNoOfFields: iNoOfFields ?? _iNoOfFields,
  iIsOutOfRangeAlertEnable: iIsOutOfRangeAlertEnable ?? _iIsOutOfRangeAlertEnable,
  iIsGraphSupported: iIsGraphSupported ?? _iIsGraphSupported,
  fields: fields ?? _fields,
);
  String? get iVitalID => _iVitalID;
  String? get isReadonly => _isReadonly;
  String? get vitalShortCode => _vitalShortCode;
  String? get sVitalNo => _sVitalNo;
  String? get sVitalName => _sVitalName;
  String? get iOrder => _iOrder;
  String? get sVitalLabel => _sVitalLabel;
  String? get iNoOfFields => _iNoOfFields;
  String? get iIsOutOfRangeAlertEnable => _iIsOutOfRangeAlertEnable;
  String? get iIsGraphSupported => _iIsGraphSupported;
  List<Fields>? get fields => _fields;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iVitalID'] = _iVitalID;
    map['is_readonly'] = _isReadonly;
    map['vital_short_code'] = _vitalShortCode;
    map['sVitalNo'] = _sVitalNo;
    map['sVitalName'] = _sVitalName;
    map['iOrder'] = _iOrder;
    map['sVitalLabel'] = _sVitalLabel;
    map['iNoOfFields'] = _iNoOfFields;
    map['iIsOutOfRangeAlertEnable'] = _iIsOutOfRangeAlertEnable;
    map['iIsGraphSupported'] = _iIsGraphSupported;
    if (_fields != null) {
      map['fields'] = _fields?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// field_id : "1"
/// field_no : "FIELD-1"
/// vital_id : "1"
/// field_type_id : "3"
/// field_unit : "F"
/// separator : "No Separator"
/// field_name : "Number Box"

class Fields {
  Fields({
      String? fieldId, 
      String? fieldNo, 
      String? vitalId, 
      String? fieldTypeId, 
      String? fieldUnit, 
      String? separator, 
      String? fieldName,}){
    _fieldId = fieldId;
    _fieldNo = fieldNo;
    _vitalId = vitalId;
    _fieldTypeId = fieldTypeId;
    _fieldUnit = fieldUnit;
    _separator = separator;
    _fieldName = fieldName;
}

  Fields.fromJson(dynamic json) {
    _fieldId = json['field_id'];
    _fieldNo = json['field_no'];
    _vitalId = json['vital_id'];
    _fieldTypeId = json['field_type_id'];
    _fieldUnit = json['field_unit'];
    _separator = json['separator'];
    _fieldName = json['field_name'];
  }
  String? _fieldId;
  String? _fieldNo;
  String? _vitalId;
  String? _fieldTypeId;
  String? _fieldUnit;
  String? _separator;
  String? _fieldName;
Fields copyWith({  String? fieldId,
  String? fieldNo,
  String? vitalId,
  String? fieldTypeId,
  String? fieldUnit,
  String? separator,
  String? fieldName,
}) => Fields(  fieldId: fieldId ?? _fieldId,
  fieldNo: fieldNo ?? _fieldNo,
  vitalId: vitalId ?? _vitalId,
  fieldTypeId: fieldTypeId ?? _fieldTypeId,
  fieldUnit: fieldUnit ?? _fieldUnit,
  separator: separator ?? _separator,
  fieldName: fieldName ?? _fieldName,
);
  String? get fieldId => _fieldId;
  String? get fieldNo => _fieldNo;
  String? get vitalId => _vitalId;
  String? get fieldTypeId => _fieldTypeId;
  String? get fieldUnit => _fieldUnit;
  String? get separator => _separator;
  String? get fieldName => _fieldName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['field_id'] = _fieldId;
    map['field_no'] = _fieldNo;
    map['vital_id'] = _vitalId;
    map['field_type_id'] = _fieldTypeId;
    map['field_unit'] = _fieldUnit;
    map['separator'] = _separator;
    map['field_name'] = _fieldName;
    return map;
  }

}