/// sCode : 200
/// sMessage : "Voice analyser history fetched successfully"
/// sData : [{"id":"709","added_on":"2025-07-15 13:32:05"}]

class AppointmentVaResponse {
  AppointmentVaResponse({
      num? sCode, 
      String? sMessage, 
      List<SDataList>? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  AppointmentVaResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    if (json['sData'] != null) {
      _sData = [];
      json['sData'].forEach((v) {
        _sData?.add(SDataList.fromJson(v));
      });
    }
  }
  num? _sCode;
  String? _sMessage;
  List<SDataList>? _sData;
AppointmentVaResponse copyWith({  num? sCode,
  String? sMessage,
  List<SDataList>? sData,
}) => AppointmentVaResponse(  sCode: sCode ?? _sCode,
  sMessage: sMessage ?? _sMessage,
  sData: sData ?? _sData,
);
  num? get sCode => _sCode;
  String? get sMessage => _sMessage;
  List<SDataList>? get sData => _sData;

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

/// id : "709"
/// added_on : "2025-07-15 13:32:05"

class SDataList {
  SDataList({
      String? id, 
      String? addedOn,}){
    _id = id;
    _addedOn = addedOn;
}

  SDataList.fromJson(dynamic json) {
    _id = json['id'];
    _addedOn = json['added_on'];
  }
  String? _id;
  String? _addedOn;
  SDataList copyWith({  String? id,
  String? addedOn,
}) => SDataList(  id: id ?? _id,
  addedOn: addedOn ?? _addedOn,
);
  String? get id => _id;
  String? get addedOn => _addedOn;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['added_on'] = _addedOn;
    return map;
  }

}