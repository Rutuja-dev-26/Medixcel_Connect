/// patientName : "DEMO PATIENT"
/// date : "27-Apr-2020"
/// complaints : ""
/// diagnosis : ""
/// advice : "AVOID OILY AND SPICY FOOD"
/// medications : [{"name":"DEMO MEDICINE 1","dosage":"1","formulation":"TAB","quantity":"20 Tab","frequency":"1 Morning, 1 Night (Before Food)"},{"name":"DEMO MEDICINE 2","dosage":"1","formulation":"CAP","quantity":"20 Cap","frequency":"1 Morning, 1 Night (Before Food)"},{"name":"DEMO MEDICINE 3","dosage":"1","formulation":"TAB","quantity":"40 Tab","frequency":"1 Morning, 1 Aft, 1 Eve, 1 Night (After Food)"},{"name":"DEMO MEDICINE 4","dosage":"1/2","formulation":"TAB","quantity":"10 Tab","frequency":"1/2 Morning, 1/2 Night (After Food)"}]

class ExtractPrescriptionResponse {
  ExtractPrescriptionResponse({
      String? patientName, 
      String? date, 
      String? complaints, 
      String? diagnosis, 
      String? advice, 
      List<Medications>? medications,}){
    _patientName = patientName;
    _date = date;
    _complaints = complaints;
    _diagnosis = diagnosis;
    _advice = advice;
    _medications = medications;
}

  ExtractPrescriptionResponse.fromJson(dynamic json) {
    _patientName = json['patientName'];
    _date = json['date'];
    _complaints = json['complaints'];
    _diagnosis = json['diagnosis'];
    _advice = json['advice'];
    if (json['medications'] != null) {
      _medications = [];
      json['medications'].forEach((v) {
        _medications?.add(Medications.fromJson(v));
      });
    }
  }
  String? _patientName;
  String? _date;
  String? _complaints;
  String? _diagnosis;
  String? _advice;
  List<Medications>? _medications;
ExtractPrescriptionResponse copyWith({  String? patientName,
  String? date,
  String? complaints,
  String? diagnosis,
  String? advice,
  List<Medications>? medications,
}) => ExtractPrescriptionResponse(  patientName: patientName ?? _patientName,
  date: date ?? _date,
  complaints: complaints ?? _complaints,
  diagnosis: diagnosis ?? _diagnosis,
  advice: advice ?? _advice,
  medications: medications ?? _medications,
);
  String? get patientName => _patientName;
  String? get date => _date;
  String? get complaints => _complaints;
  String? get diagnosis => _diagnosis;
  String? get advice => _advice;
  List<Medications>? get medications => _medications;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['patientName'] = _patientName;
    map['date'] = _date;
    map['complaints'] = _complaints;
    map['diagnosis'] = _diagnosis;
    map['advice'] = _advice;
    if (_medications != null) {
      map['medications'] = _medications?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// name : "DEMO MEDICINE 1"
/// dosage : "1"
/// formulation : "TAB"
/// quantity : "20 Tab"
/// frequency : "1 Morning, 1 Night (Before Food)"

class Medications {
  Medications({
      String? name, 
      String? dosage, 
      String? formulation, 
      String? quantity, 
      String? frequency,}){
    _name = name;
    _dosage = dosage;
    _formulation = formulation;
    _quantity = quantity;
    _frequency = frequency;
}

  Medications.fromJson(dynamic json) {
    _name = json['name'];
    _dosage = json['dosage'];
    _formulation = json['formulation'];
    _quantity = json['quantity'];
    _frequency = json['frequency'];
  }
  String? _name;
  String? _dosage;
  String? _formulation;
  String? _quantity;
  String? _frequency;
Medications copyWith({  String? name,
  String? dosage,
  String? formulation,
  String? quantity,
  String? frequency,
}) => Medications(  name: name ?? _name,
  dosage: dosage ?? _dosage,
  formulation: formulation ?? _formulation,
  quantity: quantity ?? _quantity,
  frequency: frequency ?? _frequency,
);
  String? get name => _name;
  String? get dosage => _dosage;
  String? get formulation => _formulation;
  String? get quantity => _quantity;
  String? get frequency => _frequency;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['name'] = _name;
    map['dosage'] = _dosage;
    map['formulation'] = _formulation;
    map['quantity'] = _quantity;
    map['frequency'] = _frequency;
    return map;
  }

}