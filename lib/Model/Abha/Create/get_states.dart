/// sCode : 200
/// sMessage : "States fetched successfully"
/// sData : [{"stateCode":35,"stateName":"ANDAMAN AND NICOBAR ISLANDS"},{"stateCode":28,"stateName":"ANDHRA PRADESH"},{"stateCode":12,"stateName":"ARUNACHAL PRADESH"},{"stateCode":18,"stateName":"ASSAM"},{"stateCode":10,"stateName":"BIHAR"},{"stateCode":4,"stateName":"CHANDIGARH"},{"stateCode":22,"stateName":"CHHATTISGARH"},{"stateCode":7,"stateName":"DELHI"},{"stateCode":30,"stateName":"GOA"},{"stateCode":24,"stateName":"GUJARAT"},{"stateCode":6,"stateName":"HARYANA"},{"stateCode":2,"stateName":"HIMACHAL PRADESH"},{"stateCode":1,"stateName":"JAMMU AND KASHMIR"},{"stateCode":20,"stateName":"JHARKHAND"},{"stateCode":29,"stateName":"KARNATAKA"},{"stateCode":32,"stateName":"KERALA"},{"stateCode":37,"stateName":"LADAKH"},{"stateCode":31,"stateName":"LAKSHADWEEP"},{"stateCode":23,"stateName":"MADHYA PRADESH"},{"stateCode":27,"stateName":"MAHARASHTRA"},{"stateCode":14,"stateName":"MANIPUR"},{"stateCode":17,"stateName":"MEGHALAYA"},{"stateCode":15,"stateName":"MIZORAM"},{"stateCode":13,"stateName":"NAGALAND"},{"stateCode":21,"stateName":"ODISHA"},{"stateCode":34,"stateName":"PUDUCHERRY"},{"stateCode":3,"stateName":"PUNJAB"},{"stateCode":8,"stateName":"RAJASTHAN"},{"stateCode":11,"stateName":"SIKKIM"},{"stateCode":33,"stateName":"TAMIL NADU"},{"stateCode":36,"stateName":"TELANGANA"},{"stateCode":38,"stateName":"THE DADRA AND NAGAR HAVELI AND DAMAN AND DIU"},{"stateCode":16,"stateName":"TRIPURA"},{"stateCode":9,"stateName":"UTTAR PRADESH"},{"stateCode":5,"stateName":"UTTARAKHAND"},{"stateCode":19,"stateName":"WEST BENGAL"}]

class GetStates {
  GetStates({
      num? sCode, 
      String? sMessage, 
      List<SDataState>? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  GetStates.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    if (json['sData'] != null) {
      _sData = [];
      json['sData'].forEach((v) {
        _sData?.add(SDataState.fromJson(v));
      });
    }
  }
  num? _sCode;
  String? _sMessage;
  List<SDataState>? _sData;
GetStates copyWith({  num? sCode,
  String? sMessage,
  List<SDataState>? sData,
}) => GetStates(  sCode: sCode ?? _sCode,
  sMessage: sMessage ?? _sMessage,
  sData: sData ?? _sData,
);
  num? get sCode => _sCode;
  String? get sMessage => _sMessage;
  List<SDataState>? get sData => _sData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sCode'] = _sCode;
    map['sMessage'] = _sMessage;
    if (_sData != null) {
      map['sData'] = _sData?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// stateCode : 35
/// stateName : "ANDAMAN AND NICOBAR ISLANDS"

class SDataState {
  SDataState({
      num? stateCode, 
      String? stateName,}){
    _stateCode = stateCode;
    _stateName = stateName;
}

  SDataState.fromJson(dynamic json) {
    _stateCode = json['stateCode'];
    _stateName = json['stateName'];
  }
  num? _stateCode;
  String? _stateName;
  SDataState copyWith({  num? stateCode,
  String? stateName,
}) => SDataState(  stateCode: stateCode ?? _stateCode,
  stateName: stateName ?? _stateName,
);
  num? get stateCode => _stateCode;
  String? get stateName => _stateName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['stateCode'] = _stateCode;
    map['stateName'] = _stateName;
    return map;
  }

}