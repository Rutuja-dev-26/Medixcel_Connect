import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get_storage/get_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:outpatient_department/Model/profile/save_setting_details.dart';
import 'package:outpatient_department/Model/profile/setting_details.dart';
import 'package:outpatient_department/screens/profile/update_pin.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import 'package:provider/provider.dart';
import '../../Controller/app_setting_controller.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../provider/LocaleProvider.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/searchbar.dart';
import '../clinic/SelectStaffAttachedToClinic.dart';
import '../clinic/clinic_list.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _isAutoSyncEnabled = false;
  bool _isBiometricEnabled = false;
  bool _isAppUpdatesEnabled = false;
  bool _isUpcomingAppointmentsEnabled =
      GetStorage().read("isUpcomingAppointmentsEnabled") ?? false;
  bool _isMorningSummaryEnabled =
      GetStorage().read("isMorningSummaryEnabled") ?? false;
  bool _isLanguageChangeEnabled =
      GetStorage().read("isLanguageChange") ?? false;

  final box = GetStorage();
  bool showOption = false;
  bool isChecked = false;
  List<bool> _selectedOptions = [false, false, false, false, false, false];
  final AppSettingController _appSettingController = AppSettingController();
  SettingDetailsClass? settingDetailsClass;

  Future<void> fetchAppSettingDetails() async {
    try {
      final box = GetStorage();
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;

      var response = await _appSettingController.getAppSettingDetails(token);
      if (response != null && response.data != null) {
        print("Raw API Response: ${response.data}");
        SettingDetails settingDetails =
            settingDetailsFromJson(json.encode(response.data));
        var settings = settingDetails.sData?.settingDetails;

        if (settings != null) {
          setState(() {
            _selectedOptions = [
              settings.isBackdatedAppointmentsEnabled == "1",
              // settings.isTrackingWaitingTimeEnabled == "1",
              // settings.isAllowReceptionistPrintNotes == "1",
              // settings.isAllowReceptionistAttachMedicalRecords == "1",
              // settings.allowWhatsappMessageToSend == "1",
              // settings.allowEmailMessageToSend == "1",
            ];
          });
        }
      }
    } catch (error) {
      print("Error fetching settings: $error");
    }
  }

  Future<void> saveAppSettingDetails(List<bool> selectedOptions) async {
    try {
      final box = GetStorage();
      var clinicResponse = box.read(Constant.clinicTokenResponse);

      if (clinicResponse == null) {
        print("No clinic response found in storage!");
        return;
      }

      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData?.sAuthToken ?? "";

      if (token.isEmpty) {
        print("Auth token is missing!");
        return;
      }
      Map<String, dynamic> jsonData = {
        "is_tracking_waiting_time_enabled": "0",
        "is_backdated_appointments_enabled": selectedOptions[0] ? "1" : "0",
        "is_allow_receptionist_print_notes": "0",
        "is_allow_receptionist_attach_medical_records": "0",
        "allow_whatsapp_message_to_send": "0",
        "allow_email_message_to_send": "0",
        "whatsapp_settings": {
          "enable_patient_registration": "0",
          "enable_appointment_to_patient": "0",
          "enable_appointment_to_doctor": "0",
          "enable_consultation_finalization": "0",
          "mobile_number": "",
          "is_mobile_number_verified": "0",
          "daily_message_threshold_limit": "0"
        },
        "email_settings": {
          "enable_patient_registration": "0",
          "enable_appointment_to_patient": "0",
          "enable_appointment_to_doctor": "0",
          "enable_consultation_finalization": "0"
        }
      };

      print("Saving settings with data: ${json.encode(jsonData)}");
      var response =
          await _appSettingController.saveAppSettingDetails(jsonData, token);

      if (response != null && response.data != null) {
        print("Raw API Response: ${json.encode(response.data)}");
        SaveSettingDetails saveSettingDetails =
            saveSettingDetailsFromJson(json.encode(response.data));
        if (saveSettingDetails.sData?.success == true) {
          print("Settings saved successfully!");
          setState(() {
            showOption = false;
          });

          Utils.navigateToHome(context);
        } else {
          print("Failed to save settings: ${saveSettingDetails.sMessage}");
        }
      }
    } catch (error, stacktrace) {
      print("Error saving settings: $error");
      print("Stacktrace: $stacktrace");
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;

  void _showConsultationOptions(BuildContext context) {
    final box = GetStorage();
    String? selectedOption = box.read('selectedOption');
    if (selectedOption == null) {
      selectedOption = "None";
    }

    ValueNotifier<String?> selectedOptionNotifier =
        ValueNotifier<String?>(selectedOption);
    ValueNotifier<List<String>> swipedOptions = ValueNotifier<List<String>>(
      box.read('swipedOptions')?.cast<String>() ?? [],
    );

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      localText.defaultEmrSettings,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: ArgonColors.black),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Options
                  ValueListenableBuilder<List<String>>(
                    valueListenable: swipedOptions,
                    builder: (context, swipedList, _) {
                      return ValueListenableBuilder<String?>(
                        valueListenable: selectedOptionNotifier,
                        builder: (context, selected, _) {
                          return Column(
                            children: [
                              for (var option in [
                                {
                                  'icon': Icons.camera_alt_outlined,
                                  'color': ArgonColors.blueApp,
                                  'text': 'Take Photo',
                                  'title': localText.takePhoto,
                                  'storageKey': 'hideTakePhotoButton',
                                },
                                {
                                  'icon': Icons.smart_toy_outlined,
                                  'color': ArgonColors.green,
                                  'text': 'Use AI',
                                  'title': localText.useAI,
                                  'storageKey': 'hideUseAIButton',
                                },
                                {
                                  'icon': Icons.edit_note_outlined,
                                  'color': Colors.orange,
                                  'text': 'Write Clinical Notes',
                                  'title': localText.writeClinicalNotes,
                                  'storageKey': 'hideWriteNotesButton',
                                },
                              ])
                                Container(
                                  clipBehavior: Clip.hardEdge,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Slidable(
                                    endActionPane: (swipedList
                                                .contains(option['text']) ||
                                            selectedOptionNotifier.value ==
                                                option['text'])
                                        ? null
                                        : ActionPane(
                                            motion: DrawerMotion(),
                                            children: [
                                              SlidableAction(
                                                onPressed:
                                                    (BuildContext context) {
                                                  if (swipedList.contains(
                                                      option['text'])) {
                                                    swipedOptions.value =
                                                        swipedList
                                                            .where((item) =>
                                                                item !=
                                                                option['text'])
                                                            .toList();
                                                    /* box.write('swipedOptions', swipedOptions.value);
                                              if (option['storageKey'] != null) {
                                                box.write(option['storageKey'] as String, false);
                                              }*/
                                                  } else {
                                                    swipedOptions.value = [
                                                      ...swipedList,
                                                      option['text'] as String
                                                    ];
                                                    /* box.write('swipedOptions', swipedOptions.value);
                                              if (option['storageKey'] != null) {
                                                box.write(option['storageKey'] as String, true);
                                              }*/
                                                  }
                                                },
                                                backgroundColor:
                                                    ArgonColors.orangeApp,
                                                foregroundColor: Colors.white,
                                                icon: Icons.visibility_off,
                                                label: 'Hide',
                                              ),
                                            ],
                                          ),
                                    child: ListTile(
                                      leading: Icon(
                                        option['icon'] as IconData,
                                        color: option['color'] as Color,
                                      ),
                                      title: Text(
                                        option['title'] as String,
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      trailing:
                                          swipedList.contains(option['text'])
                                              ? Icon(Icons.visibility_off,
                                                  color: ArgonColors.orangeApp)
                                              : (selected == option['text']
                                                  ? Icon(Icons.check,
                                                      color: ArgonColors.green)
                                                  : null),
                                      onTap: () {
                                        if (!swipedList
                                            .contains(option['text'])) {
                                          selectedOptionNotifier.value =
                                              option['text'] as String?;
                                        } else {
                                          swipedOptions.value = swipedList
                                              .where((item) =>
                                                  item != option['text'])
                                              .toList();
                                          /*box.write('swipedOptions', swipedOptions.value);
                                          if (option['storageKey'] != null) {
                                            box.write(option['storageKey'] as String, false);
                                          }*/
                                        }
                                      },
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              localText.cancel,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                //// fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Flexible(
                          fit: FlexFit.loose,
                          child: ElevatedButton(
                            onPressed: () {
                              if (selectedOptionNotifier.value != null) {
                                box.write('selectedOption',
                                    selectedOptionNotifier.value);
                              }
                              box.write('swipedOptions', swipedOptions.value);

                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              localText.save,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                //fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLanguageOptions(BuildContext context) {
    final box = GetStorage();
    String? selectedOption = box.read('selectedLanguageOption');
    if (selectedOption == null) {
      selectedOption = "None";
    }

    ValueNotifier<String?> selectedOptionNotifier =
        ValueNotifier<String?>(selectedOption);

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;
        final localeProvider =
            Provider.of<LocaleProvider>(context, listen: false);
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      localText.change_language,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: ArgonColors.black),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Options
                  ValueListenableBuilder<String?>(
                    valueListenable: selectedOptionNotifier,
                    builder: (context, selected, _) {
                      return Column(
                        children: [
                          for (var option in [
                            {
                              'icon': Icons.language_outlined,
                              'color': ArgonColors.blueApp,
                              'text': localText.languageEnglish,
                              'storageKey': 'english',
                            },
                            {
                              'icon': Icons.language_outlined,
                              'color': ArgonColors.green,
                              'text': localText.languageHindi,
                              'storageKey': 'hindi',
                            },
                            {
                              'icon': Icons.language_outlined,
                              'color': Colors.orange,
                              'text': localText.languageBengali,
                              'storageKey': 'bengali',
                            },
                          ])
                            Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  option['icon'] as IconData,
                                  color: option['color'] as Color,
                                ),
                                title: Text(
                                  option['text'] as String,
                                  style: TextStyle(fontSize: 12),
                                ),
                                trailing: (selected == option['storageKey']
                                    ? Icon(Icons.check,
                                        color: ArgonColors.green)
                                    : null),
                                onTap: () {
                                  selectedOptionNotifier.value =
                                      option['storageKey'] as String?;
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              localText.cancel,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                // fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Flexible(
                          fit: FlexFit.loose,
                          child: ElevatedButton(
                            onPressed: () {
                              if (selectedOptionNotifier.value != null) {
                                box.write('selectedLanguageOption',
                                    selectedOptionNotifier.value);

                                if (selectedOptionNotifier.value == 'hindi') {
                                  const newLocale = Locale('hi');
                                  localeProvider.setLocale(newLocale);
                                } else if (selectedOptionNotifier.value ==
                                    'bengali') {
                                  const newLocale = Locale('bn');
                                  localeProvider.setLocale(newLocale);
                                } else {
                                  const newLocale = Locale('en');
                                  localeProvider.setLocale(newLocale);
                                }
                                /*  setState(() {
                                  box.write(Constant.isLanguageChange, value);
                                  _isLanguageChangeEnabled = value;
                                });
                          */
                              }
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              localText.save,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                // fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<BiometricType>? _availableBiometrics;
  bool _isAuthenticating = false;
  String _authorized = 'Not Authorized';
  final LocalAuthentication auth = LocalAuthentication();

  Future<void> _authenticateWithBiometrics() async {
    bool authenticated = false;
    try {
      setState(() {
        _isAuthenticating = true;
        _authorized = 'Authenticating...';
      });
      authenticated = await auth.authenticate(
        localizedReason: 'Please authenticate using your fingerprint or face.',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true, // Biometric only (fingerprint or face)
        ),
      );
    } on PlatformException catch (e) {
      _handleError(e);
      return;
    }
    if (mounted) {
      setState(() {
        _isAuthenticating = false;
        _authorized = authenticated ? 'Authorized' : 'Not Authorized';
      });

      if (authenticated) {
        setState(() {
          box.write(Constant.isBiometric, true);
          _isBiometricEnabled = true;
        });
      }
    }
  }

  void _handleError(PlatformException e) {
    print('Error: $e');
    setState(() {
      _isAuthenticating = false;
      _authorized = 'Error: ${e.message}';
    });
  }

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;

  @override
  void initState() {
    super.initState();
    fetchAppSettingDetails();
    _isBiometricEnabled = (box.read(Constant.isBiometric) ?? false);

    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
    // _checkBiometricStatus();
  }

  void _filterAppointments() {
    String query = _searchPatientController.text.toLowerCase();
    setState(() {
      filteredPatientData = Constant.samplePatientData
          .where((appointment) =>
              appointment.name!.toLowerCase().contains(query) ||
              appointment.mobile!.contains(query) ||
              appointment.serviceType!.toLowerCase().contains(query))
          .toList();
    });
  }

  Widget _buildNotificationOption(
      String title, bool value, Function(bool) onChanged,
      {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            Transform.scale(
              scale: 0.7,
              child: Switch(
                value: value,
                onChanged: onChanged,
                activeColor: ArgonColors.primary,
                inactiveThumbColor: Colors.grey,
                inactiveTrackColor: Colors.grey[300],
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        doctorName: Constant.doctorname,
        clinicName: Constant.clinicName,
        scaffoldKey: _scaffoldKey,
        isABDMEnabled: isABDMEnabled,
        onRefresh: (bool value) {
          setState(() {
            searchFlag = !searchFlag;
          });
        },
      ),
      backgroundColor: Colors.white,
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: Constant.settings),
      body: Column(
        children: [
          if (searchFlag)
            SearchAppointmentWidget(
              searchController: _searchPatientController,
              filteredAppointments: filteredPatientData,
              selectedAppointment: selectedPatient,
              onAppointmentSelected: (Appointments? appointment) {
                setState(() {
                  selectedPatient = appointment;
                  _searchPatientController.text = appointment?.name ?? '';
                });
              },
              onCloseButtonClick: (bool? value) {
                setState(() {
                  searchFlag = value!;
                });
              },
            ),
          // SizedBox(height: 20),
          Expanded(
            child: Container(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    vertical: 10.0, horizontal: 16.0),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.notifications_outlined,
                                color: Colors.black),
                            const SizedBox(width: 20),
                            Text(
                              localText.notifications,
                              style: const TextStyle(
                                  fontSize: 15, color: Colors.black54),
                            ),
                            const Spacer(),
                            Switch(
                              value: _isAutoSyncEnabled,
                              onChanged: (value) {
                                setState(() {
                                  _isAutoSyncEnabled = value;
                                });
                              },
                              activeColor: ArgonColors.primary,
                              inactiveThumbColor: Colors.grey,
                              inactiveTrackColor: Colors.grey[300],
                            ),
                          ],
                        ),
                        if (_isAutoSyncEnabled)
                          Container(
                            margin:
                                EdgeInsets.only(top: 10, left: 22, right: 20),
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  blurRadius: 5,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildNotificationOption(
                                  localText.appUpdates,
                                  _isAppUpdatesEnabled,
                                  (value) {
                                    setState(() {
                                      _isAppUpdatesEnabled = value;
                                    });
                                  },
                                ),
                                _buildNotificationOption(
                                  localText.upcomingAppointments,
                                  _isUpcomingAppointmentsEnabled,
                                  (value) {
                                    setState(() {
                                      _isUpcomingAppointmentsEnabled = value;
                                      GetStorage().write(
                                          "isUpcomingAppointmentsEnabled",
                                          value);
                                    });
                                  },
                                ),
                                _buildNotificationOption(
                                  localText.morningSummary,
                                  _isMorningSummaryEnabled,
                                  (value) {
                                    setState(() {
                                      _isMorningSummaryEnabled = value;
                                      GetStorage().write(
                                          "isMorningSummaryEnabled", value);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    child: Row(
                      children: [
                        Icon(Icons.fingerprint, color: Colors.black),
                        const SizedBox(width: 18),
                        Text(
                          localText.biometricLogin,
                          style: const TextStyle(
                              fontSize: 15, color: Colors.black54),
                        ),
                        const Spacer(),
                        Container(
                          width: 40,
                          child: SwitchListTile(
                            value: _isBiometricEnabled,
                            onChanged: (value) {
                              if (value) {
                                _authenticateWithBiometrics();
                              } else {
                                setState(() {
                                  box.write(Constant.isBiometric, value);
                                  _isBiometricEnabled = false;
                                });
                              }
                            },
                            activeColor: ArgonColors.primary,
                            inactiveThumbColor: Colors.grey,
                            inactiveTrackColor: Colors.grey[300],
                          ),
                        ),
                      ],
                    ),
                  ),

                  /*SettingsOption(
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    onTap: () {
                      // Add logic for Notifications if needed
                    },
                  ),*/

                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 25, horizontal: 16),
                    child: SettingsOption(
                      icon: Icons.lock_open_outlined,
                      title: localText.updatePin,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const UpdatePINScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 25, horizontal: 16),
                    child: SettingsOption(
                      icon: Icons.local_hospital_rounded,
                      title: localText.switchClinic,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  SelectStaffAttachedToClinicScreen()),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 25, horizontal: 16),
                    child: SettingsOption(
                      icon: Icons.person_pin_outlined,
                      title: localText.defaultEmrSettings,
                      onTap: () {
                        _showConsultationOptions(context);
                      },
                    ),
                  ),
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(
                  //       vertical: 25, horizontal: 16),
                  //   child: SettingsOption(
                  //     icon: Icons.app_settings_alt,
                  //     title: 'App Settings',
                  //     onTap: () {
                  //       _showAppSettingsDialog(context, _selectedOptions,
                  //               (updatedOptions) {
                  //             setState(() {
                  //               _selectedOptions = updatedOptions;
                  //             });
                  //           });
                  //     },
                  //   ),
                  // ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 25, horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SettingsOption(
                          icon: Icons.app_settings_alt,
                          title: localText.appSettings,
                          trailingIcon: showOption
                              ? Icons.keyboard_arrow_down
                              : Icons.arrow_forward_ios,
                          onTap: () {
                            setState(() {
                              showOption = !showOption;
                            });
                          },
                        ),
                        if (showOption)
                          Container(
                            margin:
                                EdgeInsets.only(top: 10, left: 22, right: 20),
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  blurRadius: 5,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10),
                                        child: Text(
                                          localText.allowBackDatedAppointments,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          softWrap: true,
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ),
                                    Transform.scale(
                                      scale: 0.7,
                                      // Reduces the size of the toggle switch
                                      child: Switch(
                                        value: _selectedOptions[0],
                                        activeColor: ArgonColors.primary,
                                        onChanged: (bool value) {
                                          setState(() {
                                            _selectedOptions[0] = value;
                                          });
                                          // Save settings immediately when toggled
                                          saveAppSettingDetails(
                                              _selectedOptions);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 25, horizontal: 16),
                    child: SettingsOption(
                      icon: Icons.language_outlined,
                      title: localText.change_language,
                      onTap: () {
                        _showLanguageOptions(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final IconData trailingIcon; // ✅ Add this parameter

  const SettingsOption({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingIcon = Icons.arrow_forward_ios, // Default icon
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.black),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 15, color: Colors.black54),
          ),
          const Spacer(),
          Icon(trailingIcon, color: Colors.black, size: 22),
          // ✅ Use dynamic trailing icon
        ],
      ),
    );
  }
}
