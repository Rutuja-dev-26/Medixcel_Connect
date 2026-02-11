/// sCode : 200
/// sMessage : "App version details fetched successfully"
/// sData : {"version_details":{"version":"1.5.6","release_date":"2025-01-01"}}

class AppVersion {
  AppVersion({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  AppVersion.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
AppVersion copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => AppVersion(  sCode: sCode ?? _sCode,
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

/// version_details : {"version":"1.5.6","release_date":"2025-01-01"}

class SData {
  SData({
      VersionDetails? versionDetails,}){
    _versionDetails = versionDetails;
}

  SData.fromJson(dynamic json) {
    _versionDetails = json['version_details'] != null ? VersionDetails.fromJson(json['version_details']) : null;
  }
  VersionDetails? _versionDetails;
SData copyWith({  VersionDetails? versionDetails,
}) => SData(  versionDetails: versionDetails ?? _versionDetails,
);
  VersionDetails? get versionDetails => _versionDetails;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_versionDetails != null) {
      map['version_details'] = _versionDetails?.toJson();
    }
    return map;
  }

}

/// version : "1.5.6"
/// release_date : "2025-01-01"

class VersionDetails {
  VersionDetails({
      String? version, 
      String? releaseDate,}){
    _version = version;
    _releaseDate = releaseDate;
}

  VersionDetails.fromJson(dynamic json) {
    _version = json['version'];
    _releaseDate = json['release_date'];
  }
  String? _version;
  String? _releaseDate;
VersionDetails copyWith({  String? version,
  String? releaseDate,
}) => VersionDetails(  version: version ?? _version,
  releaseDate: releaseDate ?? _releaseDate,
);
  String? get version => _version;
  String? get releaseDate => _releaseDate;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['version'] = _version;
    map['release_date'] = _releaseDate;
    return map;
  }

}