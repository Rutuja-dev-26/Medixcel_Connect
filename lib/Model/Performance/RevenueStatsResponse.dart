/// sCode : 200
/// sMessage : "Revenue Stats fetched successfully"
/// sData : {"revenue_stats":{"today":{"billed":200,"paid":200,"pending":0},"month":{"billed":600,"paid":400,"pending":300},"toDate":3725}}

class RevenueStatsResponse {
  RevenueStatsResponse({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  RevenueStatsResponse.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
RevenueStatsResponse copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => RevenueStatsResponse(  sCode: sCode ?? _sCode,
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

/// revenue_stats : {"today":{"billed":200,"paid":200,"pending":0},"month":{"billed":600,"paid":400,"pending":300},"toDate":3725}

class SData {
  SData({
      RevenueStats? revenueStats,}){
    _revenueStats = revenueStats;
}

  SData.fromJson(dynamic json) {
    _revenueStats = json['revenue_stats'] != null ? RevenueStats.fromJson(json['revenue_stats']) : null;
  }
  RevenueStats? _revenueStats;
SData copyWith({  RevenueStats? revenueStats,
}) => SData(  revenueStats: revenueStats ?? _revenueStats,
);
  RevenueStats? get revenueStats => _revenueStats;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_revenueStats != null) {
      map['revenue_stats'] = _revenueStats?.toJson();
    }
    return map;
  }

}

/// today : {"billed":200,"paid":200,"pending":0}
/// month : {"billed":600,"paid":400,"pending":300}
/// toDate : 3725

class RevenueStats {
  RevenueStats({
      Today? today, 
      Month? month, 
      num? toDate,}){
    _today = today;
    _month = month;
    _toDate = toDate;
}

  RevenueStats.fromJson(dynamic json) {
    _today = json['today'] != null ? Today.fromJson(json['today']) : null;
    _month = json['month'] != null ? Month.fromJson(json['month']) : null;
    _toDate = json['toDate'];
  }
  Today? _today;
  Month? _month;
  num? _toDate;
RevenueStats copyWith({  Today? today,
  Month? month,
  num? toDate,
}) => RevenueStats(  today: today ?? _today,
  month: month ?? _month,
  toDate: toDate ?? _toDate,
);
  Today? get today => _today;
  Month? get month => _month;
  num? get toDate => _toDate;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_today != null) {
      map['today'] = _today?.toJson();
    }
    if (_month != null) {
      map['month'] = _month?.toJson();
    }
    map['toDate'] = _toDate;
    return map;
  }

}

/// billed : 600
/// paid : 400
/// pending : 300

class Month {
  Month({
      num? billed, 
      num? paid, 
      num? pending,}){
    _billed = billed;
    _paid = paid;
    _pending = pending;
}

  Month.fromJson(dynamic json) {
    _billed = json['billed'];
    _paid = json['paid'];
    _pending = json['pending'];
  }
  num? _billed;
  num? _paid;
  num? _pending;
Month copyWith({  num? billed,
  num? paid,
  num? pending,
}) => Month(  billed: billed ?? _billed,
  paid: paid ?? _paid,
  pending: pending ?? _pending,
);
  num? get billed => _billed;
  num? get paid => _paid;
  num? get pending => _pending;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['billed'] = _billed;
    map['paid'] = _paid;
    map['pending'] = _pending;
    return map;
  }

}

/// billed : 200
/// paid : 200
/// pending : 0

class Today {
  Today({
      num? billed, 
      num? paid, 
      num? pending,}){
    _billed = billed;
    _paid = paid;
    _pending = pending;
}

  Today.fromJson(dynamic json) {
    _billed = json['billed'];
    _paid = json['paid'];
    _pending = json['pending'];
  }
  num? _billed;
  num? _paid;
  num? _pending;
Today copyWith({  num? billed,
  num? paid,
  num? pending,
}) => Today(  billed: billed ?? _billed,
  paid: paid ?? _paid,
  pending: pending ?? _pending,
);
  num? get billed => _billed;
  num? get paid => _paid;
  num? get pending => _pending;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['billed'] = _billed;
    map['paid'] = _paid;
    map['pending'] = _pending;
    return map;
  }

}