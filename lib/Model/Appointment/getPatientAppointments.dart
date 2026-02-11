/// sCode : 200
/// sMessage : "Patient appointments fetched successfully"
/// sData : {"appointments":[{"appointment_id":"3850","schedule_no":"103765","schedule_date":"23-01-2025","schedule_time":"13:00:00","schedule_end_time":"13:20:00","service_name":"Consultation","service_type":"Cardiology","staff_name":"Amey Damle","is_teleconsultation_appointment":"No","provisional_diagnosis":"malaria","icd10_codes":"1F41 (Malaria due to Plasmodium vivax)","consultation_type":"Data added through EMR"},{"appointment_id":"3852","schedule_no":"103767","schedule_date":"23-01-2025","schedule_time":"15:40:00","schedule_end_time":"16:00:00","service_name":"Consultation","service_type":"Ayurveda","staff_name":"Amey Damle","is_teleconsultation_appointment":"No","provisional_diagnosis":"","icd10_codes":"","consultation_type":"Data added through uploading attachments"}]}

class GetPatientAppointments {
  GetPatientAppointments({
    num? sCode,
    String? sMessage,
    SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
  }

  GetPatientAppointments.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
  GetPatientAppointments copyWith({  num? sCode,
    String? sMessage,
    SData? sData,
  }) => GetPatientAppointments(  sCode: sCode ?? _sCode,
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

/// appointments : [{"appointment_id":"3850","schedule_no":"103765","schedule_date":"23-01-2025","schedule_time":"13:00:00","schedule_end_time":"13:20:00","service_name":"Consultation","service_type":"Cardiology","staff_name":"Amey Damle","is_teleconsultation_appointment":"No","provisional_diagnosis":"malaria","icd10_codes":"1F41 (Malaria due to Plasmodium vivax)","consultation_type":"Data added through EMR"},{"appointment_id":"3852","schedule_no":"103767","schedule_date":"23-01-2025","schedule_time":"15:40:00","schedule_end_time":"16:00:00","service_name":"Consultation","service_type":"Ayurveda","staff_name":"Amey Damle","is_teleconsultation_appointment":"No","provisional_diagnosis":"","icd10_codes":"","consultation_type":"Data added through uploading attachments"}]

class SData {
  SData({
    List<GetAppointment>? appointments,}){
    _appointments = appointments;
  }

  SData.fromJson(dynamic json) {
    if (json['appointments'] != null) {
      _appointments = [];
      json['appointments'].forEach((v) {
        _appointments?.add(GetAppointment.fromJson(v));
      });
    }
  }
  List<GetAppointment>? _appointments;
  SData copyWith({  List<GetAppointment>? appointments,
  }) => SData(  appointments: appointments ?? _appointments,
  );
  List<GetAppointment>? get appointments => _appointments;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_appointments != null) {
      map['appointments'] = _appointments?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// appointment_id : "3850"
/// schedule_no : "103765"
/// schedule_date : "23-01-2025"
/// schedule_time : "13:00:00"
/// schedule_end_time : "13:20:00"
/// service_name : "Consultation"
/// service_type : "Cardiology"
/// staff_name : "Amey Damle"
/// is_teleconsultation_appointment : "No"
/// provisional_diagnosis : "malaria"
/// icd10_codes : "1F41 (Malaria due to Plasmodium vivax)"
/// consultation_type : "Data added through EMR"

// class GetAppointment {
//   GetAppointment({
//     String? appointmentId,
//     String? scheduleNo,
//     String? scheduleDate,
//     String? scheduleTime,
//     String? scheduleEndTime,
//     String? serviceName,
//     String? serviceType,
//     String? staffName,
//     String? isTeleconsultationAppointment,
//     String? provisionalDiagnosis,
//     String? icd10Codes,
//     String? consultationType,}){
//     _appointmentId = appointmentId;
//     _scheduleNo = scheduleNo;
//     _scheduleDate = scheduleDate;
//     _scheduleTime = scheduleTime;
//     _scheduleEndTime = scheduleEndTime;
//     _serviceName = serviceName;
//     _serviceType = serviceType;
//     _staffName = staffName;
//     _isTeleconsultationAppointment = isTeleconsultationAppointment;
//     _provisionalDiagnosis = provisionalDiagnosis;
//     _icd10Codes = icd10Codes;
//     _consultationType = consultationType;
//   }
//
//   GetAppointment.fromJson(dynamic json) {
//     _appointmentId = json['appointment_id'];
//     _scheduleNo = json['schedule_no'];
//     _scheduleDate = json['schedule_date'];
//     _scheduleTime = json['schedule_time'];
//     _scheduleEndTime = json['schedule_end_time'];
//     _serviceName = json['service_name'];
//     _serviceType = json['service_type'];
//     _staffName = json['staff_name'];
//     _isTeleconsultationAppointment = json['is_teleconsultation_appointment'];
//     _provisionalDiagnosis = json['provisional_diagnosis'];
//     _icd10Codes = json['icd10_codes'];
//     _consultationType = json['consultation_type'];
//   }
//   String? _appointmentId;
//   String? _scheduleNo;
//   String? _scheduleDate;
//   String? _scheduleTime;
//   String? _scheduleEndTime;
//   String? _serviceName;
//   String? _serviceType;
//   String? _staffName;
//   String? _isTeleconsultationAppointment;
//   String? _provisionalDiagnosis;
//   String? _icd10Codes;
//   String? _consultationType;
//   GetAppointment copyWith({  String? appointmentId,
//     String? scheduleNo,
//     String? scheduleDate,
//     String? scheduleTime,
//     String? scheduleEndTime,
//     String? serviceName,
//     String? serviceType,
//     String? staffName,
//     String? isTeleconsultationAppointment,
//     String? provisionalDiagnosis,
//     String? icd10Codes,
//     String? consultationType,
//   }) => GetAppointment(  appointmentId: appointmentId ?? _appointmentId,
//     scheduleNo: scheduleNo ?? _scheduleNo,
//     scheduleDate: scheduleDate ?? _scheduleDate,
//     scheduleTime: scheduleTime ?? _scheduleTime,
//     scheduleEndTime: scheduleEndTime ?? _scheduleEndTime,
//     serviceName: serviceName ?? _serviceName,
//     serviceType: serviceType ?? _serviceType,
//     staffName: staffName ?? _staffName,
//     isTeleconsultationAppointment: isTeleconsultationAppointment ?? _isTeleconsultationAppointment,
//     provisionalDiagnosis: provisionalDiagnosis ?? _provisionalDiagnosis,
//     icd10Codes: icd10Codes ?? _icd10Codes,
//     consultationType: consultationType ?? _consultationType,
//   );
//   String? get appointmentId => _appointmentId;
//   String? get scheduleNo => _scheduleNo;
//   String? get scheduleDate => _scheduleDate;
//   String? get scheduleTime => _scheduleTime;
//   String? get scheduleEndTime => _scheduleEndTime;
//   String? get serviceName => _serviceName;
//   String? get serviceType => _serviceType;
//   String? get staffName => _staffName;
//   String? get isTeleconsultationAppointment => _isTeleconsultationAppointment;
//   String? get provisionalDiagnosis => _provisionalDiagnosis;
//   String? get icd10Codes => _icd10Codes;
//   String? get consultationType => _consultationType;
//
//   Map<String, dynamic> toJson() {
//     final map = <String, dynamic>{};
//     map['appointment_id'] = _appointmentId;
//     map['schedule_no'] = _scheduleNo;
//     map['schedule_date'] = _scheduleDate;
//     map['schedule_time'] = _scheduleTime;
//     map['schedule_end_time'] = _scheduleEndTime;
//     map['service_name'] = _serviceName;
//     map['service_type'] = _serviceType;
//     map['staff_name'] = _staffName;
//     map['is_teleconsultation_appointment'] = _isTeleconsultationAppointment;
//     map['provisional_diagnosis'] = _provisionalDiagnosis;
//     map['icd10_codes'] = _icd10Codes;
//     map['consultation_type'] = _consultationType;
//     return map;
//   }
//
// }
class GetAppointment {
  GetAppointment({
    String? appointmentId,
    String? scheduleNo,
    String? scheduleDate,
    String? scheduleTime,
    String? scheduleEndTime,
    String? serviceName,
    String? serviceType,
    String? staffName,
    String? isTeleconsultationAppointment,
    String? provisionalDiagnosis,
    String? icd10Codes,
    String? consultationType,
    List<Complaints>? complaints,}){
    _appointmentId = appointmentId;
    _scheduleNo = scheduleNo;
    _scheduleDate = scheduleDate;
    _scheduleTime = scheduleTime;
    _scheduleEndTime = scheduleEndTime;
    _serviceName = serviceName;
    _serviceType = serviceType;
    _staffName = staffName;
    _isTeleconsultationAppointment = isTeleconsultationAppointment;
    _provisionalDiagnosis = provisionalDiagnosis;
    _icd10Codes = icd10Codes;
    _consultationType = consultationType;
    _complaints = complaints;
  }

  GetAppointment.fromJson(dynamic json) {
    _appointmentId = json['appointment_id'];
    _scheduleNo = json['schedule_no'];
    _scheduleDate = json['schedule_date'];
    _scheduleTime = json['schedule_time'];
    _scheduleEndTime = json['schedule_end_time'];
    _serviceName = json['service_name'];
    _serviceType = json['service_type'];
    _staffName = json['staff_name'];
    _isTeleconsultationAppointment = json['is_teleconsultation_appointment'];
    _provisionalDiagnosis = json['provisional_diagnosis'];
    _icd10Codes = json['icd10_codes'];
    _consultationType = json['consultation_type'];
    if (json['complaints'] != null) {
      _complaints = [];
      json['complaints'].forEach((v) {
        _complaints?.add(Complaints.fromJson(v));
      });
    }
  }
  String? _appointmentId;
  String? _scheduleNo;
  String? _scheduleDate;
  String? _scheduleTime;
  String? _scheduleEndTime;
  String? _serviceName;
  String? _serviceType;
  String? _staffName;
  String? _isTeleconsultationAppointment;
  String? _provisionalDiagnosis;
  String? _icd10Codes;
  String? _consultationType;
  List<Complaints>? _complaints;
  GetAppointment copyWith({  String? appointmentId,
    String? scheduleNo,
    String? scheduleDate,
    String? scheduleTime,
    String? scheduleEndTime,
    String? serviceName,
    String? serviceType,
    String? staffName,
    String? isTeleconsultationAppointment,
    String? provisionalDiagnosis,
    String? icd10Codes,
    String? consultationType,
    List<Complaints>? complaints,
  }) => GetAppointment(  appointmentId: appointmentId ?? _appointmentId,
    scheduleNo: scheduleNo ?? _scheduleNo,
    scheduleDate: scheduleDate ?? _scheduleDate,
    scheduleTime: scheduleTime ?? _scheduleTime,
    scheduleEndTime: scheduleEndTime ?? _scheduleEndTime,
    serviceName: serviceName ?? _serviceName,
    serviceType: serviceType ?? _serviceType,
    staffName: staffName ?? _staffName,
    isTeleconsultationAppointment: isTeleconsultationAppointment ?? _isTeleconsultationAppointment,
    provisionalDiagnosis: provisionalDiagnosis ?? _provisionalDiagnosis,
    icd10Codes: icd10Codes ?? _icd10Codes,
    consultationType: consultationType ?? _consultationType,
    complaints: complaints ?? _complaints,
  );
  String? get appointmentId => _appointmentId;
  String? get scheduleNo => _scheduleNo;
  String? get scheduleDate => _scheduleDate;
  String? get scheduleTime => _scheduleTime;
  String? get scheduleEndTime => _scheduleEndTime;
  String? get serviceName => _serviceName;
  String? get serviceType => _serviceType;
  String? get staffName => _staffName;
  String? get isTeleconsultationAppointment => _isTeleconsultationAppointment;
  String? get provisionalDiagnosis => _provisionalDiagnosis;
  String? get icd10Codes => _icd10Codes;
  String? get consultationType => _consultationType;
  List<Complaints>? get complaints => _complaints;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['appointment_id'] = _appointmentId;
    map['schedule_no'] = _scheduleNo;
    map['schedule_date'] = _scheduleDate;
    map['schedule_time'] = _scheduleTime;
    map['schedule_end_time'] = _scheduleEndTime;
    map['service_name'] = _serviceName;
    map['service_type'] = _serviceType;
    map['staff_name'] = _staffName;
    map['is_teleconsultation_appointment'] = _isTeleconsultationAppointment;
    map['provisional_diagnosis'] = _provisionalDiagnosis;
    map['icd10_codes'] = _icd10Codes;
    map['consultation_type'] = _consultationType;
    if (_complaints != null) {
      map['complaints'] = _complaints?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// cheif_complaints_instance_id : "18644"
/// chief_complaint_id : "3"
/// duration : "2"
/// patient_id : "4868"
/// schedule_id : "3765"
/// service_id : "7119"
/// consultation_id : "1007"
/// added_on : "23-01-2025 06:08 AM"
/// added_by : "Amey Damle"
/// deleted : "0"
/// chief_complaint : "Fever"

class Complaints {
  Complaints({
    String? cheifComplaintsInstanceId,
    String? chiefComplaintId,
    String? duration,
    String? patientId,
    String? scheduleId,
    String? serviceId,
    String? consultationId,
    String? addedOn,
    String? addedBy,
    String? deleted,
    String? chiefComplaint,}){
    _cheifComplaintsInstanceId = cheifComplaintsInstanceId;
    _chiefComplaintId = chiefComplaintId;
    _duration = duration;
    _patientId = patientId;
    _scheduleId = scheduleId;
    _serviceId = serviceId;
    _consultationId = consultationId;
    _addedOn = addedOn;
    _addedBy = addedBy;
    _deleted = deleted;
    _chiefComplaint = chiefComplaint;
  }

  Complaints.fromJson(dynamic json) {
    _cheifComplaintsInstanceId = json['cheif_complaints_instance_id'];
    _chiefComplaintId = json['chief_complaint_id'];
    _duration = json['duration'];
    _patientId = json['patient_id'];
    _scheduleId = json['schedule_id'];
    _serviceId = json['service_id'];
    _consultationId = json['consultation_id'];
    _addedOn = json['added_on'];
    _addedBy = json['added_by'];
    _deleted = json['deleted'];
    _chiefComplaint = json['chief_complaint'];
  }
  String? _cheifComplaintsInstanceId;
  String? _chiefComplaintId;
  String? _duration;
  String? _patientId;
  String? _scheduleId;
  String? _serviceId;
  String? _consultationId;
  String? _addedOn;
  String? _addedBy;
  String? _deleted;
  String? _chiefComplaint;
  Complaints copyWith({  String? cheifComplaintsInstanceId,
    String? chiefComplaintId,
    String? duration,
    String? patientId,
    String? scheduleId,
    String? serviceId,
    String? consultationId,
    String? addedOn,
    String? addedBy,
    String? deleted,
    String? chiefComplaint,
  }) => Complaints(  cheifComplaintsInstanceId: cheifComplaintsInstanceId ?? _cheifComplaintsInstanceId,
    chiefComplaintId: chiefComplaintId ?? _chiefComplaintId,
    duration: duration ?? _duration,
    patientId: patientId ?? _patientId,
    scheduleId: scheduleId ?? _scheduleId,
    serviceId: serviceId ?? _serviceId,
    consultationId: consultationId ?? _consultationId,
    addedOn: addedOn ?? _addedOn,
    addedBy: addedBy ?? _addedBy,
    deleted: deleted ?? _deleted,
    chiefComplaint: chiefComplaint ?? _chiefComplaint,
  );
  String? get cheifComplaintsInstanceId => _cheifComplaintsInstanceId;
  String? get chiefComplaintId => _chiefComplaintId;
  String? get duration => _duration;
  String? get patientId => _patientId;
  String? get scheduleId => _scheduleId;
  String? get serviceId => _serviceId;
  String? get consultationId => _consultationId;
  String? get addedOn => _addedOn;
  String? get addedBy => _addedBy;
  String? get deleted => _deleted;
  String? get chiefComplaint => _chiefComplaint;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['cheif_complaints_instance_id'] = _cheifComplaintsInstanceId;
    map['chief_complaint_id'] = _chiefComplaintId;
    map['duration'] = _duration;
    map['patient_id'] = _patientId;
    map['schedule_id'] = _scheduleId;
    map['service_id'] = _serviceId;
    map['consultation_id'] = _consultationId;
    map['added_on'] = _addedOn;
    map['added_by'] = _addedBy;
    map['deleted'] = _deleted;
    map['chief_complaint'] = _chiefComplaint;
    return map;
  }

}