/// sCode : 200
/// sMessage : "Clinic details fetched successfully"
/// sData : {"clinic_details":{"clinic_id":"380","clinic_type_id":"1","clinic_code":"PU-B92","clinic_name":"Lifewave Health","registration_no":"AB-8748-09","clinic_address":"601/A, East Court, Next to Phoenix Market City, Off, Nagar Rd, Viman Nagar, Pune, Maharashtra 411014","clinic_city":"viman nagar Pune","clinic_state":"Maharashtra","clinic_country":"India","clinic_pincode":"411014","clinic_phone":"258-89578","clinic_mobile":"9589874858","clinic_email":"clinic@gmail.com","clinic_web":"https://connectuat1.medixcel.in/","clinic_upi_id":"sukruthindlekar93@okhdfcbank","clinic_fax":"","clinic_loyalty_center_no":"0","is_ndhb_enabled":"1","clinic_logo":"CLINIC__LOGO_045c3c7402afe013fa6f36a1e84d188d..png","clinic_report_header":null,"clinic_map_link":"","parent_clinic_id":"0","gst_in_no":"","hfr_id":"IN2710029203","hip_id":"IN2710029203","hiu_id":"IN2710029203","is_setup_done":"1","is_live_client":"1","added_by":"0","added_on":"2024-03-19 06:18:35","updated_by":"12283","updated_on":"2024-12-19 09:47:51","status":"1","clinic_qr_code":"iVBORw0KGgoAAAANSUhEUgAAASwAAAEsAQMAAABDsxw2AAAABlBMVEX///8AAABVwtN+AAAACXBIWXMAAA7EAAAOxAGVKw4bAAACKUlEQVRoge2avXHDMAyFoUuhMiNoFI5mj+ZROIJLFTojxB8pnVLYkMvHiga/NCDy9ACJ6L11Y1ttuzznbWrbx2KhO/mGK7As9pAkT9w2y5N+JNgi86a5bxG9AmB5rKW6JV9/z/wi530zywUBu461ategrjXuBdiXMCqVrKS5/nK7DtEQYJex0BA95ah2dlU5SQ2wjzAvayvpbTpu/BBYFhurdOnot0D/LGCfYHoLattakQuma20nFvlRMQGWxqqmWVzxM2ybYXf1b5P/LwBLYQ9qqQ5BFnuspxLRso9bAJbGeNOce9Mx2hC9IHPOwPKY3YLYYxGTuzfRcqpGDlgeI50/vEKE7QmoRs41ROSlAkti5oEl+aX6aZEuT5Jf5OFIriHAkpjqsJb06opBZMq88No1BFgKU5PG7JuXOA0KI1e7egPLYuy2rdhmjIXZJ2zeAwJLYH3YbrZNqz0mEnLs/g3YFczERJXZgnpamIeqAEtiHKtfB580BFgOEw0ReNcpj37kKDXAEph3H3YaymzdR5FfxxYb2McYxQu4MHJW9v0tEhGwa5jGQzEk+ZsPMK3vq8CSWF86bFeJLjZP6xFgeezmyR4lHe+Mupj4ExBYBpMiN5NmRs4GmGxdHskfAruCLf45hI+AdhtBtj5YA3YNi0+kip3KBxIq2sePUoDlMPHJajBKPTd3wLKYa8hu2O7v66mM70+AJTG25V3ernfuhvn0oAT2bey99QcrsxkcvqYAWQAAAABJRU5ErkJggg=="}}

class ClinicDetailsResponse {
  ClinicDetailsResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  ClinicDetailsResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
ClinicDetailsResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => ClinicDetailsResponse(  sCode: sCode ?? _sCode,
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

/// clinic_details : {"clinic_id":"380","clinic_type_id":"1","clinic_code":"PU-B92","clinic_name":"Lifewave Health","registration_no":"AB-8748-09","clinic_address":"601/A, East Court, Next to Phoenix Market City, Off, Nagar Rd, Viman Nagar, Pune, Maharashtra 411014","clinic_city":"viman nagar Pune","clinic_state":"Maharashtra","clinic_country":"India","clinic_pincode":"411014","clinic_phone":"258-89578","clinic_mobile":"9589874858","clinic_email":"clinic@gmail.com","clinic_web":"https://connectuat1.medixcel.in/","clinic_upi_id":"sukruthindlekar93@okhdfcbank","clinic_fax":"","clinic_loyalty_center_no":"0","is_ndhb_enabled":"1","clinic_logo":"CLINIC__LOGO_045c3c7402afe013fa6f36a1e84d188d..png","clinic_report_header":null,"clinic_map_link":"","parent_clinic_id":"0","gst_in_no":"","hfr_id":"IN2710029203","hip_id":"IN2710029203","hiu_id":"IN2710029203","is_setup_done":"1","is_live_client":"1","added_by":"0","added_on":"2024-03-19 06:18:35","updated_by":"12283","updated_on":"2024-12-19 09:47:51","status":"1","clinic_qr_code":"iVBORw0KGgoAAAANSUhEUgAAASwAAAEsAQMAAABDsxw2AAAABlBMVEX///8AAABVwtN+AAAACXBIWXMAAA7EAAAOxAGVKw4bAAACKUlEQVRoge2avXHDMAyFoUuhMiNoFI5mj+ZROIJLFTojxB8pnVLYkMvHiga/NCDy9ACJ6L11Y1ttuzznbWrbx2KhO/mGK7As9pAkT9w2y5N+JNgi86a5bxG9AmB5rKW6JV9/z/wi530zywUBu461ategrjXuBdiXMCqVrKS5/nK7DtEQYJex0BA95ah2dlU5SQ2wjzAvayvpbTpu/BBYFhurdOnot0D/LGCfYHoLattakQuma20nFvlRMQGWxqqmWVzxM2ybYXf1b5P/LwBLYQ9qqQ5BFnuspxLRso9bAJbGeNOce9Mx2hC9IHPOwPKY3YLYYxGTuzfRcqpGDlgeI50/vEKE7QmoRs41ROSlAkti5oEl+aX6aZEuT5Jf5OFIriHAkpjqsJb06opBZMq88No1BFgKU5PG7JuXOA0KI1e7egPLYuy2rdhmjIXZJ2zeAwJLYH3YbrZNqz0mEnLs/g3YFczERJXZgnpamIeqAEtiHKtfB580BFgOEw0ReNcpj37kKDXAEph3H3YaymzdR5FfxxYb2McYxQu4MHJW9v0tEhGwa5jGQzEk+ZsPMK3vq8CSWF86bFeJLjZP6xFgeezmyR4lHe+Mupj4ExBYBpMiN5NmRs4GmGxdHskfAruCLf45hI+AdhtBtj5YA3YNi0+kip3KBxIq2sePUoDlMPHJajBKPTd3wLKYa8hu2O7v66mM70+AJTG25V3ernfuhvn0oAT2bey99QcrsxkcvqYAWQAAAABJRU5ErkJggg=="}

class SData {
  SData({
      ClinicDetails? clinicDetails,}){
    _clinicDetails = clinicDetails;
}

  SData.fromJson(dynamic json) {
    _clinicDetails = json['clinic_details'] != null ? ClinicDetails.fromJson(json['clinic_details']) : null;
  }
  ClinicDetails? _clinicDetails;
SData copyWith({  ClinicDetails? clinicDetails,
}) => SData(  clinicDetails: clinicDetails ?? _clinicDetails,
);
  ClinicDetails? get clinicDetails => _clinicDetails;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_clinicDetails != null) {
      map['clinic_details'] = _clinicDetails?.toJson();
    }
    return map;
  }

}

/// clinic_id : "380"
/// clinic_type_id : "1"
/// clinic_code : "PU-B92"
/// clinic_name : "Lifewave Health"
/// registration_no : "AB-8748-09"
/// clinic_address : "601/A, East Court, Next to Phoenix Market City, Off, Nagar Rd, Viman Nagar, Pune, Maharashtra 411014"
/// clinic_city : "viman nagar Pune"
/// clinic_state : "Maharashtra"
/// clinic_country : "India"
/// clinic_pincode : "411014"
/// clinic_phone : "258-89578"
/// clinic_mobile : "9589874858"
/// clinic_email : "clinic@gmail.com"
/// clinic_web : "https://connectuat1.medixcel.in/"
/// clinic_upi_id : "sukruthindlekar93@okhdfcbank"
/// clinic_fax : ""
/// clinic_loyalty_center_no : "0"
/// is_ndhb_enabled : "1"
/// clinic_logo : "CLINIC__LOGO_045c3c7402afe013fa6f36a1e84d188d..png"
/// clinic_report_header : null
/// clinic_map_link : ""
/// parent_clinic_id : "0"
/// gst_in_no : ""
/// hfr_id : "IN2710029203"
/// hip_id : "IN2710029203"
/// hiu_id : "IN2710029203"
/// is_setup_done : "1"
/// is_live_client : "1"
/// added_by : "0"
/// added_on : "2024-03-19 06:18:35"
/// updated_by : "12283"
/// updated_on : "2024-12-19 09:47:51"
/// status : "1"
/// clinic_qr_code : "iVBORw0KGgoAAAANSUhEUgAAASwAAAEsAQMAAABDsxw2AAAABlBMVEX///8AAABVwtN+AAAACXBIWXMAAA7EAAAOxAGVKw4bAAACKUlEQVRoge2avXHDMAyFoUuhMiNoFI5mj+ZROIJLFTojxB8pnVLYkMvHiga/NCDy9ACJ6L11Y1ttuzznbWrbx2KhO/mGK7As9pAkT9w2y5N+JNgi86a5bxG9AmB5rKW6JV9/z/wi530zywUBu461ategrjXuBdiXMCqVrKS5/nK7DtEQYJex0BA95ah2dlU5SQ2wjzAvayvpbTpu/BBYFhurdOnot0D/LGCfYHoLattakQuma20nFvlRMQGWxqqmWVzxM2ybYXf1b5P/LwBLYQ9qqQ5BFnuspxLRso9bAJbGeNOce9Mx2hC9IHPOwPKY3YLYYxGTuzfRcqpGDlgeI50/vEKE7QmoRs41ROSlAkti5oEl+aX6aZEuT5Jf5OFIriHAkpjqsJb06opBZMq88No1BFgKU5PG7JuXOA0KI1e7egPLYuy2rdhmjIXZJ2zeAwJLYH3YbrZNqz0mEnLs/g3YFczERJXZgnpamIeqAEtiHKtfB580BFgOEw0ReNcpj37kKDXAEph3H3YaymzdR5FfxxYb2McYxQu4MHJW9v0tEhGwa5jGQzEk+ZsPMK3vq8CSWF86bFeJLjZP6xFgeezmyR4lHe+Mupj4ExBYBpMiN5NmRs4GmGxdHskfAruCLf45hI+AdhtBtj5YA3YNi0+kip3KBxIq2sePUoDlMPHJajBKPTd3wLKYa8hu2O7v66mM70+AJTG25V3ernfuhvn0oAT2bey99QcrsxkcvqYAWQAAAABJRU5ErkJggg=="

class ClinicDetails {
  ClinicDetails({
      String? clinicId, 
      String? clinicTypeId, 
      String? clinicCode, 
      String? clinicName, 
      String? registrationNo, 
      String? clinicAddress, 
      String? clinicCity, 
      String? clinicState, 
      String? clinicCountry, 
      String? clinicPincode, 
      String? clinicPhone, 
      String? clinicMobile, 
      String? clinicEmail, 
      String? clinicWeb, 
      String? clinicUpiId, 
      String? clinicFax, 
      String? clinicLoyaltyCenterNo, 
      String? isNdhbEnabled, 
      String? clinicLogo, 
      dynamic clinicReportHeader, 
      String? clinicMapLink, 
      String? parentClinicId, 
      String? gstInNo, 
      String? hfrId, 
      String? hipId, 
      String? hiuId, 
      String? isSetupDone, 
      String? isLiveClient, 
      String? addedBy, 
      String? addedOn, 
      String? updatedBy, 
      String? updatedOn, 
      String? status, 
      String? clinicQrCode,}){
    _clinicId = clinicId;
    _clinicTypeId = clinicTypeId;
    _clinicCode = clinicCode;
    _clinicName = clinicName;
    _registrationNo = registrationNo;
    _clinicAddress = clinicAddress;
    _clinicCity = clinicCity;
    _clinicState = clinicState;
    _clinicCountry = clinicCountry;
    _clinicPincode = clinicPincode;
    _clinicPhone = clinicPhone;
    _clinicMobile = clinicMobile;
    _clinicEmail = clinicEmail;
    _clinicWeb = clinicWeb;
    _clinicUpiId = clinicUpiId;
    _clinicFax = clinicFax;
    _clinicLoyaltyCenterNo = clinicLoyaltyCenterNo;
    _isNdhbEnabled = isNdhbEnabled;
    _clinicLogo = clinicLogo;
    _clinicReportHeader = clinicReportHeader;
    _clinicMapLink = clinicMapLink;
    _parentClinicId = parentClinicId;
    _gstInNo = gstInNo;
    _hfrId = hfrId;
    _hipId = hipId;
    _hiuId = hiuId;
    _isSetupDone = isSetupDone;
    _isLiveClient = isLiveClient;
    _addedBy = addedBy;
    _addedOn = addedOn;
    _updatedBy = updatedBy;
    _updatedOn = updatedOn;
    _status = status;
    _clinicQrCode = clinicQrCode;
}

  ClinicDetails.fromJson(dynamic json) {
    _clinicId = json['clinic_id'];
    _clinicTypeId = json['clinic_type_id'];
    _clinicCode = json['clinic_code'];
    _clinicName = json['clinic_name'];
    _registrationNo = json['registration_no'];
    _clinicAddress = json['clinic_address'];
    _clinicCity = json['clinic_city'];
    _clinicState = json['clinic_state'];
    _clinicCountry = json['clinic_country'];
    _clinicPincode = json['clinic_pincode'];
    _clinicPhone = json['clinic_phone'];
    _clinicMobile = json['clinic_mobile'];
    _clinicEmail = json['clinic_email'];
    _clinicWeb = json['clinic_web'];
    _clinicUpiId = json['clinic_upi_id'];
    _clinicFax = json['clinic_fax'];
    _clinicLoyaltyCenterNo = json['clinic_loyalty_center_no'];
    _isNdhbEnabled = json['is_ndhb_enabled'];
    _clinicLogo = json['clinic_logo'];
    _clinicReportHeader = json['clinic_report_header'];
    _clinicMapLink = json['clinic_map_link'];
    _parentClinicId = json['parent_clinic_id'];
    _gstInNo = json['gst_in_no'];
    _hfrId = json['hfr_id'];
    _hipId = json['hip_id'];
    _hiuId = json['hiu_id'];
    _isSetupDone = json['is_setup_done'];
    _isLiveClient = json['is_live_client'];
    _addedBy = json['added_by'];
    _addedOn = json['added_on'];
    _updatedBy = json['updated_by'];
    _updatedOn = json['updated_on'];
    _status = json['status'];
    _clinicQrCode = json['clinic_qr_code'];
  }
  String? _clinicId;
  String? _clinicTypeId;
  String? _clinicCode;
  String? _clinicName;
  String? _registrationNo;
  String? _clinicAddress;
  String? _clinicCity;
  String? _clinicState;
  String? _clinicCountry;
  String? _clinicPincode;
  String? _clinicPhone;
  String? _clinicMobile;
  String? _clinicEmail;
  String? _clinicWeb;
  String? _clinicUpiId;
  String? _clinicFax;
  String? _clinicLoyaltyCenterNo;
  String? _isNdhbEnabled;
  String? _clinicLogo;
  dynamic _clinicReportHeader;
  String? _clinicMapLink;
  String? _parentClinicId;
  String? _gstInNo;
  String? _hfrId;
  String? _hipId;
  String? _hiuId;
  String? _isSetupDone;
  String? _isLiveClient;
  String? _addedBy;
  String? _addedOn;
  String? _updatedBy;
  String? _updatedOn;
  String? _status;
  String? _clinicQrCode;
ClinicDetails copyWith({  String? clinicId,
  String? clinicTypeId,
  String? clinicCode,
  String? clinicName,
  String? registrationNo,
  String? clinicAddress,
  String? clinicCity,
  String? clinicState,
  String? clinicCountry,
  String? clinicPincode,
  String? clinicPhone,
  String? clinicMobile,
  String? clinicEmail,
  String? clinicWeb,
  String? clinicUpiId,
  String? clinicFax,
  String? clinicLoyaltyCenterNo,
  String? isNdhbEnabled,
  String? clinicLogo,
  dynamic clinicReportHeader,
  String? clinicMapLink,
  String? parentClinicId,
  String? gstInNo,
  String? hfrId,
  String? hipId,
  String? hiuId,
  String? isSetupDone,
  String? isLiveClient,
  String? addedBy,
  String? addedOn,
  String? updatedBy,
  String? updatedOn,
  String? status,
  String? clinicQrCode,
}) => ClinicDetails(  clinicId: clinicId ?? _clinicId,
  clinicTypeId: clinicTypeId ?? _clinicTypeId,
  clinicCode: clinicCode ?? _clinicCode,
  clinicName: clinicName ?? _clinicName,
  registrationNo: registrationNo ?? _registrationNo,
  clinicAddress: clinicAddress ?? _clinicAddress,
  clinicCity: clinicCity ?? _clinicCity,
  clinicState: clinicState ?? _clinicState,
  clinicCountry: clinicCountry ?? _clinicCountry,
  clinicPincode: clinicPincode ?? _clinicPincode,
  clinicPhone: clinicPhone ?? _clinicPhone,
  clinicMobile: clinicMobile ?? _clinicMobile,
  clinicEmail: clinicEmail ?? _clinicEmail,
  clinicWeb: clinicWeb ?? _clinicWeb,
  clinicUpiId: clinicUpiId ?? _clinicUpiId,
  clinicFax: clinicFax ?? _clinicFax,
  clinicLoyaltyCenterNo: clinicLoyaltyCenterNo ?? _clinicLoyaltyCenterNo,
  isNdhbEnabled: isNdhbEnabled ?? _isNdhbEnabled,
  clinicLogo: clinicLogo ?? _clinicLogo,
  clinicReportHeader: clinicReportHeader ?? _clinicReportHeader,
  clinicMapLink: clinicMapLink ?? _clinicMapLink,
  parentClinicId: parentClinicId ?? _parentClinicId,
  gstInNo: gstInNo ?? _gstInNo,
  hfrId: hfrId ?? _hfrId,
  hipId: hipId ?? _hipId,
  hiuId: hiuId ?? _hiuId,
  isSetupDone: isSetupDone ?? _isSetupDone,
  isLiveClient: isLiveClient ?? _isLiveClient,
  addedBy: addedBy ?? _addedBy,
  addedOn: addedOn ?? _addedOn,
  updatedBy: updatedBy ?? _updatedBy,
  updatedOn: updatedOn ?? _updatedOn,
  status: status ?? _status,
  clinicQrCode: clinicQrCode ?? _clinicQrCode,
);
  String? get clinicId => _clinicId;
  String? get clinicTypeId => _clinicTypeId;
  String? get clinicCode => _clinicCode;
  String? get clinicName => _clinicName;
  String? get registrationNo => _registrationNo;
  String? get clinicAddress => _clinicAddress;
  String? get clinicCity => _clinicCity;
  String? get clinicState => _clinicState;
  String? get clinicCountry => _clinicCountry;
  String? get clinicPincode => _clinicPincode;
  String? get clinicPhone => _clinicPhone;
  String? get clinicMobile => _clinicMobile;
  String? get clinicEmail => _clinicEmail;
  String? get clinicWeb => _clinicWeb;
  String? get clinicUpiId => _clinicUpiId;
  String? get clinicFax => _clinicFax;
  String? get clinicLoyaltyCenterNo => _clinicLoyaltyCenterNo;
  String? get isNdhbEnabled => _isNdhbEnabled;
  String? get clinicLogo => _clinicLogo;
  dynamic get clinicReportHeader => _clinicReportHeader;
  String? get clinicMapLink => _clinicMapLink;
  String? get parentClinicId => _parentClinicId;
  String? get gstInNo => _gstInNo;
  String? get hfrId => _hfrId;
  String? get hipId => _hipId;
  String? get hiuId => _hiuId;
  String? get isSetupDone => _isSetupDone;
  String? get isLiveClient => _isLiveClient;
  String? get addedBy => _addedBy;
  String? get addedOn => _addedOn;
  String? get updatedBy => _updatedBy;
  String? get updatedOn => _updatedOn;
  String? get status => _status;
  String? get clinicQrCode => _clinicQrCode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['clinic_id'] = _clinicId;
    map['clinic_type_id'] = _clinicTypeId;
    map['clinic_code'] = _clinicCode;
    map['clinic_name'] = _clinicName;
    map['registration_no'] = _registrationNo;
    map['clinic_address'] = _clinicAddress;
    map['clinic_city'] = _clinicCity;
    map['clinic_state'] = _clinicState;
    map['clinic_country'] = _clinicCountry;
    map['clinic_pincode'] = _clinicPincode;
    map['clinic_phone'] = _clinicPhone;
    map['clinic_mobile'] = _clinicMobile;
    map['clinic_email'] = _clinicEmail;
    map['clinic_web'] = _clinicWeb;
    map['clinic_upi_id'] = _clinicUpiId;
    map['clinic_fax'] = _clinicFax;
    map['clinic_loyalty_center_no'] = _clinicLoyaltyCenterNo;
    map['is_ndhb_enabled'] = _isNdhbEnabled;
    map['clinic_logo'] = _clinicLogo;
    map['clinic_report_header'] = _clinicReportHeader;
    map['clinic_map_link'] = _clinicMapLink;
    map['parent_clinic_id'] = _parentClinicId;
    map['gst_in_no'] = _gstInNo;
    map['hfr_id'] = _hfrId;
    map['hip_id'] = _hipId;
    map['hiu_id'] = _hiuId;
    map['is_setup_done'] = _isSetupDone;
    map['is_live_client'] = _isLiveClient;
    map['added_by'] = _addedBy;
    map['added_on'] = _addedOn;
    map['updated_by'] = _updatedBy;
    map['updated_on'] = _updatedOn;
    map['status'] = _status;
    map['clinic_qr_code'] = _clinicQrCode;
    return map;
  }

}