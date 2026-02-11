import 'dart:convert';

VoiceAnalyserClass voiceAnalyserClassFromJson(String str) =>
    VoiceAnalyserClass.fromJson(json.decode(str));

String voiceAnalyserClassToJson(VoiceAnalyserClass data) =>
    json.encode(data.toJson());

class VoiceAnalyserClass {
  int? sCode;
  String? sMessage;
  SData? sData;

  VoiceAnalyserClass({
    this.sCode,
    this.sMessage,
    this.sData,
  });

  factory VoiceAnalyserClass.fromJson(Map<String, dynamic> json) =>
      VoiceAnalyserClass(
        sCode: json["sCode"],
        sMessage: json["sMessage"],
        //sData: json["sData"] == null ? null : SData.fromJson(json["sData"]),
        sData: json["sData"] is Map<String, dynamic>
            ? SData.fromJson(json["sData"])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "sCode": sCode,
        "sMessage": sMessage,
        "sData": sData?.toJson(),
      };
}

class SData {
  AnalyzedData? analyzedData;
  String? transcribedAudio;

  SData({
    this.analyzedData,
    this.transcribedAudio,
  });

  factory SData.fromJson(Map<String, dynamic> json) => SData(
        analyzedData: json["analyzed_data"] == null
            ? null
            : (json["analyzed_data"] is Map<String, dynamic>
                ? AnalyzedData.fromJson(json["analyzed_data"])
                : null), //AnalyzedData.fromJson(json["analyzed_data"]),
        transcribedAudio: json["transcribed_audio"],
      );

  Map<String, dynamic> toJson() => {
        "analyzed_data": analyzedData?.toJson(),
        "transcribed_audio": transcribedAudio,
      };
}

class AnalyzedData {
  List<ChiefComplaint>? chiefComplaints;
  Vital? vital;
  String? provisionalDiagnosis;
  String? finalDiagnosis;
  List<String>? recommendations;
  List<Prescription>? prescription;
  String? advice;
  FollowUp? followUp;

  AnalyzedData({
    this.chiefComplaints,
    this.vital,
    this.provisionalDiagnosis,
    this.finalDiagnosis,
    this.recommendations,
    this.prescription,
    this.advice,
    this.followUp,
  });

  factory AnalyzedData.fromJson(Map<String, dynamic> json) => AnalyzedData(
        chiefComplaints: json["chief_complaints"] == null
            ? []
            : List<ChiefComplaint>.from(json["chief_complaints"]!
                .map((x) => ChiefComplaint.fromJson(x))),
        //vital: json["vitals"] == null ? null : Vital.fromJson(json["vitals"]),
        vital: json["vitals"] is Map<String, dynamic>
            ? Vital.fromJson(json["vitals"])
            : null,

        provisionalDiagnosis: json["provisional_diagnosis"],
        finalDiagnosis: json["final_diagnosis"],
        recommendations: json["recommendations"] == null
            ? []
            : List<String>.from(json["recommendations"]!.map((x) => x)),
        prescription: json["prescription"] == null
            ? []
            : List<Prescription>.from(
                json["prescription"]!.map((x) => Prescription.fromJson(x))),
        advice: json["advice"],
        followUp: json["follow_up"] == null
            ? null
            : FollowUp.fromJson(json["follow_up"]),
      );

  Map<String, dynamic> toJson() => {
        "chief_complaints": chiefComplaints == null
            ? []
            : List<dynamic>.from(chiefComplaints!.map((x) => x.toJson())),
        "vitals": vital?.toJson(),
        "provisional_diagnosis": provisionalDiagnosis,
        "final_diagnosis": finalDiagnosis,
        "recommendations": recommendations == null
            ? []
            : List<dynamic>.from(recommendations!.map((x) => x)),
        "prescription": prescription == null
            ? []
            : List<dynamic>.from(prescription!.map((x) => x.toJson())),
        "advice": advice,
        "follow_up": followUp?.toJson(),
      };
}

class ChiefComplaint {
  String? complaint;
  int? duration;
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
        //days: json["days"],
        days: (json["days"] as num?)?.toInt(),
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

class Vital {
  Spo2? temp;
  Bp? bp;
  Spo2? spo2;

  Vital({
    this.temp,
    this.bp,
    this.spo2,
  });

  factory Vital.fromJson(Map<String, dynamic> json) => Vital(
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
        systolic: (json["systolic"] as num?)?.toInt(),
        diastolic: (json["diastolic"] as num?)?.toInt(),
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
        // value: json["value"],
        value: (json["value"] is int)
            ? json["value"] as int
            : (json["value"] is double)
                ? (json["value"] as double).toInt()
                : null,
        unit: json["unit"],
      );

  Map<String, dynamic> toJson() => {
        "value": value,
        "unit": unit,
      };
}
