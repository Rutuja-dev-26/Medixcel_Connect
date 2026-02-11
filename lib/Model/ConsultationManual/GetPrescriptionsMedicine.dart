/// sCode : 200
/// sMessage : "Prescriptions fetched successfully"
/// sData : {"prescriptions":[{"drug_id":"1","drug_code":"M0001","drug_name":"ACE- Proxyvon","generic_name":"Acetaminophen","formulation":"Tablet","strength":"Aclofenac(100)+ Paracetamol (500)","dosage":"","drug_for":"","instructions":"","usefull_in_diseases":"Fever & Pain","side_effects":"","category":"B","drug_interaction":"Alcohol, Domperidone, Metaclopramide","contra_indication":"","manufacturer":"Wockhardt","in_stock":"0","product_cost":"34","product_price":"0","r_o_a":"Oral","specialisation":"","creation_date":"2013-10-25","creation_time":"04:36:00","creation_user_id":"1","last_update_date":"2016-07-18","last_update_time":"01:01:13","last_update_user_id":"4","share_with_pharmacies":"1","create_product":"0","is_injectable":"0","is_antibiotic":"0","is_anesthesia":"0","clinic_id":null,"is_pain_killer":"0","is_anti_hypertensive":"0","is_ivs":"0","is_diabetic":"0","is_anti_coagulants":"0","drug_batch_no":null,"drug_expiry_date":null,"drug_hsn_code":null,"status":"1","medicine_type":null}]}

class GetPrescriptionsMedicine {
  GetPrescriptionsMedicine({
    num? sCode,
    String? sMessage,
    SData? sData,
  }) {
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
  }

  GetPrescriptionsMedicine.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
  GetPrescriptionsMedicine copyWith({
    num? sCode,
    String? sMessage,
    SData? sData,
  }) =>
      GetPrescriptionsMedicine(
        sCode: sCode ?? _sCode,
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

/// prescriptions : [{"drug_id":"1","drug_code":"M0001","drug_name":"ACE- Proxyvon","generic_name":"Acetaminophen","formulation":"Tablet","strength":"Aclofenac(100)+ Paracetamol (500)","dosage":"","drug_for":"","instructions":"","usefull_in_diseases":"Fever & Pain","side_effects":"","category":"B","drug_interaction":"Alcohol, Domperidone, Metaclopramide","contra_indication":"","manufacturer":"Wockhardt","in_stock":"0","product_cost":"34","product_price":"0","r_o_a":"Oral","specialisation":"","creation_date":"2013-10-25","creation_time":"04:36:00","creation_user_id":"1","last_update_date":"2016-07-18","last_update_time":"01:01:13","last_update_user_id":"4","share_with_pharmacies":"1","create_product":"0","is_injectable":"0","is_antibiotic":"0","is_anesthesia":"0","clinic_id":null,"is_pain_killer":"0","is_anti_hypertensive":"0","is_ivs":"0","is_diabetic":"0","is_anti_coagulants":"0","drug_batch_no":null,"drug_expiry_date":null,"drug_hsn_code":null,"status":"1","medicine_type":null}]

class SData {
  SData({
    List<Prescriptions>? prescriptions,
  }) {
    _prescriptions = prescriptions;
  }

  SData.fromJson(dynamic json) {
    if (json['prescriptions'] != null) {
      _prescriptions = [];
      json['prescriptions'].forEach((v) {
        _prescriptions?.add(Prescriptions.fromJson(v));
      });
    }
  }
  List<Prescriptions>? _prescriptions;
  SData copyWith({
    List<Prescriptions>? prescriptions,
  }) =>
      SData(
        prescriptions: prescriptions ?? _prescriptions,
      );
  List<Prescriptions>? get prescriptions => _prescriptions;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_prescriptions != null) {
      map['prescriptions'] = _prescriptions?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// drug_id : "1"
/// drug_code : "M0001"
/// drug_name : "ACE- Proxyvon"
/// generic_name : "Acetaminophen"
/// formulation : "Tablet"
/// strength : "Aclofenac(100)+ Paracetamol (500)"
/// dosage : ""
/// drug_for : ""
/// instructions : ""
/// usefull_in_diseases : "Fever & Pain"
/// side_effects : ""
/// category : "B"
/// drug_interaction : "Alcohol, Domperidone, Metaclopramide"
/// contra_indication : ""
/// manufacturer : "Wockhardt"
/// in_stock : "0"
/// product_cost : "34"
/// product_price : "0"
/// r_o_a : "Oral"
/// specialisation : ""
/// creation_date : "2013-10-25"
/// creation_time : "04:36:00"
/// creation_user_id : "1"
/// last_update_date : "2016-07-18"
/// last_update_time : "01:01:13"
/// last_update_user_id : "4"
/// share_with_pharmacies : "1"
/// create_product : "0"
/// is_injectable : "0"
/// is_antibiotic : "0"
/// is_anesthesia : "0"
/// clinic_id : null
/// is_pain_killer : "0"
/// is_anti_hypertensive : "0"
/// is_ivs : "0"
/// is_diabetic : "0"
/// is_anti_coagulants : "0"
/// drug_batch_no : null
/// drug_expiry_date : null
/// drug_hsn_code : null
/// status : "1"
/// medicine_type : null

class Prescriptions {
  Prescriptions({
    bool? isSelected,
    String? drugId,
    String? drugCode,
    String? drugName,
    String? genericName,
    String? formulation,
    String? strength,
    String? dosage,
    String? timing,
    String? duration,
    String? drugFor,
    String? frequency,
    String? days,
    String? instructions,
    String? usefullInDiseases,
    String? sideEffects,
    String? category,
    String? drugInteraction,
    String? contraIndication,
    String? manufacturer,
    String? inStock,
    String? productCost,
    String? productPrice,
    String? rOA,
    String? specialisation,
    String? creationDate,
    String? creationTime,
    String? creationUserId,
    String? lastUpdateDate,
    String? lastUpdateTime,
    String? lastUpdateUserId,
    String? shareWithPharmacies,
    String? createProduct,
    String? isInjectable,
    String? isAntibiotic,
    String? isAnesthesia,
    dynamic clinicId,
    String? isPainKiller,
    String? isAntiHypertensive,
    String? isIvs,
    String? isDiabetic,
    String? isAntiCoagulants,
    dynamic drugBatchNo,
    dynamic drugExpiryDate,
    dynamic drugHsnCode,
    String? status,
    dynamic medicineType,
  }) {
    _isSelected = isSelected;
    _drugId = drugId;
    _drugCode = drugCode;
    _drugName = drugName;
    _genericName = genericName;
    _formulation = formulation;
    _strength = strength;
    _dosage = dosage;
    _timing = timing;
    _duration=duration;
    _drugFor = drugFor;
    _frequency = frequency;
    _days = days;
    _instructions = instructions;
    _usefullInDiseases = usefullInDiseases;
    _sideEffects = sideEffects;
    _category = category;
    _drugInteraction = drugInteraction;
    _contraIndication = contraIndication;
    _manufacturer = manufacturer;
    _inStock = inStock;
    _productCost = productCost;
    _productPrice = productPrice;
    _rOA = rOA;
    _specialisation = specialisation;
    _creationDate = creationDate;
    _creationTime = creationTime;
    _creationUserId = creationUserId;
    _lastUpdateDate = lastUpdateDate;
    _lastUpdateTime = lastUpdateTime;
    _lastUpdateUserId = lastUpdateUserId;
    _shareWithPharmacies = shareWithPharmacies;
    _createProduct = createProduct;
    _isInjectable = isInjectable;
    _isAntibiotic = isAntibiotic;
    _isAnesthesia = isAnesthesia;
    _clinicId = clinicId;
    _isPainKiller = isPainKiller;
    _isAntiHypertensive = isAntiHypertensive;
    _isIvs = isIvs;
    _isDiabetic = isDiabetic;
    _isAntiCoagulants = isAntiCoagulants;
    _drugBatchNo = drugBatchNo;
    _drugExpiryDate = drugExpiryDate;
    _drugHsnCode = drugHsnCode;
    _status = status;
    _medicineType = medicineType;
  }

  set duration(String? value) {
    _duration = value;
  }

  Prescriptions.fromJson(dynamic json) {
    _isSelected = json['isSelected'];
    _drugId = json['drug_id'];
    _drugCode = json['drug_code'];
    _drugName = json['drug_name'];
    _genericName = json['generic_name'];
    _formulation = json['formulation'];
    _strength = json['strength'];
    _dosage = json['dosage'];
    _timing = json['timing'];
    _duration =json['duration'];
    _drugFor = json['drug_for'];
    _frequency = json['drug_id'];
    _days = json['drug_id'];
    _instructions = json['instructions'];
    _usefullInDiseases = json['usefull_in_diseases'];
    _sideEffects = json['side_effects'];
    _category = json['category'];
    _drugInteraction = json['drug_interaction'];
    _contraIndication = json['contra_indication'];
    _manufacturer = json['manufacturer'];
    _inStock = json['in_stock'];
    _productCost = json['product_cost'];
    _productPrice = json['product_price'];
    _rOA = json['r_o_a'];
    _specialisation = json['specialisation'];
    _creationDate = json['creation_date'];
    _creationTime = json['creation_time'];
    _creationUserId = json['creation_user_id'];
    _lastUpdateDate = json['last_update_date'];
    _lastUpdateTime = json['last_update_time'];
    _lastUpdateUserId = json['last_update_user_id'];
    _shareWithPharmacies = json['share_with_pharmacies'];
    _createProduct = json['create_product'];
    _isInjectable = json['is_injectable'];
    _isAntibiotic = json['is_antibiotic'];
    _isAnesthesia = json['is_anesthesia'];
    _clinicId = json['clinic_id'];
    _isPainKiller = json['is_pain_killer'];
    _isAntiHypertensive = json['is_anti_hypertensive'];
    _isIvs = json['is_ivs'];
    _isDiabetic = json['is_diabetic'];
    _isAntiCoagulants = json['is_anti_coagulants'];
    _drugBatchNo = json['drug_batch_no'];
    _drugExpiryDate = json['drug_expiry_date'];
    _drugHsnCode = json['drug_hsn_code'];
    _status = json['status'];
    _medicineType = json['medicine_type'];
  }
  bool? _isSelected;
  String? _drugId;
  String? _drugCode;
  String? _drugName;
  String? _genericName;
  String? _formulation;
  String? _strength;
  String? _dosage;
  String? _timing;
  String? _duration;
  String? _drugFor;
  String? _frequency;
  String? _days;
  String? _instructions;
  String? _usefullInDiseases;
  String? _sideEffects;
  String? _category;
  String? _drugInteraction;
  String? _contraIndication;
  String? _manufacturer;
  String? _inStock;
  String? _productCost;
  String? _productPrice;
  String? _rOA;
  String? _specialisation;
  String? _creationDate;
  String? _creationTime;
  String? _creationUserId;
  String? _lastUpdateDate;
  String? _lastUpdateTime;
  String? _lastUpdateUserId;
  String? _shareWithPharmacies;
  String? _createProduct;
  String? _isInjectable;
  String? _isAntibiotic;
  String? _isAnesthesia;
  dynamic _clinicId;
  String? _isPainKiller;
  String? _isAntiHypertensive;
  String? _isIvs;
  String? _isDiabetic;
  String? _isAntiCoagulants;
  dynamic _drugBatchNo;
  dynamic _drugExpiryDate;
  dynamic _drugHsnCode;
  String? _status;
  dynamic _medicineType;
  Prescriptions copyWith({
    bool? isSelected,
    String? drugId,
    String? drugCode,
    String? drugName,
    String? genericName,
    String? formulation,
    String? strength,
    String? dosage,
    String? timing,
    String? duration,
    String? drugFor,
    String? frequency,
    String? days,
    String? instructions,
    String? usefullInDiseases,
    String? sideEffects,
    String? category,
    String? drugInteraction,
    String? contraIndication,
    String? manufacturer,
    String? inStock,
    String? productCost,
    String? productPrice,
    String? rOA,
    String? specialisation,
    String? creationDate,
    String? creationTime,
    String? creationUserId,
    String? lastUpdateDate,
    String? lastUpdateTime,
    String? lastUpdateUserId,
    String? shareWithPharmacies,
    String? createProduct,
    String? isInjectable,
    String? isAntibiotic,
    String? isAnesthesia,
    dynamic clinicId,
    String? isPainKiller,
    String? isAntiHypertensive,
    String? isIvs,
    String? isDiabetic,
    String? isAntiCoagulants,
    dynamic drugBatchNo,
    dynamic drugExpiryDate,
    dynamic drugHsnCode,
    String? status,
    dynamic medicineType,
  }) =>
      Prescriptions(
        isSelected: isSelected ?? _isSelected,
        drugId: drugId ?? _drugId,
        drugCode: drugCode ?? _drugCode,
        drugName: drugName ?? _drugName,
        genericName: genericName ?? _genericName,
        formulation: formulation ?? _formulation,
        strength: strength ?? _strength,
        dosage: dosage ?? _dosage,
        timing: timing ?? _timing,
        duration :duration ?? _duration,
        drugFor: drugFor ?? _drugFor,
        frequency: frequency ?? _frequency,
        days: days ?? _days,
        instructions: instructions ?? _instructions,
        usefullInDiseases: usefullInDiseases ?? _usefullInDiseases,
        sideEffects: sideEffects ?? _sideEffects,
        category: category ?? _category,
        drugInteraction: drugInteraction ?? _drugInteraction,
        contraIndication: contraIndication ?? _contraIndication,
        manufacturer: manufacturer ?? _manufacturer,
        inStock: inStock ?? _inStock,
        productCost: productCost ?? _productCost,
        productPrice: productPrice ?? _productPrice,
        rOA: rOA ?? _rOA,
        specialisation: specialisation ?? _specialisation,
        creationDate: creationDate ?? _creationDate,
        creationTime: creationTime ?? _creationTime,
        creationUserId: creationUserId ?? _creationUserId,
        lastUpdateDate: lastUpdateDate ?? _lastUpdateDate,
        lastUpdateTime: lastUpdateTime ?? _lastUpdateTime,
        lastUpdateUserId: lastUpdateUserId ?? _lastUpdateUserId,
        shareWithPharmacies: shareWithPharmacies ?? _shareWithPharmacies,
        createProduct: createProduct ?? _createProduct,
        isInjectable: isInjectable ?? _isInjectable,
        isAntibiotic: isAntibiotic ?? _isAntibiotic,
        isAnesthesia: isAnesthesia ?? _isAnesthesia,
        clinicId: clinicId ?? _clinicId,
        isPainKiller: isPainKiller ?? _isPainKiller,
        isAntiHypertensive: isAntiHypertensive ?? _isAntiHypertensive,
        isIvs: isIvs ?? _isIvs,
        isDiabetic: isDiabetic ?? _isDiabetic,
        isAntiCoagulants: isAntiCoagulants ?? _isAntiCoagulants,
        drugBatchNo: drugBatchNo ?? _drugBatchNo,
        drugExpiryDate: drugExpiryDate ?? _drugExpiryDate,
        drugHsnCode: drugHsnCode ?? _drugHsnCode,
        status: status ?? _status,
        medicineType: medicineType ?? _medicineType,
      );

  set dosage(String? value) {
    _dosage = value;
  }

  set isSelected(bool? value) {
    _isSelected = value;
  }

  bool? get isSelected => _isSelected;
  String? get drugId => _drugId;
  String? get drugCode => _drugCode;
  String? get drugName => _drugName;
  String? get genericName => _genericName;
  String? get formulation => _formulation;
  String? get strength => _strength;
  String? get dosage => _dosage;
  String? get timing => _timing;
  String? get duration => _duration;
  String? get drugFor => _drugFor;
  String? get frequency => _frequency;
  String? get days => _days;
  String? get instructions => _instructions;
  String? get usefullInDiseases => _usefullInDiseases;
  String? get sideEffects => _sideEffects;
  String? get category => _category;
  String? get drugInteraction => _drugInteraction;
  String? get contraIndication => _contraIndication;
  String? get manufacturer => _manufacturer;
  String? get inStock => _inStock;
  String? get productCost => _productCost;
  String? get productPrice => _productPrice;
  String? get rOA => _rOA;
  String? get specialisation => _specialisation;
  String? get creationDate => _creationDate;
  String? get creationTime => _creationTime;
  String? get creationUserId => _creationUserId;
  String? get lastUpdateDate => _lastUpdateDate;
  String? get lastUpdateTime => _lastUpdateTime;
  String? get lastUpdateUserId => _lastUpdateUserId;
  String? get shareWithPharmacies => _shareWithPharmacies;
  String? get createProduct => _createProduct;
  String? get isInjectable => _isInjectable;
  String? get isAntibiotic => _isAntibiotic;
  String? get isAnesthesia => _isAnesthesia;
  dynamic get clinicId => _clinicId;
  String? get isPainKiller => _isPainKiller;
  String? get isAntiHypertensive => _isAntiHypertensive;
  String? get isIvs => _isIvs;
  String? get isDiabetic => _isDiabetic;
  String? get isAntiCoagulants => _isAntiCoagulants;
  dynamic get drugBatchNo => _drugBatchNo;
  dynamic get drugExpiryDate => _drugExpiryDate;
  dynamic get drugHsnCode => _drugHsnCode;
  String? get status => _status;
  dynamic get medicineType => _medicineType;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['isSelected'] = _isSelected;
    map['drug_id'] = _drugId;
    map['drug_code'] = _drugCode;
    map['drug_name'] = _drugName;
    map['generic_name'] = _genericName;
    map['formulation'] = _formulation;
    map['strength'] = _strength;
    map['dosage'] = _dosage;
    map['timing'] = _timing;
    map['duration']=_duration;
    map['drug_for'] = _drugFor;
    map['drug_id'] = _frequency;
    map['drug_id'] = _days;
    map['instructions'] = _instructions;
    map['usefull_in_diseases'] = _usefullInDiseases;
    map['side_effects'] = _sideEffects;
    map['category'] = _category;
    map['drug_interaction'] = _drugInteraction;
    map['contra_indication'] = _contraIndication;
    map['manufacturer'] = _manufacturer;
    map['in_stock'] = _inStock;
    map['product_cost'] = _productCost;
    map['product_price'] = _productPrice;
    map['r_o_a'] = _rOA;
    map['specialisation'] = _specialisation;
    map['creation_date'] = _creationDate;
    map['creation_time'] = _creationTime;
    map['creation_user_id'] = _creationUserId;
    map['last_update_date'] = _lastUpdateDate;
    map['last_update_time'] = _lastUpdateTime;
    map['last_update_user_id'] = _lastUpdateUserId;
    map['share_with_pharmacies'] = _shareWithPharmacies;
    map['create_product'] = _createProduct;
    map['is_injectable'] = _isInjectable;
    map['is_antibiotic'] = _isAntibiotic;
    map['is_anesthesia'] = _isAnesthesia;
    map['clinic_id'] = _clinicId;
    map['is_pain_killer'] = _isPainKiller;
    map['is_anti_hypertensive'] = _isAntiHypertensive;
    map['is_ivs'] = _isIvs;
    map['is_diabetic'] = _isDiabetic;
    map['is_anti_coagulants'] = _isAntiCoagulants;
    map['drug_batch_no'] = _drugBatchNo;
    map['drug_expiry_date'] = _drugExpiryDate;
    map['drug_hsn_code'] = _drugHsnCode;
    map['status'] = _status;
    map['medicine_type'] = _medicineType;
    return map;
  }

  set timing(String? value) {
    _timing = value;
  }

  set frequency(String? value) {
    _frequency = value;
  }
}
