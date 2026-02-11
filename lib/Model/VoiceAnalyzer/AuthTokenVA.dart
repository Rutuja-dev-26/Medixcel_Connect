/// access_token : "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3Mzc3MjcyMjYsImlhdCI6MTczNzcyMzYyNiwicm9sZSI6ImNsaWVudCIsInN1YiI6IkRHaVowRWV6UElDalhTMFAwa2pHaGZTTVRqdjVGVEZ1In0.jBkFdzvnrGWtTBYyXSavf4t5teqqd1UBQaQ-hGm_HPk"
/// token_type : "Bearer"
/// expires_in : 3600

class AuthTokenVa {
  AuthTokenVa({
      String? accessToken, 
      String? tokenType, 
      num? expiresIn,}){
    _accessToken = accessToken;
    _tokenType = tokenType;
    _expiresIn = expiresIn;
}

  AuthTokenVa.fromJson(dynamic json) {
    _accessToken = json['access_token'];
    _tokenType = json['token_type'];
    _expiresIn = json['expires_in'];
  }
  String? _accessToken;
  String? _tokenType;
  num? _expiresIn;
AuthTokenVa copyWith({  String? accessToken,
  String? tokenType,
  num? expiresIn,
}) => AuthTokenVa(  accessToken: accessToken ?? _accessToken,
  tokenType: tokenType ?? _tokenType,
  expiresIn: expiresIn ?? _expiresIn,
);
  String? get accessToken => _accessToken;
  String? get tokenType => _tokenType;
  num? get expiresIn => _expiresIn;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['access_token'] = _accessToken;
    map['token_type'] = _tokenType;
    map['expires_in'] = _expiresIn;
    return map;
  }

}