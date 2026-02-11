/// sCode : 200
/// sMessage : "Appointment Stats fetched successfully"
/// sData : {"appointment_stats":{"today":"2","week":"6","month":"19"}}

class AppointmentStatsResponse {
  AppointmentStatsResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  AppointmentStatsResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
AppointmentStatsResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => AppointmentStatsResponse(  sCode: sCode ?? _sCode,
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

/// appointment_stats : {"today":"2","week":"6","month":"19"}

class SData {
  SData({
      AppointmentStats? appointmentStats,}){
    _appointmentStats = appointmentStats;
}

  SData.fromJson(dynamic json) {
    _appointmentStats = json['appointment_stats'] != null ? AppointmentStats.fromJson(json['appointment_stats']) : null;
  }
  AppointmentStats? _appointmentStats;
SData copyWith({  AppointmentStats? appointmentStats,
}) => SData(  appointmentStats: appointmentStats ?? _appointmentStats,
);
  AppointmentStats? get appointmentStats => _appointmentStats;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_appointmentStats != null) {
      map['appointment_stats'] = _appointmentStats?.toJson();
    }
    return map;
  }

}

/// today : "2"
/// week : "6"
/// month : "19"

class AppointmentStats {
  AppointmentStats({
      String? today, 
      String? week, 
      String? month,}){
    _today = today;
    _week = week;
    _month = month;
}

  AppointmentStats.fromJson(dynamic json) {
    _today = json['today'];
    _week = json['week'];
    _month = json['month'];
  }
  String? _today;
  String? _week;
  String? _month;
AppointmentStats copyWith({  String? today,
  String? week,
  String? month,
}) => AppointmentStats(  today: today ?? _today,
  week: week ?? _week,
  month: month ?? _month,
);
  String? get today => _today;
  String? get week => _week;
  String? get month => _month;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['today'] = _today;
    map['week'] = _week;
    map['month'] = _month;
    return map;
  }

}