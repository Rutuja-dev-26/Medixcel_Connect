// To parse this JSON data, do
//
//     final audioAnalyzerResponse = audioAnalyzerResponseFromJson(jsonString);

import 'dart:convert';

AudioAnalyzerResponse audioAnalyzerResponseFromJson(String str) => AudioAnalyzerResponse.fromJson(json.decode(str));

String audioAnalyzerResponseToJson(AudioAnalyzerResponse data) => json.encode(data.toJson());

class AudioAnalyzerResponse {
  int? sCode;
  String? sMessage;
  AnalyzedData? analyzedData;

  AudioAnalyzerResponse({
    this.sCode,
    this.sMessage,
    this.analyzedData,
  });

  factory AudioAnalyzerResponse.fromJson(Map<String, dynamic> json) => AudioAnalyzerResponse(
    sCode: json["sCode"],
    sMessage: json["sMessage"],
    analyzedData: json["AnalyzedData"] == null ? null : AnalyzedData.fromJson(json["AnalyzedData"]),
  );

  Map<String, dynamic> toJson() => {
    "sCode": sCode,
    "sMessage": sMessage,
    "AnalyzedData": analyzedData?.toJson(),
  };
}

class AnalyzedData {
  AnalyzedDataClass? analyzedData;
  String? transcribedAudio;

  AnalyzedData({
    this.analyzedData,
    this.transcribedAudio,
  });

  factory AnalyzedData.fromJson(Map<String, dynamic> json) => AnalyzedData(
    analyzedData: json["analyzed_data"] == null ? null : AnalyzedDataClass.fromJson(json["analyzed_data"]),
    transcribedAudio: json["transcribed_audio"],
  );

  Map<String, dynamic> toJson() => {
    "analyzed_data": analyzedData?.toJson(),
    "transcribed_audio": transcribedAudio,
  };
}

class AnalyzedDataClass {
  List<ChiefComplaint>? chiefComplaints;
  Vitals? vitals;
  String? provisionalDiagnosis;
  String? finalDiagnosis;
  List<String>? recommendations;
  List<Prescription>? prescription;
  String? advice;
  FollowUp? followUp;

  AnalyzedDataClass({
    this.chiefComplaints,
    this.vitals,
    this.provisionalDiagnosis,
    this.finalDiagnosis,
    this.recommendations,
    this.prescription,
    this.advice,
    this.followUp,
  });

  factory AnalyzedDataClass.fromJson(Map<String, dynamic> json) => AnalyzedDataClass(
    chiefComplaints: json["chief_complaints"] == null ? [] : List<ChiefComplaint>.from(json["chief_complaints"]!.map((x) => ChiefComplaint.fromJson(x))),
    vitals: json["vitals"] == null ? null : Vitals.fromJson(json["vitals"]),
    provisionalDiagnosis: json["provisional_diagnosis"],
    finalDiagnosis: json["final_diagnosis"],
    recommendations: json["recommendations"] == null ? [] : List<String>.from(json["recommendations"]!.map((x) => x)),
    prescription: json["prescription"] == null ? [] : List<Prescription>.from(json["prescription"]!.map((x) => Prescription.fromJson(x))),
    advice: json["advice"],
    followUp: json["follow_up"] == null ? null : FollowUp.fromJson(json["follow_up"]),
  );

  Map<String, dynamic> toJson() => {
    "chief_complaints": chiefComplaints == null ? [] : List<dynamic>.from(chiefComplaints!.map((x) => x.toJson())),
    "vitals": vitals?.toJson(),
    "provisional_diagnosis": provisionalDiagnosis,
    "final_diagnosis": finalDiagnosis,
    "recommendations": recommendations == null ? [] : List<dynamic>.from(recommendations!.map((x) => x)),
    "prescription": prescription == null ? [] : List<dynamic>.from(prescription!.map((x) => x.toJson())),
    "advice": advice,
    "follow_up": followUp?.toJson(),
  };
}

class ChiefComplaint {
  String? complaint;
  String? duration;
  String? unit;

  ChiefComplaint({
    this.complaint,
    this.duration,
    this.unit,
  });

  factory ChiefComplaint.fromJson(Map<String, dynamic> json) => ChiefComplaint(
    complaint: json["complaint"],
    duration: json["duration"],
    unit: json["unit"],
  );

  Map<String, dynamic> toJson() => {
    "complaint": complaint,
    "duration": duration,
    "unit": unit,
  };
}

class FollowUp {
  String? followUpDate;
  String? instructions;

  FollowUp({
    this.followUpDate,
    this.instructions,
  });

  factory FollowUp.fromJson(Map<String, dynamic> json) => FollowUp(
    followUpDate: json["follow_up_date"],
    instructions: json["instructions"],
  );

  Map<String, dynamic> toJson() => {
    "follow_up_date": followUpDate,
    "instructions": instructions,
  };
}

class Prescription {
  String? medicine;
  String? strength;
  String? formulation;
  String? frequency;
  int? days;
  String? instruction;
  dynamic matchingDrugs;

  Prescription({
    this.medicine,
    this.strength,
    this.formulation,
    this.frequency,
    this.days,
    this.instruction,
    this.matchingDrugs,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
    medicine: json["medicine"],
    strength: json["strength"],
    formulation: json["formulation"],
    frequency: json["frequency"],
    days: json["days"],
    instruction: json["instruction"],
    matchingDrugs: json["matching_drugs"],
  );

  Map<String, dynamic> toJson() => {
    "medicine": medicine,
    "strength": strength,
    "formulation": formulation,
    "frequency": frequency,
    "days": days,
    "instruction": instruction,
    "matching_drugs": matchingDrugs,
  };
}

class Vitals {
  Spo2? temp;
  Bp? bp;
  Spo2? spo2;

  Vitals({
    this.temp,
    this.bp,
    this.spo2,
  });

  factory Vitals.fromJson(Map<String, dynamic> json) => Vitals(
    temp: json["temp"] == null ? null : Spo2.fromJson(json["temp"]),
    bp: json["bp"] == null ? null : Bp.fromJson(json["bp"]),
    spo2: json["spo2"] == null ? null : Spo2.fromJson(json["spo2"]),
  );

  Map<String, dynamic> toJson() => {
    "temp": temp?.toJson(),
    "bp": bp?.toJson(),
    "spo2": spo2?.toJson(),
  };
}

class Bp {
  int? systolic;
  int? diastolic;
  String? unit;

  Bp({
    this.systolic,
    this.diastolic,
    this.unit,
  });

  factory Bp.fromJson(Map<String, dynamic> json) => Bp(
    systolic: json["systolic"],
    diastolic: json["diastolic"],
    unit: json["unit"],
  );

  Map<String, dynamic> toJson() => {
    "systolic": systolic,
    "diastolic": diastolic,
    "unit": unit,
  };
}

class Spo2 {
  int? value;
  String? unit;

  Spo2({
    this.value,
    this.unit,
  });

  factory Spo2.fromJson(Map<String, dynamic> json) => Spo2(
    value: json["value"],
    unit: json["unit"],
  );

  Map<String, dynamic> toJson() => {
    "value": value,
    "unit": unit,
  };
}
