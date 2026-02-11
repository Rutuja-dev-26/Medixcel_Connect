/// sCode : 200
/// sMessage : "Bill content fetched successfully"
/// sData : {"bill_content":""}

class PrintBillResponse {
  PrintBillResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  PrintBillResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
PrintBillResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => PrintBillResponse(  sCode: sCode ?? _sCode,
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

/// bill_content : ""

class SData {
  SData({
      String? billContent,}){
    _billContent = billContent;
}

  SData.fromJson(dynamic json) {
    _billContent = json['bill_content'];
  }
  String? _billContent;
SData copyWith({  String? billContent,
}) => SData(  billContent: billContent ?? _billContent,
);
  String? get billContent => _billContent;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['bill_content'] = _billContent;
    return map;
  }

}