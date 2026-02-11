/// sCode : 200
/// sMessage : "Appointment added successfully"
/// sData : {"schedule_id":3750}

class AddAppointmentResponse {
  AddAppointmentResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  AddAppointmentResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
AddAppointmentResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => AddAppointmentResponse(  sCode: sCode ?? _sCode,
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

/// schedule_id : 3750

class SData {
  SData({
      num? scheduleId,}){
    _scheduleId = scheduleId;
}

  SData.fromJson(dynamic json) {
    //_scheduleId = json['schedule_id'];
  }
  num? _scheduleId;
SData copyWith({  num? scheduleId,
}) => SData(  scheduleId: scheduleId ?? _scheduleId,
);
  num? get scheduleId => _scheduleId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
   // map['schedule_id'] = _scheduleId;
    return map;
  }

}