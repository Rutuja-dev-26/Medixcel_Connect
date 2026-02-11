// To parse this JSON data, do
//
//     final saveSettingDetails = saveSettingDetailsFromJson(jsonString);

import 'dart:convert';

SaveSettingDetails saveSettingDetailsFromJson(String str) => SaveSettingDetails.fromJson(json.decode(str));

String saveSettingDetailsToJson(SaveSettingDetails data) => json.encode(data.toJson());

class SaveSettingDetails {
  int? sCode;
  String? sMessage;
  SData? sData;

  SaveSettingDetails({
    this.sCode,
    this.sMessage,
    this.sData,
  });

  factory SaveSettingDetails.fromJson(Map<String, dynamic> json) => SaveSettingDetails(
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
  bool? success;

  SData({
    this.success,
  });

  factory SData.fromJson(Map<String, dynamic> json) => SData(
    success: json["success"],
  );

  Map<String, dynamic> toJson() => {
    "success": success,
  };
}
