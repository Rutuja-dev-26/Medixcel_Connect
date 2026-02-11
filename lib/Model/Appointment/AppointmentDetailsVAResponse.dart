/// sCode : 200
/// sMessage : "Voice analyser record details fetched successfully"
/// sData : {"advice":"Drink lots of water and bed rest for one day. Warm water gargle every two hours.","vitals":{"bp":{"unit":"mmHg","systolic":100,"diastolic":78},"spo2":{"unit":"","value":0},"temp":{"unit":"F","value":102}},"follow_up":{"instructions":"Come for another checkup after one week.","follow_up_date":"22-07-2025"},"prescription":[{"days":3,"medicine":"Paracetamol","strength":"","frequency":"1-0-1","formulation":"","instruction":"","matching_drugs":null},{"days":3,"medicine":"Pentoprozole","strength":"40mg","frequency":"1-0-0","formulation":"","instruction":"","matching_drugs":null}],"final_diagnosis":"","recommendations":["Blood test","X-ray"],"chief_complaints":[{"unit":"days","duration":"2","complaint":"Headache"},{"unit":"days","duration":"2","complaint":"Sore throat"},{"unit":"days","duration":"2","complaint":"Fever"},{"unit":"days","duration":"2","complaint":"Cold"}],"recommendations_lab":[{"text":"Blood test","suggested_lab_orders":null},{"text":"X-ray","suggested_lab_orders":null}],"provisional_diagnosis":"Viral flu","total_usage_time_in_seconds":"46"}

class AppointmentDetailsVaResponse {
  AppointmentDetailsVaResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  AppointmentDetailsVaResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
AppointmentDetailsVaResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => AppointmentDetailsVaResponse(  sCode: sCode ?? _sCode,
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

/// advice : "Drink lots of water and bed rest for one day. Warm water gargle every two hours."
/// vitals : {"bp":{"unit":"mmHg","systolic":100,"diastolic":78},"spo2":{"unit":"","value":0},"temp":{"unit":"F","value":102}}
/// follow_up : {"instructions":"Come for another checkup after one week.","follow_up_date":"22-07-2025"}
/// prescription : [{"days":3,"medicine":"Paracetamol","strength":"","frequency":"1-0-1","formulation":"","instruction":"","matching_drugs":null},{"days":3,"medicine":"Pentoprozole","strength":"40mg","frequency":"1-0-0","formulation":"","instruction":"","matching_drugs":null}]
/// final_diagnosis : ""
/// recommendations : ["Blood test","X-ray"]
/// chief_complaints : [{"unit":"days","duration":"2","complaint":"Headache"},{"unit":"days","duration":"2","complaint":"Sore throat"},{"unit":"days","duration":"2","complaint":"Fever"},{"unit":"days","duration":"2","complaint":"Cold"}]
/// recommendations_lab : [{"text":"Blood test","suggested_lab_orders":null},{"text":"X-ray","suggested_lab_orders":null}]
/// provisional_diagnosis : "Viral flu"
/// total_usage_time_in_seconds : "46"

class SData {
  SData({
      String? advice, 
      Vitals? vitals, 
      FollowUp? followUp, 
      List<Prescription>? prescription, 
      String? finalDiagnosis, 
      List<String>? recommendations, 
      List<ChiefComplaints>? chiefComplaints, 
      List<RecommendationsLab>? recommendationsLab, 
      String? provisionalDiagnosis, 
      String? totalUsageTimeInSeconds,}){
    _advice = advice;
    _vitals = vitals;
    _followUp = followUp;
    _prescription = prescription;
    _finalDiagnosis = finalDiagnosis;
    _recommendations = recommendations;
    _chiefComplaints = chiefComplaints;
    _recommendationsLab = recommendationsLab;
    _provisionalDiagnosis = provisionalDiagnosis;
    _totalUsageTimeInSeconds = totalUsageTimeInSeconds;
}

  SData.fromJson(dynamic json) {
    _advice = json['advice'];
    _vitals = json['vitals'] != null ? Vitals.fromJson(json['vitals']) : null;
    _followUp = json['follow_up'] != null ? FollowUp.fromJson(json['follow_up']) : null;
    if (json['prescription'] != null) {
      _prescription = [];
      json['prescription'].forEach((v) {
        _prescription?.add(Prescription.fromJson(v));
      });
    }
    _finalDiagnosis = json['final_diagnosis'];
    _recommendations = json['recommendations'] != null ? json['recommendations'].cast<String>() : [];
    if (json['chief_complaints'] != null) {
      _chiefComplaints = [];
      json['chief_complaints'].forEach((v) {
        _chiefComplaints?.add(ChiefComplaints.fromJson(v));
      });
    }
    if (json['recommendations_lab'] != null) {
      _recommendationsLab = [];
      json['recommendations_lab'].forEach((v) {
        _recommendationsLab?.add(RecommendationsLab.fromJson(v));
      });
    }
    _provisionalDiagnosis = json['provisional_diagnosis'];
    _totalUsageTimeInSeconds = json['total_usage_time_in_seconds'];
  }
  String? _advice;
  Vitals? _vitals;
  FollowUp? _followUp;
  List<Prescription>? _prescription;
  String? _finalDiagnosis;
  List<String>? _recommendations;
  List<ChiefComplaints>? _chiefComplaints;
  List<RecommendationsLab>? _recommendationsLab;
  String? _provisionalDiagnosis;
  String? _totalUsageTimeInSeconds;
SData copyWith({  String? advice,
  Vitals? vitals,
  FollowUp? followUp,
  List<Prescription>? prescription,
  String? finalDiagnosis,
  List<String>? recommendations,
  List<ChiefComplaints>? chiefComplaints,
  List<RecommendationsLab>? recommendationsLab,
  String? provisionalDiagnosis,
  String? totalUsageTimeInSeconds,
}) => SData(  advice: advice ?? _advice,
  vitals: vitals ?? _vitals,
  followUp: followUp ?? _followUp,
  prescription: prescription ?? _prescription,
  finalDiagnosis: finalDiagnosis ?? _finalDiagnosis,
  recommendations: recommendations ?? _recommendations,
  chiefComplaints: chiefComplaints ?? _chiefComplaints,
  recommendationsLab: recommendationsLab ?? _recommendationsLab,
  provisionalDiagnosis: provisionalDiagnosis ?? _provisionalDiagnosis,
  totalUsageTimeInSeconds: totalUsageTimeInSeconds ?? _totalUsageTimeInSeconds,
);
  String? get advice => _advice;
  Vitals? get vitals => _vitals;
  FollowUp? get followUp => _followUp;
  List<Prescription>? get prescription => _prescription;
  String? get finalDiagnosis => _finalDiagnosis;
  List<String>? get recommendations => _recommendations;
  List<ChiefComplaints>? get chiefComplaints => _chiefComplaints;
  List<RecommendationsLab>? get recommendationsLab => _recommendationsLab;
  String? get provisionalDiagnosis => _provisionalDiagnosis;
  String? get totalUsageTimeInSeconds => _totalUsageTimeInSeconds;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['advice'] = _advice;
    if (_vitals != null) {
      map['vitals'] = _vitals?.toJson();
    }
    if (_followUp != null) {
      map['follow_up'] = _followUp?.toJson();
    }
    if (_prescription != null) {
      map['prescription'] = _prescription?.map((v) => v.toJson()).toList();
    }
    map['final_diagnosis'] = _finalDiagnosis;
    map['recommendations'] = _recommendations;
    if (_chiefComplaints != null) {
      map['chief_complaints'] = _chiefComplaints?.map((v) => v.toJson()).toList();
    }
    if (_recommendationsLab != null) {
      map['recommendations_lab'] = _recommendationsLab?.map((v) => v.toJson()).toList();
    }
    map['provisional_diagnosis'] = _provisionalDiagnosis;
    map['total_usage_time_in_seconds'] = _totalUsageTimeInSeconds;
    return map;
  }

}

/// text : "Blood test"
/// suggested_lab_orders : null

class RecommendationsLab {
  RecommendationsLab({
      String? text, 
      dynamic suggestedLabOrders,}){
    _text = text;
    _suggestedLabOrders = suggestedLabOrders;
}

  RecommendationsLab.fromJson(dynamic json) {
    _text = json['text'];
    _suggestedLabOrders = json['suggested_lab_orders'];
  }
  String? _text;
  dynamic _suggestedLabOrders;
RecommendationsLab copyWith({  String? text,
  dynamic suggestedLabOrders,
}) => RecommendationsLab(  text: text ?? _text,
  suggestedLabOrders: suggestedLabOrders ?? _suggestedLabOrders,
);
  String? get text => _text;
  dynamic get suggestedLabOrders => _suggestedLabOrders;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['text'] = _text;
    map['suggested_lab_orders'] = _suggestedLabOrders;
    return map;
  }

}

/// unit : "days"
/// duration : "2"
/// complaint : "Headache"

class ChiefComplaints {
  ChiefComplaints({
      String? unit, 
      String? duration, 
      String? complaint,}){
    _unit = unit;
    _duration = duration;
    _complaint = complaint;
}

  ChiefComplaints.fromJson(dynamic json) {
    _unit = json['unit'];
    _duration = json['duration'];
    _complaint = json['complaint'];
  }
  String? _unit;
  String? _duration;
  String? _complaint;
ChiefComplaints copyWith({  String? unit,
  String? duration,
  String? complaint,
}) => ChiefComplaints(  unit: unit ?? _unit,
  duration: duration ?? _duration,
  complaint: complaint ?? _complaint,
);
  String? get unit => _unit;
  String? get duration => _duration;
  String? get complaint => _complaint;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['unit'] = _unit;
    map['duration'] = _duration;
    map['complaint'] = _complaint;
    return map;
  }

}

/// days : 3
/// medicine : "Paracetamol"
/// strength : ""
/// frequency : "1-0-1"
/// formulation : ""
/// instruction : ""
/// matching_drugs : null

class Prescription {
  Prescription({
      num? days, 
      String? medicine, 
      String? strength, 
      String? frequency, 
      String? formulation, 
      String? instruction, 
      dynamic matchingDrugs,}){
    _days = days;
    _medicine = medicine;
    _strength = strength;
    _frequency = frequency;
    _formulation = formulation;
    _instruction = instruction;
    _matchingDrugs = matchingDrugs;
}

  Prescription.fromJson(dynamic json) {
    _days = json['days'];
    _medicine = json['medicine'];
    _strength = json['strength'];
    _frequency = json['frequency'];
    _formulation = json['formulation'];
    _instruction = json['instruction'];
    _matchingDrugs = json['matching_drugs'];
  }
  num? _days;
  String? _medicine;
  String? _strength;
  String? _frequency;
  String? _formulation;
  String? _instruction;
  dynamic _matchingDrugs;
Prescription copyWith({  num? days,
  String? medicine,
  String? strength,
  String? frequency,
  String? formulation,
  String? instruction,
  dynamic matchingDrugs,
}) => Prescription(  days: days ?? _days,
  medicine: medicine ?? _medicine,
  strength: strength ?? _strength,
  frequency: frequency ?? _frequency,
  formulation: formulation ?? _formulation,
  instruction: instruction ?? _instruction,
  matchingDrugs: matchingDrugs ?? _matchingDrugs,
);
  num? get days => _days;
  String? get medicine => _medicine;
  String? get strength => _strength;
  String? get frequency => _frequency;
  String? get formulation => _formulation;
  String? get instruction => _instruction;
  dynamic get matchingDrugs => _matchingDrugs;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['days'] = _days;
    map['medicine'] = _medicine;
    map['strength'] = _strength;
    map['frequency'] = _frequency;
    map['formulation'] = _formulation;
    map['instruction'] = _instruction;
    map['matching_drugs'] = _matchingDrugs;
    return map;
  }

}

/// instructions : "Come for another checkup after one week."
/// follow_up_date : "22-07-2025"

class FollowUp {
  FollowUp({
      String? instructions, 
      String? followUpDate,}){
    _instructions = instructions;
    _followUpDate = followUpDate;
}

  FollowUp.fromJson(dynamic json) {
    _instructions = json['instructions'];
    _followUpDate = json['follow_up_date'];
  }
  String? _instructions;
  String? _followUpDate;
FollowUp copyWith({  String? instructions,
  String? followUpDate,
}) => FollowUp(  instructions: instructions ?? _instructions,
  followUpDate: followUpDate ?? _followUpDate,
);
  String? get instructions => _instructions;
  String? get followUpDate => _followUpDate;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['instructions'] = _instructions;
    map['follow_up_date'] = _followUpDate;
    return map;
  }

}

/// bp : {"unit":"mmHg","systolic":100,"diastolic":78}
/// spo2 : {"unit":"","value":0}
/// temp : {"unit":"F","value":102}

class Vitals {
  Vitals({
      Bp? bp, 
      Spo2? spo2, 
      Temp? temp,}){
    _bp = bp;
    _spo2 = spo2;
    _temp = temp;
}

  Vitals.fromJson(dynamic json) {
    _bp = json['bp'] != null ? Bp.fromJson(json['bp']) : null;
    _spo2 = json['spo2'] != null ? Spo2.fromJson(json['spo2']) : null;
    _temp = json['temp'] != null ? Temp.fromJson(json['temp']) : null;
  }
  Bp? _bp;
  Spo2? _spo2;
  Temp? _temp;
Vitals copyWith({  Bp? bp,
  Spo2? spo2,
  Temp? temp,
}) => Vitals(  bp: bp ?? _bp,
  spo2: spo2 ?? _spo2,
  temp: temp ?? _temp,
);
  Bp? get bp => _bp;
  Spo2? get spo2 => _spo2;
  Temp? get temp => _temp;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_bp != null) {
      map['bp'] = _bp?.toJson();
    }
    if (_spo2 != null) {
      map['spo2'] = _spo2?.toJson();
    }
    if (_temp != null) {
      map['temp'] = _temp?.toJson();
    }
    return map;
  }

}

/// unit : "F"
/// value : 102

class Temp {
  Temp({
      String? unit, 
      num? value,}){
    _unit = unit;
    _value = value;
}

  Temp.fromJson(dynamic json) {
    _unit = json['unit'];
    _value = json['value'];
  }
  String? _unit;
  num? _value;
Temp copyWith({  String? unit,
  num? value,
}) => Temp(  unit: unit ?? _unit,
  value: value ?? _value,
);
  String? get unit => _unit;
  num? get value => _value;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['unit'] = _unit;
    map['value'] = _value;
    return map;
  }

}

/// unit : ""
/// value : 0

class Spo2 {
  Spo2({
      String? unit, 
      num? value,}){
    _unit = unit;
    _value = value;
}

  Spo2.fromJson(dynamic json) {
    _unit = json['unit'];
    _value = json['value'];
  }
  String? _unit;
  num? _value;
Spo2 copyWith({  String? unit,
  num? value,
}) => Spo2(  unit: unit ?? _unit,
  value: value ?? _value,
);
  String? get unit => _unit;
  num? get value => _value;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['unit'] = _unit;
    map['value'] = _value;
    return map;
  }

}

/// unit : "mmHg"
/// systolic : 100
/// diastolic : 78

class Bp {
  Bp({
      String? unit, 
      num? systolic, 
      num? diastolic,}){
    _unit = unit;
    _systolic = systolic;
    _diastolic = diastolic;
}

  Bp.fromJson(dynamic json) {
    _unit = json['unit'];
    _systolic = json['systolic'];
    _diastolic = json['diastolic'];
  }
  String? _unit;
  num? _systolic;
  num? _diastolic;
Bp copyWith({  String? unit,
  num? systolic,
  num? diastolic,
}) => Bp(  unit: unit ?? _unit,
  systolic: systolic ?? _systolic,
  diastolic: diastolic ?? _diastolic,
);
  String? get unit => _unit;
  num? get systolic => _systolic;
  num? get diastolic => _diastolic;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['unit'] = _unit;
    map['systolic'] = _systolic;
    map['diastolic'] = _diastolic;
    return map;
  }

}