/// sCode : 200
/// sMessage : "Patient data fetched successfully"
/// sData : {"patients":[{"patient_id":"4853","patient_no":"RA-A44-AAA4846","patient_name":"amey ","mobile":"","email":"","date_of_birth":"1995-01-16","gender":"Male","age":"30","age_type":"Years","clinic":"Damle Clinic","image_name":"","abha_address":"","image_path":"images/male-thumbnail.png"}]}

class SearchPatient {
  SearchPatient({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  SearchPatient.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
SearchPatient copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => SearchPatient(  sCode: sCode ?? _sCode,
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

/// patients : [{"patient_id":"4853","patient_no":"RA-A44-AAA4846","patient_name":"amey ","mobile":"","email":"","date_of_birth":"1995-01-16","gender":"Male","age":"30","age_type":"Years","clinic":"Damle Clinic","image_name":"","abha_address":"","image_path":"images/male-thumbnail.png"}]

class SData {
  SData({
      List<Patients>? patients,}){
    _patients = patients;
}

  SData.fromJson(dynamic json) {
    if (json['patients'] != null) {
      _patients = [];
      json['patients'].forEach((v) {
        _patients?.add(Patients.fromJson(v));
      });
    }
  }
  List<Patients>? _patients;
SData copyWith({  List<Patients>? patients,
}) => SData(  patients: patients ?? _patients,
);
  List<Patients>? get patients => _patients;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_patients != null) {
      map['patients'] = _patients?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// patient_id : "4853"
/// patient_no : "RA-A44-AAA4846"
/// patient_name : "amey "
/// mobile : ""
/// email : ""
/// date_of_birth : "1995-01-16"
/// gender : "Male"
/// age : "30"
/// age_type : "Years"
/// clinic : "Damle Clinic"
/// image_name : ""
/// abha_address : ""
/// image_path : "images/male-thumbnail.png"

class Patients {
  Patients({
      String? patientId, 
      String? patientNo, 
      String? patientName, 
      String? mobile, 
      String? email, 
      String? dateOfBirth, 
      String? gender, 
      String? age, 
      String? ageType, 
      String? clinic, 
      String? imageName, 
      String? abhaAddress,
      String? imageNameBase64,
      String? imagePath,}){
    _patientId = patientId;
    _patientNo = patientNo;
    _patientName = patientName;
    _mobile = mobile;
    _email = email;
    _dateOfBirth = dateOfBirth;
    _gender = gender;
    _age = age;
    _ageType = ageType;
    _clinic = clinic;
    _imageName = imageName;
    _abhaAddress = abhaAddress;
    _imageNameBase64=imageNameBase64;
    _imagePath = imagePath;
}

  set age(String? value) {
    _age = value;
  }

  Patients.fromJson(dynamic json) {
    _patientId = json['patient_id'];
    _patientNo = json['patient_no'];
    _patientName = json['patient_name'];
    _mobile = json['mobile'];
    _email = json['email'];
    _dateOfBirth = json['date_of_birth'];
    _gender = json['gender'];
    _age = json['age'];
    _ageType = json['age_type'];
    _clinic = json['clinic'];
    _imageName = json['image_name'];
    _abhaAddress = json['abha_address'];
    _imageNameBase64=json['image_name_base64'];
    _imagePath = json['image_path'];
  }
  String? _patientId;
  String? _patientNo;
  String? _patientName;
  String? _mobile;
  String? _email;
  String? _dateOfBirth;
  String? _gender;
  String? _age;
  String? _ageType;
  String? _clinic;
  String? _imageName;
  String? _abhaAddress;
  String? _imageNameBase64;
  String? _imagePath;
Patients copyWith({  String? patientId,
  String? patientNo,
  String? patientName,
  String? mobile,
  String? email,
  String? dateOfBirth,
  String? gender,
  String? age,
  String? ageType,
  String? clinic,
  String? imageName,
  String? abhaAddress,
  String? imageNameBase64,
  String? imagePath,
}) => Patients(  patientId: patientId ?? _patientId,
  patientNo: patientNo ?? _patientNo,
  patientName: patientName ?? _patientName,
  mobile: mobile ?? _mobile,
  email: email ?? _email,
  dateOfBirth: dateOfBirth ?? _dateOfBirth,
  gender: gender ?? _gender,
  age: age ?? _age,
  ageType: ageType ?? _ageType,
  clinic: clinic ?? _clinic,
  imageName: imageName ?? _imageName,
  abhaAddress: abhaAddress ?? _abhaAddress,
  imageNameBase64: imageNameBase64 ?? _imageNameBase64,
  imagePath: imagePath ?? _imagePath,
);
  String? get patientId => _patientId;
  String? get patientNo => _patientNo;
  String? get patientName => _patientName;
  String? get mobile => _mobile;
  String? get email => _email;
  String? get dateOfBirth => _dateOfBirth;
  String? get gender => _gender;
  String? get age => _age;
  String? get ageType => _ageType;
  String? get clinic => _clinic;
  String? get imageName => _imageName;
  String? get abhaAddress => _abhaAddress;
  String? get imageNameBase64 => _imageNameBase64;
  String? get imagePath => _imagePath;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['patient_id'] = _patientId;
    map['patient_no'] = _patientNo;
    map['patient_name'] = _patientName;
    map['mobile'] = _mobile;
    map['email'] = _email;
    map['date_of_birth'] = _dateOfBirth;
    map['gender'] = _gender;
    map['age'] = _age;
    map['age_type'] = _ageType;
    map['clinic'] = _clinic;
    map['image_name'] = _imageName;
    map['abha_address'] = _abhaAddress;
    map['image_name_base64']=_imageNameBase64;
    map['image_path'] = _imagePath;
    return map;
  }

  set patientNo(String? value) {
    _patientNo = value;
  }
}