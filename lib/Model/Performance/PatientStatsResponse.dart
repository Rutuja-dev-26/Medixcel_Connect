/// sCode : 200
/// sMessage : "Patient Stats fetched successfully"
/// sData : {"patient_stats":{"month":{"total":6,"new":0,"repeat":6},"year":0,"all":0}}

class PatientStatsResponse {
  PatientStatsResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  PatientStatsResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
PatientStatsResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => PatientStatsResponse(  sCode: sCode ?? _sCode,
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

/// patient_stats : {"month":{"total":6,"new":0,"repeat":6},"year":0,"all":0}

class SData {
  SData({
      PatientStats? patientStats,}){
    _patientStats = patientStats;
}

  SData.fromJson(dynamic json) {
    _patientStats = json['patient_stats'] != null ? PatientStats.fromJson(json['patient_stats']) : null;
  }
  PatientStats? _patientStats;
SData copyWith({  PatientStats? patientStats,
}) => SData(  patientStats: patientStats ?? _patientStats,
);
  PatientStats? get patientStats => _patientStats;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_patientStats != null) {
      map['patient_stats'] = _patientStats?.toJson();
    }
    return map;
  }

}

/// month : {"total":6,"new":0,"repeat":6}
/// year : 0
/// all : 0

class PatientStats {
  PatientStats({
      Month? month, 
      num? year, 
      num? all,}){
    _month = month;
    _year = year;
    _all = all;
}

  PatientStats.fromJson(dynamic json) {
    _month = json['month'] != null ? Month.fromJson(json['month']) : null;
    _year = json['year'];
    _all = json['all'];
  }
  Month? _month;
  num? _year;
  num? _all;
PatientStats copyWith({  Month? month,
  num? year,
  num? all,
}) => PatientStats(  month: month ?? _month,
  year: year ?? _year,
  all: all ?? _all,
);
  Month? get month => _month;
  num? get year => _year;
  num? get all => _all;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_month != null) {
      map['month'] = _month?.toJson();
    }
    map['year'] = _year;
    map['all'] = _all;
    return map;
  }

}

/// total : 6
/// new : 0
/// repeat : 6

class Month {
  Month({
      num? total, 
      num? newM,
      num? repeat,}){
    _total = total;
    _newM = newM;
    _repeat = repeat;
}

  Month.fromJson(dynamic json) {
    _total = json['total'];
    _newM = json['new'];
    _repeat = json['repeat'];
  }
  num? _total;
  num? _newM;
  num? _repeat;
Month copyWith({  num? total,
  num? newM,
  num? repeat,
}) => Month(  total: total ?? _total,
  newM: newM ?? _newM,
  repeat: repeat ?? _repeat,
);
  num? get total => _total;
  num? get newM => _newM;
  num? get repeat => _repeat;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['total'] = _total;
    map['new'] = _newM;
    map['repeat'] = _repeat;
    return map;
  }

}