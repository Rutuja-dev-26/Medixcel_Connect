/// status : "success"
/// results : [{"type":"user","app_id":"u1_deviceUUID_1087981","id":"6881ce4eee84b6a7f713bc53"}]

class SyncConciergeResponce {
  SyncConciergeResponce({
      String? status, 
      List<Results>? results,}){
    _status = status;
    _results = results;
}

  SyncConciergeResponce.fromJson(dynamic json) {
    _status = json['status'];
    if (json['results'] != null) {
      _results = [];
      json['results'].forEach((v) {
        _results?.add(Results.fromJson(v));
      });
    }
  }
  String? _status;
  List<Results>? _results;
SyncConciergeResponce copyWith({  String? status,
  List<Results>? results,
}) => SyncConciergeResponce(  status: status ?? _status,
  results: results ?? _results,
);
  String? get status => _status;
  List<Results>? get results => _results;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = _status;
    if (_results != null) {
      map['results'] = _results?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// type : "user"
/// app_id : "u1_deviceUUID_1087981"
/// id : "6881ce4eee84b6a7f713bc53"

class Results {
  Results({
      String? type, 
      String? appId, 
      String? id,}){
    _type = type;
    _appId = appId;
    _id = id;
}

  Results.fromJson(dynamic json) {
    _type = json['type'];
    _appId = json['app_id'];
    _id = json['id'];
  }
  String? _type;
  String? _appId;
  String? _id;
Results copyWith({  String? type,
  String? appId,
  String? id,
}) => Results(  type: type ?? _type,
  appId: appId ?? _appId,
  id: id ?? _id,
);
  String? get type => _type;
  String? get appId => _appId;
  String? get id => _id;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['type'] = _type;
    map['app_id'] = _appId;
    map['id'] = _id;
    return map;
  }

}