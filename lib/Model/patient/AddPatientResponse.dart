/// sCode : 200
/// sMessage : "Patient added successfully"
/// sData : {"patient_id":5005,"patient_no":"TH-A01-AAA4985","patient_no_last_four_digits":"4985"}

class AddPatientResponse {
  AddPatientResponse({
    num? sCode,
    String? sMessage,
    SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
  }

  AddPatientResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
  AddPatientResponse copyWith({  num? sCode,
    String? sMessage,
    SData? sData,
  }) => AddPatientResponse(  sCode: sCode ?? _sCode,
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

/// patient_id : 5005
/// patient_no : "TH-A01-AAA4985"
/// patient_no_last_four_digits : "4985"

class SData {
  SData({
    num? patientId,
    String? patientNo,
    String? patientNoLastFourDigits,}){
    _patientId = patientId;
    _patientNo = patientNo;
    _patientNoLastFourDigits = patientNoLastFourDigits;
  }

  SData.fromJson(dynamic json) {
    _patientId = json['patient_id'];
    _patientNo = json['patient_no'];
    _patientNoLastFourDigits = json['patient_no_last_four_digits'];
  }
  num? _patientId;
  String? _patientNo;
  String? _patientNoLastFourDigits;
  SData copyWith({  num? patientId,
    String? patientNo,
    String? patientNoLastFourDigits,
  }) => SData(  patientId: patientId ?? _patientId,
    patientNo: patientNo ?? _patientNo,
    patientNoLastFourDigits: patientNoLastFourDigits ?? _patientNoLastFourDigits,
  );
  num? get patientId => _patientId;
  String? get patientNo => _patientNo;
  String? get patientNoLastFourDigits => _patientNoLastFourDigits;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['patient_id'] = _patientId;
    map['patient_no'] = _patientNo;
    map['patient_no_last_four_digits'] = _patientNoLastFourDigits;
    return map;
  }

}