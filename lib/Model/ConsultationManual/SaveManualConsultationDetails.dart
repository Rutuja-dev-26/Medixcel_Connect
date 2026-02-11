/// sCode : 200
/// sMessage : "Consultation data saved successfully"
/// sData : {"appointment_id":"3872"}

class SaveManualConsultationDetails {
  SaveManualConsultationDetails({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  SaveManualConsultationDetails.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
SaveManualConsultationDetails copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => SaveManualConsultationDetails(  sCode: sCode ?? _sCode,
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

/// appointment_id : "3872"

class SData {
  SData({
      String? appointmentId,}){
    _appointmentId = appointmentId;
}

  SData.fromJson(dynamic json) {
    _appointmentId = json['appointment_id'];
  }
  String? _appointmentId;
SData copyWith({  String? appointmentId,
}) => SData(  appointmentId: appointmentId ?? _appointmentId,
);
  String? get appointmentId => _appointmentId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['appointment_id'] = _appointmentId;
    return map;
  }

}