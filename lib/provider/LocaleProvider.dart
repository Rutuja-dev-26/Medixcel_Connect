import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class LocaleProvider extends ChangeNotifier {
  late bool _isLanguageChangeEnabled;
  late Locale _locale;

  LocaleProvider() {
    _isLanguageChangeEnabled = GetStorage().read("isLanguageChange") ?? false;

   // _locale = _isLanguageChangeEnabled ? Locale('hi') : Locale('en');
    //_locale = Locale('hi') ;
    final box = GetStorage();
    String? selectedOption = box.read('selectedLanguageOption');
    if (selectedOption == null) {
      selectedOption = "None";
    }

    ValueNotifier<String?> selectedOptionNotifier = ValueNotifier<String?>(selectedOption);
    var newLocale;
    if (selectedOptionNotifier.value=='hindi') {
      newLocale = Locale('hi');
    }
    else if (selectedOptionNotifier.value=='bengali') {
      newLocale = Locale('bn');
    }
    else {
      newLocale = Locale('en');
    }
    _locale = newLocale;
  }

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners(); // Rebuild MaterialApp
  }
}
