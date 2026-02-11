/// sCode : 200
/// sMessage : "Upcoming Appointments fetched successfully"
/// sData : {"appointments":[{"appointment_id":4506,"date":"2025-03-28","time":"13:20","patient_id":5011,"patient_no":"TH-A01-AAA4991","name":"divya ","service_type":"Cardiology","service":"Consultation"},{"appointment_id":4507,"date":"2025-03-28","time":"14:00","patient_id":4969,"patient_no":"TH-A01-AAA4949","name":"sima pawar ","service_type":"Cardiology","service":"Consultation"}]}

class UpcomingAppointments {
  UpcomingAppointments({
    num? sCode,
    String? sMessage,
    SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
  }

  UpcomingAppointments.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
  UpcomingAppointments copyWith({  num? sCode,
    String? sMessage,
    SData? sData,
  }) => UpcomingAppointments(  sCode: sCode ?? _sCode,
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

/// appointments : [{"appointment_id":4506,"date":"2025-03-28","time":"13:20","patient_id":5011,"patient_no":"TH-A01-AAA4991","name":"divya ","service_type":"Cardiology","service":"Consultation"},{"appointment_id":4507,"date":"2025-03-28","time":"14:00","patient_id":4969,"patient_no":"TH-A01-AAA4949","name":"sima pawar ","service_type":"Cardiology","service":"Consultation"}]

class SData {
  SData({
    List<Appointments>? appointments,}){
    _appointments = appointments;
  }

  SData.fromJson(dynamic json) {
    if (json['appointments'] != null) {
      _appointments = [];
      json['appointments'].forEach((v) {
        _appointments?.add(Appointments.fromJson(v));
      });
    }
  }
  List<Appointments>? _appointments;
  SData copyWith({  List<Appointments>? appointments,
  }) => SData(  appointments: appointments ?? _appointments,
  );
  List<Appointments>? get appointments => _appointments;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_appointments != null) {
      map['appointments'] = _appointments?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// appointment_id : 4506
/// date : "2025-03-28"
/// time : "13:20"
/// patient_id : 5011
/// patient_no : "TH-A01-AAA4991"
/// name : "divya "
/// service_type : "Cardiology"
/// service : "Consultation"

class Appointments {
  Appointments({
    num? appointmentId,
    String? date,
    String? time,
    num? patientId,
    String? patientNo,
    String? name,
    String? serviceType,
    String? service,}){
    _appointmentId = appointmentId;
    _date = date;
    _time = time;
    _patientId = patientId;
    _patientNo = patientNo;
    _name = name;
    _serviceType = serviceType;
    _service = service;
  }

  Appointments.fromJson(dynamic json) {
    _appointmentId = json['appointment_id'];
    _date = json['date'];
    _time = json['time'];
    _patientId = json['patient_id'];
    _patientNo = json['patient_no'];
    _name = json['name'];
    _serviceType = json['service_type'];
    _service = json['service'];
  }
  num? _appointmentId;
  String? _date;
  String? _time;
  num? _patientId;
  String? _patientNo;
  String? _name;
  String? _serviceType;
  String? _service;
  Appointments copyWith({  num? appointmentId,
    String? date,
    String? time,
    num? patientId,
    String? patientNo,
    String? name,
    String? serviceType,
    String? service,
  }) => Appointments(  appointmentId: appointmentId ?? _appointmentId,
    date: date ?? _date,
    time: time ?? _time,
    patientId: patientId ?? _patientId,
    patientNo: patientNo ?? _patientNo,
    name: name ?? _name,
    serviceType: serviceType ?? _serviceType,
    service: service ?? _service,
  );
  num? get appointmentId => _appointmentId;
  String? get date => _date;
  String? get time => _time;
  num? get patientId => _patientId;
  String? get patientNo => _patientNo;
  String? get name => _name;
  String? get serviceType => _serviceType;
  String? get service => _service;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['appointment_id'] = _appointmentId;
    map['date'] = _date;
    map['time'] = _time;
    map['patient_id'] = _patientId;
    map['patient_no'] = _patientNo;
    map['name'] = _name;
    map['service_type'] = _serviceType;
    map['service'] = _service;
    return map;
  }

}