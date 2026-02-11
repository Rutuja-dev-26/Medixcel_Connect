// To parse this JSON data, do
//
//     final settingDetails = settingDetailsFromJson(jsonString);

import 'dart:convert';

SettingDetails settingDetailsFromJson(String str) => SettingDetails.fromJson(json.decode(str));

String settingDetailsToJson(SettingDetails data) => json.encode(data.toJson());

class SettingDetails {
  int? sCode;
  String? sMessage;
  SData? sData;

  SettingDetails({
    this.sCode,
    this.sMessage,
    this.sData,
  });

  factory SettingDetails.fromJson(Map<String, dynamic> json) => SettingDetails(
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
  SettingDetailsClass? settingDetails;

  SData({
    this.settingDetails,
  });

  factory SData.fromJson(Map<String, dynamic> json) => SData(
    settingDetails: json["setting_details"] == null ? null : SettingDetailsClass.fromJson(json["setting_details"]),
  );

  Map<String, dynamic> toJson() => {
    "setting_details": settingDetails?.toJson(),
  };
}

class SettingDetailsClass {
  String? id;
  String? clinicId;
  String? isTrackingWaitingTimeEnabled;
  String? isBackdatedAppointmentsEnabled;
  String? isAllowReceptionistPrintNotes;
  String? isAllowReceptionistAttachMedicalRecords;
  String? isAllowAutoSavingAbhaLinkedAppointments;
  String? allowWhatsappMessageToSend;
  String? allowEmailMessageToSend;
  DateTime? addedOn;
  String? addedBy;
  String? deleted;
  WhatsappSettings? whatsappSettings;
  EmailSettings? emailSettings;

  SettingDetailsClass({
    this.id,
    this.clinicId,
    this.isTrackingWaitingTimeEnabled,
    this.isBackdatedAppointmentsEnabled,
    this.isAllowReceptionistPrintNotes,
    this.isAllowReceptionistAttachMedicalRecords,
    this.isAllowAutoSavingAbhaLinkedAppointments,
    this.allowWhatsappMessageToSend,
    this.allowEmailMessageToSend,
    this.addedOn,
    this.addedBy,
    this.deleted,
    this.whatsappSettings,
    this.emailSettings,
  });

  factory SettingDetailsClass.fromJson(Map<String, dynamic> json) => SettingDetailsClass(
    id: json["id"],
    clinicId: json["clinic_id"],
    isTrackingWaitingTimeEnabled: json["is_tracking_waiting_time_enabled"],
    isBackdatedAppointmentsEnabled: json["is_backdated_appointments_enabled"],
    isAllowReceptionistPrintNotes: json["is_allow_receptionist_print_notes"],
    isAllowReceptionistAttachMedicalRecords: json["is_allow_receptionist_attach_medical_records"],
    isAllowAutoSavingAbhaLinkedAppointments: json["is_allow_auto_saving_abha_linked_appointments"],
    allowWhatsappMessageToSend: json["allow_whatsapp_message_to_send"],
    allowEmailMessageToSend: json["allow_email_message_to_send"],
    addedOn: json["added_on"] == null ? null : DateTime.parse(json["added_on"]),
    addedBy: json["added_by"],
    deleted: json["deleted"],
   /* whatsappSettings: json["whatsapp_settings"] == null ? null : WhatsappSettings.fromJson(json["whatsapp_settings"]),
    emailSettings: json["email_settings"] == null ? null : EmailSettings.fromJson(json["email_settings"]),*/
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "clinic_id": clinicId,
    "is_tracking_waiting_time_enabled": isTrackingWaitingTimeEnabled,
    "is_backdated_appointments_enabled": isBackdatedAppointmentsEnabled,
    "is_allow_receptionist_print_notes": isAllowReceptionistPrintNotes,
    "is_allow_receptionist_attach_medical_records": isAllowReceptionistAttachMedicalRecords,
    "is_allow_auto_saving_abha_linked_appointments": isAllowAutoSavingAbhaLinkedAppointments,
    "allow_whatsapp_message_to_send": allowWhatsappMessageToSend,
    "allow_email_message_to_send": allowEmailMessageToSend,
    "added_on": addedOn?.toIso8601String(),
    "added_by": addedBy,
    "deleted": deleted,
    "whatsapp_settings": whatsappSettings?.toJson(),
    "email_settings": emailSettings?.toJson(),
  };
}

class EmailSettings {
  String? id;
  String? clinicId;
  String? enablePatientRegistration;
  String? enableAppointmentToPatient;
  String? enableAppointmentToDoctor;
  String? enableConsultationFinalization;
  String? addedBy;
  DateTime? addedOn;
  String? deleted;

  EmailSettings({
    this.id,
    this.clinicId,
    this.enablePatientRegistration,
    this.enableAppointmentToPatient,
    this.enableAppointmentToDoctor,
    this.enableConsultationFinalization,
    this.addedBy,
    this.addedOn,
    this.deleted,
  });

  factory EmailSettings.fromJson(Map<String, dynamic> json) => EmailSettings(
    id: json["id"],
    clinicId: json["clinic_id"],
    enablePatientRegistration: json["enable_patient_registration"],
    enableAppointmentToPatient: json["enable_appointment_to_patient"],
    enableAppointmentToDoctor: json["enable_appointment_to_doctor"],
    enableConsultationFinalization: json["enable_consultation_finalization"],
    addedBy: json["added_by"],
    addedOn: json["added_on"] == null ? null : DateTime.parse(json["added_on"]),
    deleted: json["deleted"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "clinic_id": clinicId,
    "enable_patient_registration": enablePatientRegistration,
    "enable_appointment_to_patient": enableAppointmentToPatient,
    "enable_appointment_to_doctor": enableAppointmentToDoctor,
    "enable_consultation_finalization": enableConsultationFinalization,
    "added_by": addedBy,
    "added_on": addedOn?.toIso8601String(),
    "deleted": deleted,
  };
}

class WhatsappSettings {
  String? id;
  String? clinicId;
  String? enablePatientRegistration;
  String? enableAppointmentToPatient;
  String? enableAppointmentToDoctor;
  String? enableConsultationFinalization;
  String? enableConsultationReport;
  String? mobileNumber;
  String? isMobileNumberVerified;
  String? dailyMessageThresholdLimit;
  String? addedBy;
  DateTime? addedOn;
  String? deleted;

  WhatsappSettings({
    this.id,
    this.clinicId,
    this.enablePatientRegistration,
    this.enableAppointmentToPatient,
    this.enableAppointmentToDoctor,
    this.enableConsultationFinalization,
    this.enableConsultationReport,
    this.mobileNumber,
    this.isMobileNumberVerified,
    this.dailyMessageThresholdLimit,
    this.addedBy,
    this.addedOn,
    this.deleted,
  });

  factory WhatsappSettings.fromJson(Map<String, dynamic> json) => WhatsappSettings(
    id: json["id"],
    clinicId: json["clinic_id"],
    enablePatientRegistration: json["enable_patient_registration"],
    enableAppointmentToPatient: json["enable_appointment_to_patient"],
    enableAppointmentToDoctor: json["enable_appointment_to_doctor"],
    enableConsultationFinalization: json["enable_consultation_finalization"],
    enableConsultationReport: json["enable_consultation_report"],
    mobileNumber: json["mobile_number"],
    isMobileNumberVerified: json["is_mobile_number_verified"],
    dailyMessageThresholdLimit: json["daily_message_threshold_limit"],
    addedBy: json["added_by"],
    addedOn: json["added_on"] == null ? null : DateTime.parse(json["added_on"]),
    deleted: json["deleted"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "clinic_id": clinicId,
    "enable_patient_registration": enablePatientRegistration,
    "enable_appointment_to_patient": enableAppointmentToPatient,
    "enable_appointment_to_doctor": enableAppointmentToDoctor,
    "enable_consultation_finalization": enableConsultationFinalization,
    "enable_consultation_report": enableConsultationReport,
    "mobile_number": mobileNumber,
    "is_mobile_number_verified": isMobileNumberVerified,
    "daily_message_threshold_limit": dailyMessageThresholdLimit,
    "added_by": addedBy,
    "added_on": addedOn?.toIso8601String(),
    "deleted": deleted,
  };
}
