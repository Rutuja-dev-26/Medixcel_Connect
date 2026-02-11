/// sCode : 200
/// sMessage : "Available services fetched successfully"
/// sData : {"available_services":[{"service_id":"5190","service_name":"Consultation","service_type_id":"1","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"General Practice","validity_type_id":"1","validity":"2","rate":100},{"service_id":"5192","service_name":"Consultation","service_type_id":"16","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"Dental","validity_type_id":"1","validity":"3","rate":150},{"service_id":"5195","service_name":"Consultation","service_type_id":"18","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"Cardiology","validity_type_id":"1","validity":"4","rate":175},{"service_id":"5791","service_name":"Follow-up","service_type_id":"1","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"General Practice","validity_type_id":"1","validity":"2","rate":200}]}

class GetAvailableServices {
  GetAvailableServices({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  GetAvailableServices.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
GetAvailableServices copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => GetAvailableServices(  sCode: sCode ?? _sCode,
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

/// available_services : [{"service_id":"5190","service_name":"Consultation","service_type_id":"1","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"General Practice","validity_type_id":"1","validity":"2","rate":100},{"service_id":"5192","service_name":"Consultation","service_type_id":"16","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"Dental","validity_type_id":"1","validity":"3","rate":150},{"service_id":"5195","service_name":"Consultation","service_type_id":"18","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"Cardiology","validity_type_id":"1","validity":"4","rate":175},{"service_id":"5791","service_name":"Follow-up","service_type_id":"1","internal_code":null,"status":"1","is_audio_teleconsultation":"1","is_video_teleconsultation":"1","service_type":"General Practice","validity_type_id":"1","validity":"2","rate":200}]

class SData {
  SData({
      List<AvailableServices>? availableServices,}){
    _availableServices = availableServices;
}

  SData.fromJson(dynamic json) {
    if (json['available_services'] != null) {
      _availableServices = [];
      json['available_services'].forEach((v) {
        _availableServices?.add(AvailableServices.fromJson(v));
      });
    }
  }
  List<AvailableServices>? _availableServices;
SData copyWith({  List<AvailableServices>? availableServices,
}) => SData(  availableServices: availableServices ?? _availableServices,
);
  List<AvailableServices>? get availableServices => _availableServices;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_availableServices != null) {
      map['available_services'] = _availableServices?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// service_id : "5190"
/// service_name : "Consultation"
/// service_type_id : "1"
/// internal_code : null
/// status : "1"
/// is_audio_teleconsultation : "1"
/// is_video_teleconsultation : "1"
/// service_type : "General Practice"
/// validity_type_id : "1"
/// validity : "2"
/// rate : 100

class AvailableServices {
  AvailableServices({
      String? serviceId, 
      String? serviceName, 
      String? serviceTypeId, 
      dynamic internalCode, 
      String? status, 
      String? isAudioTeleconsultation, 
      String? isVideoTeleconsultation, 
      String? serviceType, 
      String? validityTypeId, 
      String? validity, 
      num? rate,}){
    _serviceId = serviceId;
    _serviceName = serviceName;
    _serviceTypeId = serviceTypeId;
    _internalCode = internalCode;
    _status = status;
    _isAudioTeleconsultation = isAudioTeleconsultation;
    _isVideoTeleconsultation = isVideoTeleconsultation;
    _serviceType = serviceType;
    _validityTypeId = validityTypeId;
    _validity = validity;
    _rate = rate;
}

  AvailableServices.fromJson(dynamic json) {
    _serviceId = json['service_id'];
    _serviceName = json['service_name'];
    _serviceTypeId = json['service_type_id'];
    _internalCode = json['internal_code'];
    _status = json['status'];
    _isAudioTeleconsultation = json['is_audio_teleconsultation'];
    _isVideoTeleconsultation = json['is_video_teleconsultation'];
    _serviceType = json['service_type'];
    _validityTypeId = json['validity_type_id'];
    _validity = json['validity'];
    _rate = json['rate'];
  }
  String? _serviceId;
  String? _serviceName;
  String? _serviceTypeId;
  dynamic _internalCode;
  String? _status;
  String? _isAudioTeleconsultation;
  String? _isVideoTeleconsultation;
  String? _serviceType;
  String? _validityTypeId;
  String? _validity;
  num? _rate;
AvailableServices copyWith({  String? serviceId,
  String? serviceName,
  String? serviceTypeId,
  dynamic internalCode,
  String? status,
  String? isAudioTeleconsultation,
  String? isVideoTeleconsultation,
  String? serviceType,
  String? validityTypeId,
  String? validity,
  num? rate,
}) => AvailableServices(  serviceId: serviceId ?? _serviceId,
  serviceName: serviceName ?? _serviceName,
  serviceTypeId: serviceTypeId ?? _serviceTypeId,
  internalCode: internalCode ?? _internalCode,
  status: status ?? _status,
  isAudioTeleconsultation: isAudioTeleconsultation ?? _isAudioTeleconsultation,
  isVideoTeleconsultation: isVideoTeleconsultation ?? _isVideoTeleconsultation,
  serviceType: serviceType ?? _serviceType,
  validityTypeId: validityTypeId ?? _validityTypeId,
  validity: validity ?? _validity,
  rate: rate ?? _rate,
);
  String? get serviceId => _serviceId;
  String? get serviceName => _serviceName;
  String? get serviceTypeId => _serviceTypeId;
  dynamic get internalCode => _internalCode;
  String? get status => _status;
  String? get isAudioTeleconsultation => _isAudioTeleconsultation;
  String? get isVideoTeleconsultation => _isVideoTeleconsultation;
  String? get serviceType => _serviceType;
  String? get validityTypeId => _validityTypeId;
  String? get validity => _validity;
  num? get rate => _rate;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['service_id'] = _serviceId;
    map['service_name'] = _serviceName;
    map['service_type_id'] = _serviceTypeId;
    map['internal_code'] = _internalCode;
    map['status'] = _status;
    map['is_audio_teleconsultation'] = _isAudioTeleconsultation;
    map['is_video_teleconsultation'] = _isVideoTeleconsultation;
    map['service_type'] = _serviceType;
    map['validity_type_id'] = _validityTypeId;
    map['validity'] = _validity;
    map['rate'] = _rate;
    return map;
  }

}