/// sCode : 200
/// sMessage : "Patients profile image fetched successfully"
/// sData : {"profile_image":"/phcqLJIBkGSsFRbz3uhy39hMrlMTYNGw23Q4UHtd2HfL1fGYZqX/n/+7q2FYBCEDaO/v8XezkPuSiRek1wiRS5XJe8dc31NdqDtB39+W1PIpfNftMfyOz6JdaTzM3MUTqahPhF2PKuCsB81fZUGOdlt+vQlReTtDV9eMTGEQl4nXnS9gUVgblD62HAGb8+Om6VDz8YrstLPxNvZwAAAABJRU5ErkJggg=="}

class GetProfileImageResposne {
  GetProfileImageResposne({
      num? sCode, 
      String? sMessage, 
      SData? sData,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _sData = sData;
}

  GetProfileImageResposne.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _sData = json['sData'] != null ? SData.fromJson(json['sData']) : null;
  }
  num? _sCode;
  String? _sMessage;
  SData? _sData;
GetProfileImageResposne copyWith({  num? sCode,
  String? sMessage,
  SData? sData,
}) => GetProfileImageResposne(  sCode: sCode ?? _sCode,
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

/// profile_image : "/phcqLJIBkGSsFRbz3uhy39hMrlMTYNGw23Q4UHtd2HfL1fGYZqX/n/+7q2FYBCEDaO/v8XezkPuSiRek1wiRS5XJe8dc31NdqDtB39+W1PIpfNftMfyOz6JdaTzM3MUTqahPhF2PKuCsB81fZUGOdlt+vQlReTtDV9eMTGEQl4nXnS9gUVgblD62HAGb8+Om6VDz8YrstLPxNvZwAAAABJRU5ErkJggg=="

class SData {
  SData({
      String? profileImage,}){
    _profileImage = profileImage;
}

  SData.fromJson(dynamic json) {
    _profileImage = json['profile_image'];
  }
  String? _profileImage;
SData copyWith({  String? profileImage,
}) => SData(  profileImage: profileImage ?? _profileImage,
);
  String? get profileImage => _profileImage;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['profile_image'] = _profileImage;
    return map;
  }

}