/// sCode : 200
/// sMessage : "Payment added successfully"
/// sData : {"bill_id":"8159"}

class MakeBillPaymentResponse {
  MakeBillPaymentResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  MakeBillPaymentResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
MakeBillPaymentResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => MakeBillPaymentResponse(  sCode: sCode ?? _sCode,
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

/// bill_id : "8159"

class SData {
  SData({
      String? billId,}){
    _billId = billId;
}

  SData.fromJson(dynamic json) {
    _billId = json['bill_id'];
  }
  String? _billId;
SData copyWith({  String? billId,
}) => SData(  billId: billId ?? _billId,
);
  String? get billId => _billId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['bill_id'] = _billId;
    return map;
  }

}