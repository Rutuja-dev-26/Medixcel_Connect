// To parse this JSON data, do
//
//     final prescheduledAppointments = prescheduledAppointmentsFromJson(jsonString);

import 'dart:convert';

PrescheduledAppointments prescheduledAppointmentsFromJson(String str) => PrescheduledAppointments.fromJson(json.decode(str));

String prescheduledAppointmentsToJson(PrescheduledAppointments data) => json.encode(data.toJson());

class PrescheduledAppointments {
  int? sCode;
  String? sMessage;
  SData? sData;

  PrescheduledAppointments({
    this.sCode,
    this.sMessage,
    this.sData,
  });

  factory PrescheduledAppointments.fromJson(Map<String, dynamic> json) => PrescheduledAppointments(
    sCode: json["sCode"],
    sMessage: json["sMessage"],
    sData: json["sData"] == null ? null : SData.fromJson(json["sData"]),
  );

  Map<String, dynamic> toJson() => {
    "sCode": sCode,
    "sMessage": sMessage,
    "sData": sData?.toJson(),
  };
}

class SData {
  int? appointments;

  SData({
    this.appointments,
  });

  factory SData.fromJson(Map<String, dynamic> json) => SData(
    appointments: json["appointments"],
  );

  Map<String, dynamic> toJson() => {
    "appointments": appointments,
  };
}
