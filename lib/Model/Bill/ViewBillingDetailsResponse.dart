/// sCode : 200
/// sMessage : "Bill Details fetched successfully"
/// sData : {"bill_data":{"clinic_details":{"sClinicName":"Chavan","sAddress":"Pune, Maharashtra, India, Pune, Maharashtra","sClinicContact":"","sClinicCity":"Pune","sClinicState":"Maharashtra","sClinicPIN":""},"patient_details":{"sPatientName":"Rohit Mohan Chavan","sContact":"9702713057","sEmail":""},"bill_details":{"sBillNo":"BLA01-250085","dBillDate":"28-02-2025","fPendingAmount":"70","fNetAmount":"300","fGrandAmount":"300","fPaidAmount":230,"fDiscount":"0","fTax":"0","iIsPaid":"2","aBillItems":[{"sItemName":"Consultation (Ayurveda)","fRate":"300","iQty":"1","sCategory":"Service","fNetAmount":"300"}],"aBillPayments":[{"payment_id":"1147","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"30","iModeId":"1"},{"payment_id":"1148","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"200","iModeId":"1"}],"aBillRefunds":[],"aBillBounce":[],"iTotalPaidAmount":230},"schedule_details":{"iScheduleNo":"104103","iVisitDate":"28-02-2025","iVisitTime":"14:20:00"}}}

class ViewBillingDetailsResponse {
  ViewBillingDetailsResponse({
    num? sCode,
    String? sMessage,
    SData? sData,
  }) {
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
  }

  ViewBillingDetailsResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
  ViewBillingDetailsResponse copyWith({
    num? sCode,
    String? sMessage,
    SData? sData,
  }) =>
      ViewBillingDetailsResponse(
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

/// bill_data : {"clinic_details":{"sClinicName":"Chavan","sAddress":"Pune, Maharashtra, India, Pune, Maharashtra","sClinicContact":"","sClinicCity":"Pune","sClinicState":"Maharashtra","sClinicPIN":""},"patient_details":{"sPatientName":"Rohit Mohan Chavan","sContact":"9702713057","sEmail":""},"bill_details":{"sBillNo":"BLA01-250085","dBillDate":"28-02-2025","fPendingAmount":"70","fNetAmount":"300","fGrandAmount":"300","fPaidAmount":230,"fDiscount":"0","fTax":"0","iIsPaid":"2","aBillItems":[{"sItemName":"Consultation (Ayurveda)","fRate":"300","iQty":"1","sCategory":"Service","fNetAmount":"300"}],"aBillPayments":[{"payment_id":"1147","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"30","iModeId":"1"},{"payment_id":"1148","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"200","iModeId":"1"}],"aBillRefunds":[],"aBillBounce":[],"iTotalPaidAmount":230},"schedule_details":{"iScheduleNo":"104103","iVisitDate":"28-02-2025","iVisitTime":"14:20:00"}}

class SData {
  SData({
    BillData? billData,
  }) {
    _billData = billData;
  }

  SData.fromJson(dynamic json) {
    _billData =
        json['bill_data'] != null ? BillData.fromJson(json['bill_data']) : null;
  }
  BillData? _billData;
  SData copyWith({
    BillData? billData,
  }) =>
      SData(
        billData: billData ?? _billData,
      );
  BillData? get billData => _billData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_billData != null) {
      map['bill_data'] = _billData?.toJson();
    }
    return map;
  }
}

/// clinic_details : {"sClinicName":"Chavan","sAddress":"Pune, Maharashtra, India, Pune, Maharashtra","sClinicContact":"","sClinicCity":"Pune","sClinicState":"Maharashtra","sClinicPIN":""}
/// patient_details : {"sPatientName":"Rohit Mohan Chavan","sContact":"9702713057","sEmail":""}
/// bill_details : {"sBillNo":"BLA01-250085","dBillDate":"28-02-2025","fPendingAmount":"70","fNetAmount":"300","fGrandAmount":"300","fPaidAmount":230,"fDiscount":"0","fTax":"0","iIsPaid":"2","aBillItems":[{"sItemName":"Consultation (Ayurveda)","fRate":"300","iQty":"1","sCategory":"Service","fNetAmount":"300"}],"aBillPayments":[{"payment_id":"1147","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"30","iModeId":"1"},{"payment_id":"1148","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"200","iModeId":"1"}],"aBillRefunds":[],"aBillBounce":[],"iTotalPaidAmount":230}
/// schedule_details : {"iScheduleNo":"104103","iVisitDate":"28-02-2025","iVisitTime":"14:20:00"}

class BillData {
  BillData({
    ClinicDetails? clinicDetails,
    PatientDetails? patientDetails,
    BillDetails? billDetails,
    ScheduleDetails? scheduleDetails,
  }) {
    _clinicDetails = clinicDetails;
    _patientDetails = patientDetails;
    _billDetails = billDetails;
    _scheduleDetails = scheduleDetails;
  }

  BillData.fromJson(dynamic json) {
    _clinicDetails = json['clinic_details'] != null
        ? ClinicDetails.fromJson(json['clinic_details'])
        : null;
    _patientDetails = json['patient_details'] != null
        ? PatientDetails.fromJson(json['patient_details'])
        : null;
    _billDetails = json['bill_details'] != null
        ? BillDetails.fromJson(json['bill_details'])
        : null;
    _scheduleDetails = json['schedule_details'] != null
        ? ScheduleDetails.fromJson(json['schedule_details'])
        : null;
  }
  ClinicDetails? _clinicDetails;
  PatientDetails? _patientDetails;
  BillDetails? _billDetails;
  ScheduleDetails? _scheduleDetails;
  BillData copyWith({
    ClinicDetails? clinicDetails,
    PatientDetails? patientDetails,
    BillDetails? billDetails,
    ScheduleDetails? scheduleDetails,
  }) =>
      BillData(
        clinicDetails: clinicDetails ?? _clinicDetails,
        patientDetails: patientDetails ?? _patientDetails,
        billDetails: billDetails ?? _billDetails,
        scheduleDetails: scheduleDetails ?? _scheduleDetails,
      );
  ClinicDetails? get clinicDetails => _clinicDetails;
  PatientDetails? get patientDetails => _patientDetails;
  BillDetails? get billDetails => _billDetails;
  ScheduleDetails? get scheduleDetails => _scheduleDetails;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_clinicDetails != null) {
      map['clinic_details'] = _clinicDetails?.toJson();
    }
    if (_patientDetails != null) {
      map['patient_details'] = _patientDetails?.toJson();
    }
    if (_billDetails != null) {
      map['bill_details'] = _billDetails?.toJson();
    }
    if (_scheduleDetails != null) {
      map['schedule_details'] = _scheduleDetails?.toJson();
    }
    return map;
  }
}

/// iScheduleNo : "104103"
/// iVisitDate : "28-02-2025"
/// iVisitTime : "14:20:00"

class ScheduleDetails {
  ScheduleDetails({
    String? iScheduleNo,
    String? iVisitDate,
    String? iVisitTime,
  }) {
    _iScheduleNo = iScheduleNo;
    _iVisitDate = iVisitDate;
    _iVisitTime = iVisitTime;
  }

  ScheduleDetails.fromJson(dynamic json) {
    _iScheduleNo = json['iScheduleNo'];
    _iVisitDate = json['iVisitDate'];
    _iVisitTime = json['iVisitTime'];
  }
  String? _iScheduleNo;
  String? _iVisitDate;
  String? _iVisitTime;
  ScheduleDetails copyWith({
    String? iScheduleNo,
    String? iVisitDate,
    String? iVisitTime,
  }) =>
      ScheduleDetails(
        iScheduleNo: iScheduleNo ?? _iScheduleNo,
        iVisitDate: iVisitDate ?? _iVisitDate,
        iVisitTime: iVisitTime ?? _iVisitTime,
      );
  String? get iScheduleNo => _iScheduleNo;
  String? get iVisitDate => _iVisitDate;
  String? get iVisitTime => _iVisitTime;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iScheduleNo'] = _iScheduleNo;
    map['iVisitDate'] = _iVisitDate;
    map['iVisitTime'] = _iVisitTime;
    return map;
  }
}

/// sBillNo : "BLA01-250085"
/// dBillDate : "28-02-2025"
/// fPendingAmount : "70"
/// fNetAmount : "300"
/// fGrandAmount : "300"
/// fPaidAmount : 230
/// fDiscount : "0"
/// fTax : "0"
/// iIsPaid : "2"
/// aBillItems : [{"sItemName":"Consultation (Ayurveda)","fRate":"300","iQty":"1","sCategory":"Service","fNetAmount":"300"}]
/// aBillPayments : [{"payment_id":"1147","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"30","iModeId":"1"},{"payment_id":"1148","dPaymentDate":"28-02-2025","sPaymentmode":"Cash","sPaymentNote":"","fAmount":"200","iModeId":"1"}]
/// aBillRefunds : []
/// aBillBounce : []
/// iTotalPaidAmount : 230

class BillDetails {
  BillDetails({
    String? sBillNo,
    String? dBillDate,
    String? fPendingAmount,
    String? fNetAmount,
    String? fGrandAmount,
    num? fPaidAmount,
    String? fDiscount,
    String? fTax,
    String? iIsPaid,
    List<ABillItems>? aBillItems,
    List<ABillPayments>? aBillPayments,
    List<dynamic>? aBillRefunds,
    List<dynamic>? aBillBounce,
    num? iTotalPaidAmount,
    String? iDoctorName,
  }) {
    _sBillNo = sBillNo;
    _dBillDate = dBillDate;
    _fPendingAmount = fPendingAmount;
    _fNetAmount = fNetAmount;
    _fGrandAmount = fGrandAmount;
    _fPaidAmount = fPaidAmount;
    _fDiscount = fDiscount;
    _fTax = fTax;
    _iIsPaid = iIsPaid;
    _aBillItems = aBillItems;
    _aBillPayments = aBillPayments;
    _aBillRefunds = aBillRefunds;
    _aBillBounce = aBillBounce;
    _iTotalPaidAmount = iTotalPaidAmount;
    _iDoctorName = iDoctorName;
  }

  BillDetails.fromJson(dynamic json) {
    _sBillNo = json['sBillNo'];
    _dBillDate = json['dBillDate'];
    _fPendingAmount = json['fPendingAmount'];
    _fNetAmount = json['fNetAmount'];
    _fGrandAmount = json['fGrandAmount'];
    _fPaidAmount = json['fPaidAmount'];
    _fDiscount = json['fDiscount'];
    _fTax = json['fTax'];
    _iIsPaid = json['iIsPaid'];
    if (json['aBillItems'] != null) {
      _aBillItems = [];
      json['aBillItems'].forEach((v) {
        _aBillItems?.add(ABillItems.fromJson(v));
      });
    }
    if (json['aBillPayments'] != null) {
      _aBillPayments = [];
      json['aBillPayments'].forEach((v) {
        _aBillPayments?.add(ABillPayments.fromJson(v));
      });
    }
    if (json['aBillRefunds'] != null) {
      _aBillRefunds = [];
      /*
      json['aBillRefunds'].forEach((v) {
        _aBillRefunds?.add(Dynamic.fromJson(v));
      });

       */
    }
    if (json['aBillBounce'] != null) {
      _aBillBounce = [];
      /*
      json['aBillBounce'].forEach((v) {
        _aBillBounce?.add(Dynamic.fromJson(v));
      });

       */
    }
    _iTotalPaidAmount = json['iTotalPaidAmount'];
    _iDoctorName = json['iDoctorName'];
  }
  String? _sBillNo;
  String? _dBillDate;
  String? _fPendingAmount;
  String? _fNetAmount;
  String? _fGrandAmount;
  num? _fPaidAmount;
  String? _fDiscount;
  String? _fTax;
  String? _iIsPaid;
  List<ABillItems>? _aBillItems;
  List<ABillPayments>? _aBillPayments;
  List<dynamic>? _aBillRefunds;
  List<dynamic>? _aBillBounce;
  num? _iTotalPaidAmount;
  String? _iDoctorName;
  BillDetails copyWith({
    String? sBillNo,
    String? dBillDate,
    String? fPendingAmount,
    String? fNetAmount,
    String? fGrandAmount,
    num? fPaidAmount,
    String? fDiscount,
    String? fTax,
    String? iIsPaid,
    List<ABillItems>? aBillItems,
    List<ABillPayments>? aBillPayments,
    List<dynamic>? aBillRefunds,
    List<dynamic>? aBillBounce,
    num? iTotalPaidAmount,
    String? iDoctorName,
  }) =>
      BillDetails(
        sBillNo: sBillNo ?? _sBillNo,
        dBillDate: dBillDate ?? _dBillDate,
        fPendingAmount: fPendingAmount ?? _fPendingAmount,
        fNetAmount: fNetAmount ?? _fNetAmount,
        fGrandAmount: fGrandAmount ?? _fGrandAmount,
        fPaidAmount: fPaidAmount ?? _fPaidAmount,
        fDiscount: fDiscount ?? _fDiscount,
        fTax: fTax ?? _fTax,
        iIsPaid: iIsPaid ?? _iIsPaid,
        aBillItems: aBillItems ?? _aBillItems,
        aBillPayments: aBillPayments ?? _aBillPayments,
        aBillRefunds: aBillRefunds ?? _aBillRefunds,
        aBillBounce: aBillBounce ?? _aBillBounce,
        iTotalPaidAmount: iTotalPaidAmount ?? _iTotalPaidAmount,
        iDoctorName: iDoctorName ?? _iDoctorName,
      );
  String? get sBillNo => _sBillNo;
  String? get dBillDate => _dBillDate;
  String? get fPendingAmount => _fPendingAmount;
  String? get fNetAmount => _fNetAmount;
  String? get fGrandAmount => _fGrandAmount;
  num? get fPaidAmount => _fPaidAmount;
  String? get fDiscount => _fDiscount;
  String? get fTax => _fTax;
  String? get iIsPaid => _iIsPaid;
  List<ABillItems>? get aBillItems => _aBillItems;
  List<ABillPayments>? get aBillPayments => _aBillPayments;
  List<dynamic>? get aBillRefunds => _aBillRefunds;
  List<dynamic>? get aBillBounce => _aBillBounce;
  num? get iTotalPaidAmount => _iTotalPaidAmount;
  String? get iDoctorName => _iDoctorName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sBillNo'] = _sBillNo;
    map['dBillDate'] = _dBillDate;
    map['fPendingAmount'] = _fPendingAmount;
    map['fNetAmount'] = _fNetAmount;
    map['fGrandAmount'] = _fGrandAmount;
    map['fPaidAmount'] = _fPaidAmount;
    map['fDiscount'] = _fDiscount;
    map['fTax'] = _fTax;
    map['iIsPaid'] = _iIsPaid;
    if (_aBillItems != null) {
      map['aBillItems'] = _aBillItems?.map((v) => v.toJson()).toList();
    }
    if (_aBillPayments != null) {
      map['aBillPayments'] = _aBillPayments?.map((v) => v.toJson()).toList();
    }
    if (_aBillRefunds != null) {
      map['aBillRefunds'] = _aBillRefunds?.map((v) => v.toJson()).toList();
    }
    if (_aBillBounce != null) {
      map['aBillBounce'] = _aBillBounce?.map((v) => v.toJson()).toList();
    }
    map['iTotalPaidAmount'] = _iTotalPaidAmount;
    map['iDoctorName'] = _iDoctorName;
    return map;
  }
}

/// payment_id : "1147"
/// dPaymentDate : "28-02-2025"
/// sPaymentmode : "Cash"
/// sPaymentNote : ""
/// fAmount : "30"
/// iModeId : "1"

class ABillPayments {
  ABillPayments({
    String? paymentId,
    String? dPaymentDate,
    String? sPaymentmode,
    String? sPaymentNote,
    String? fAmount,
    String? iModeId,
  }) {
    _paymentId = paymentId;
    _dPaymentDate = dPaymentDate;
    _sPaymentmode = sPaymentmode;
    _sPaymentNote = sPaymentNote;
    _fAmount = fAmount;
    _iModeId = iModeId;
  }

  ABillPayments.fromJson(dynamic json) {
    _paymentId = json['payment_id'];
    _dPaymentDate = json['dPaymentDate'];
    _sPaymentmode = json['sPaymentmode'];
    _sPaymentNote = json['sPaymentNote'];
    _fAmount = json['fAmount'];
    _iModeId = json['iModeId'];
  }
  String? _paymentId;
  String? _dPaymentDate;
  String? _sPaymentmode;
  String? _sPaymentNote;
  String? _fAmount;
  String? _iModeId;
  ABillPayments copyWith({
    String? paymentId,
    String? dPaymentDate,
    String? sPaymentmode,
    String? sPaymentNote,
    String? fAmount,
    String? iModeId,
  }) =>
      ABillPayments(
        paymentId: paymentId ?? _paymentId,
        dPaymentDate: dPaymentDate ?? _dPaymentDate,
        sPaymentmode: sPaymentmode ?? _sPaymentmode,
        sPaymentNote: sPaymentNote ?? _sPaymentNote,
        fAmount: fAmount ?? _fAmount,
        iModeId: iModeId ?? _iModeId,
      );
  String? get paymentId => _paymentId;
  String? get dPaymentDate => _dPaymentDate;
  String? get sPaymentmode => _sPaymentmode;
  String? get sPaymentNote => _sPaymentNote;
  String? get fAmount => _fAmount;
  String? get iModeId => _iModeId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['payment_id'] = _paymentId;
    map['dPaymentDate'] = _dPaymentDate;
    map['sPaymentmode'] = _sPaymentmode;
    map['sPaymentNote'] = _sPaymentNote;
    map['fAmount'] = _fAmount;
    map['iModeId'] = _iModeId;
    return map;
  }
}

/// sItemName : "Consultation (Ayurveda)"
/// fRate : "300"
/// iQty : "1"
/// sCategory : "Service"
/// fNetAmount : "300"

class ABillItems {
  ABillItems({
    String? sItemName,
    String? fRate,
    String? iQty,
    String? sCategory,
    String? fNetAmount,
  }) {
    _sItemName = sItemName;
    _fRate = fRate;
    _iQty = iQty;
    _sCategory = sCategory;
    _fNetAmount = fNetAmount;
  }

  ABillItems.fromJson(dynamic json) {
    _sItemName = json['sItemName'];
    _fRate = json['fRate'];
    _iQty = json['iQty'];
    _sCategory = json['sCategory'];
    _fNetAmount = json['fNetAmount'];
  }
  String? _sItemName;
  String? _fRate;
  String? _iQty;
  String? _sCategory;
  String? _fNetAmount;
  ABillItems copyWith({
    String? sItemName,
    String? fRate,
    String? iQty,
    String? sCategory,
    String? fNetAmount,
  }) =>
      ABillItems(
        sItemName: sItemName ?? _sItemName,
        fRate: fRate ?? _fRate,
        iQty: iQty ?? _iQty,
        sCategory: sCategory ?? _sCategory,
        fNetAmount: fNetAmount ?? _fNetAmount,
      );
  String? get sItemName => _sItemName;
  String? get fRate => _fRate;
  String? get iQty => _iQty;
  String? get sCategory => _sCategory;
  String? get fNetAmount => _fNetAmount;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sItemName'] = _sItemName;
    map['fRate'] = _fRate;
    map['iQty'] = _iQty;
    map['sCategory'] = _sCategory;
    map['fNetAmount'] = _fNetAmount;
    return map;
  }
}

/// sPatientName : "Rohit Mohan Chavan"
/// sContact : "9702713057"
/// sEmail : ""

class PatientDetails {
  PatientDetails({
    String? sPatientName,
    String? sContact,
    String? sEmail,
  }) {
    _sPatientName = sPatientName;
    _sContact = sContact;
    _sEmail = sEmail;
  }

  PatientDetails.fromJson(dynamic json) {
    _sPatientName = json['sPatientName'];
    _sContact = json['sContact'];
    _sEmail = json['sEmail'];
  }

  set sPatientName(String? value) {
    _sPatientName = value;
  }

  String? _sPatientName;
  String? _sContact;
  String? _sEmail;
  PatientDetails copyWith({
    String? sPatientName,
    String? sContact,
    String? sEmail,
  }) =>
      PatientDetails(
        sPatientName: sPatientName ?? _sPatientName,
        sContact: sContact ?? _sContact,
        sEmail: sEmail ?? _sEmail,
      );
  String? get sPatientName => _sPatientName;
  String? get sContact => _sContact;
  String? get sEmail => _sEmail;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sPatientName'] = _sPatientName;
    map['sContact'] = _sContact;
    map['sEmail'] = _sEmail;
    return map;
  }
}

/// sClinicName : "Chavan"
/// sAddress : "Pune, Maharashtra, India, Pune, Maharashtra"
/// sClinicContact : ""
/// sClinicCity : "Pune"
/// sClinicState : "Maharashtra"
/// sClinicPIN : ""

class ClinicDetails {
  ClinicDetails({
    String? sClinicName,
    String? sAddress,
    String? sClinicContact,
    String? sClinicCity,
    String? sClinicState,
    String? sClinicPIN,
  }) {
    _sClinicName = sClinicName;
    _sAddress = sAddress;
    _sClinicContact = sClinicContact;
    _sClinicCity = sClinicCity;
    _sClinicState = sClinicState;
    _sClinicPIN = sClinicPIN;
  }

  ClinicDetails.fromJson(dynamic json) {
    _sClinicName = json['sClinicName'];
    _sAddress = json['sAddress'];
    _sClinicContact = json['sClinicContact'];
    _sClinicCity = json['sClinicCity'];
    _sClinicState = json['sClinicState'];
    _sClinicPIN = json['sClinicPIN'];
  }
  String? _sClinicName;
  String? _sAddress;
  String? _sClinicContact;
  String? _sClinicCity;
  String? _sClinicState;
  String? _sClinicPIN;
  ClinicDetails copyWith({
    String? sClinicName,
    String? sAddress,
    String? sClinicContact,
    String? sClinicCity,
    String? sClinicState,
    String? sClinicPIN,
  }) =>
      ClinicDetails(
        sClinicName: sClinicName ?? _sClinicName,
        sAddress: sAddress ?? _sAddress,
        sClinicContact: sClinicContact ?? _sClinicContact,
        sClinicCity: sClinicCity ?? _sClinicCity,
        sClinicState: sClinicState ?? _sClinicState,
        sClinicPIN: sClinicPIN ?? _sClinicPIN,
      );
  String? get sClinicName => _sClinicName;
  String? get sAddress => _sAddress;
  String? get sClinicContact => _sClinicContact;
  String? get sClinicCity => _sClinicCity;
  String? get sClinicState => _sClinicState;
  String? get sClinicPIN => _sClinicPIN;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sClinicName'] = _sClinicName;
    map['sAddress'] = _sAddress;
    map['sClinicContact'] = _sClinicContact;
    map['sClinicCity'] = _sClinicCity;
    map['sClinicState'] = _sClinicState;
    map['sClinicPIN'] = _sClinicPIN;
    return map;
  }
}
