import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Controller/consultation_manual_controller.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointmentData.dart'
    hide Vitals;
import 'package:outpatient_department/Model/Appointment/GetAppointments.dart';
import 'package:outpatient_department/Model/ConsultationManual/GetIcdCode.dart';
import 'package:outpatient_department/Model/ConsultationManual/GetVitals.dart';
import 'package:outpatient_department/Model/Login/VerifyOTPResponse.dart';
import 'package:outpatient_department/Model/VoiceAnalyzer/AudioAnalyzerResponse.dart'
    hide Vitals;
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/appointment/appointment_screen.dart';

import 'package:outpatient_department/screens/appointment/consultation_photo.dart';
import 'package:outpatient_department/screens/appointment/consultation_record_screen.dart';
import 'package:outpatient_department/screens/appointment/consultation_voice.dart';
import 'package:outpatient_department/screens/appointment/view_analyser_summary.dart';
import 'package:outpatient_department/screens/home/home.dart';
import 'package:outpatient_department/screens/patient/patient_history_screen.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';

import '../../Controller/AppointmentController.dart';
import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/AppointmentVAResponse.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import '../../Model/ConsultationManual/GetPrescriptionsMedicine.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/TeleConsultPopup.dart';
import '../../widgets/searchbar.dart';
import 'AnalyzedNotesSummary.dart';

class ManualViewConsultationScreen extends StatefulWidget {
  final Appointments appointment;

  // final VoiceAnalyserClass? tokenResponse;
  /* final String? currentFilePath;
  final String? analysedTime;
  final String? audioLength;*/

  const ManualViewConsultationScreen({
    super.key,
    required this.appointment,
    //  this.tokenResponse,
    // this.currentFilePath,
    // required this.analysedTime,
    // required this.audioLength
  });

  @override
  State<ManualViewConsultationScreen> createState() =>
      _ManualConsultationScreenState();
}

class _ManualConsultationScreenState
    extends State<ManualViewConsultationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  String _userInputText = '';
  bool isSummaryExpanded = false;
  final box = GetStorage();
  bool isSelected = false;
  List<Map<String, String>> filteredData = [];
  List<Map<String, String>> _selectedMedicines = [];
  TextEditingController doctorNotesController = TextEditingController();
  TextEditingController complaintsController = TextEditingController();
  TextEditingController diagnosisController = TextEditingController();
  TextEditingController followupDateController = TextEditingController();
  TextEditingController followupInstructionController = TextEditingController();

  Future<void> _selectDate(BuildContext context) async {
    DateTime currentDate = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate,
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      setState(() {
        followupDateController.text = _formatDate(pickedDate);
      });
    }
  }

  String _formatDate(DateTime date) {
    return "${date.day}-${date.month}-${date.year}";
  }

  // static const List<Map<String, dynamic>> staticRecommendations = [
  //   {"id": "4549", "service_name": "CBC", "service_id": "234", "reason": "CBC"},
  //   {
  //     "id": "4550",
  //     "service_name": "Xray",
  //     "service_id": "235",
  //     "reason": "Chest Xray"
  //   }
  // ];
  late List<String?> recommendationsList = [];

  Widget RecommendationsWidget(List<String?> recommendationsList) {
    final TextEditingController _controller = TextEditingController();
    final FocusNode _focusNode = FocusNode();

    void _addRecommendation(String value) {
      if (value.isNotEmpty && !recommendationsList.contains(value)) {
        setState(() {
          recommendationsList.add(value);
          _controller.clear();
        });
      }
    }

    void _removeRecommendation(int index) {
      setState(() {
        recommendationsList.removeAt(index);
      });
    }

    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      decoration: InputDecoration(
        hintText: 'Add or search recommendations',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        suffixIcon: IconButton(
          icon: Icon(Icons.add),
          onPressed: () => _addRecommendation(_controller.text),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
      ),
      onSubmitted: (value) => _addRecommendation(value),
      enableSuggestions: true,
      autocorrect: false,
    );
  }

  String _searchQuery = '';
  SDatas? _vitalsData;
  bool showABHA = false;
  Map<String, dynamic> vitalsData = {};

  Future<void> _fetchVitals() async {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    final String appointmentId =
        widget.appointment.appointmentId?.toString() ?? '';

    if (appointmentId.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final response = await _controller.getVitals(appointmentId, token);
      if (response != null) {
        print("Response Data: ${response.data}");
        if (response.statusCode == 200) {
          final jsonResponse = response.data;
          if (jsonResponse != null && jsonResponse['sData'] != null) {
            var sData = jsonResponse['sData'];
            if (sData['vital_data'] != null) {
              List<dynamic> vitalData = sData['vital_data'];
              (updatedVitals) {
                setState(() {
                  vitals = List<Map<String, dynamic>>.from(updatedVitals);
                });
              };
              _showVitalsDialog(
                context,
                vitalData,
                (updatedVitals) {
                  // Callback function to update vitals
                  setState(() {
                    vitals = List<Map<String, dynamic>>.from(updatedVitals);
                  });
                },
                tempController: tempController,
                hrController: hrController,
                bpController1: bpController1,
                bpController2: bpController2,
                bmiController: bmiController,
                rrController: rrController,
                htController: htController,
                wtController: wtController,
                rbsController: rbsController,
              );
            }
            setState(() {
              _isLoading = false;
            });

            print("Vitals successfully fetched.");
          } else {
            setState(() {
              _isLoading = false;
            });
          }
        } else {
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error during API call: $e");
    }
  }

  void _calculateBMI(TextEditingController ht, TextEditingController wt,
      TextEditingController bmi) {
    final heightText = ht.text.trim();
    final weightText = wt.text.trim();

    double? heightCm = double.tryParse(heightText);
    double? weightKg = double.tryParse(weightText);

    if (heightCm != null && weightKg != null && heightCm > 0) {
      double heightM = heightCm / 100;
      double bmiValue = weightKg / (heightM * heightM);
      bmi.text = bmiValue.toStringAsFixed(1); // ✅ Set to controller
    } else {
      bmi.text = '';
    }
  }

  List<Map<String, dynamic>> vitals = [];

  void _showVitalsDialog(
    BuildContext context,
    List<dynamic> vitalData,
    Function(List<dynamic>) onVitalsSaved, {
    required TextEditingController tempController,
    required TextEditingController bpController1,
    required TextEditingController bpController2,
    required TextEditingController hrController,
    required TextEditingController bmiController,
    required TextEditingController rrController,
    required TextEditingController htController,
    required TextEditingController wtController,
    required TextEditingController rbsController,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;
        // Add listeners to auto-calculate BMI when height or weight changes
        // Trigger BMI calculation on height/weight change
        htController.addListener(
            () => _calculateBMI(htController, wtController, bmiController));
        wtController.addListener(
            () => _calculateBMI(htController, wtController, bmiController));
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localText.vitals,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Divider(),
                  SizedBox(height: 8),
                  Column(
                    children: [
                      ...vitalData.map((vital) {
                        String vitalShortCode = vital['vital_short_code'];
                        List<dynamic> fields = vital['fields'] ?? [];

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (vitalShortCode == 'BP')
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  children: [
                                    Text(
                                      '$vitalShortCode:',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(width: 8),
                                    Container(
                                      width: 50,
                                      child: TextField(
                                        controller: bpController1,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          focusedBorder: UnderlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (fields.isNotEmpty)
                                      Text(
                                        '${fields[0]['field_unit'] ?? ''}',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                    // Separator from API response
                                    Text(
                                      ' ${fields[0]['separator']} ',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    Container(
                                      width: 50,
                                      child: TextField(
                                        controller: bpController2,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          focusedBorder: UnderlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    if (fields.isNotEmpty)
                                      Text(
                                        '${fields[0]['field_unit'] ?? ''}',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                  ],
                                ),
                              )
                            else
                              ...fields.map((field) {
                                TextEditingController controller =
                                    TextEditingController();
                                switch (vitalShortCode) {
                                  case 'Temp':
                                    controller = tempController;
                                    break;
                                  case 'HR':
                                    controller = hrController;
                                    break;
                                  case 'BMI':
                                    controller = bmiController;
                                    break;
                                  case 'RR':
                                    controller = rrController;
                                    break;
                                  case 'Ht':
                                    controller = htController;
                                    break;
                                  case 'Wt':
                                    controller = wtController;
                                    break;
                                  case 'RBS':
                                    controller = rbsController;
                                    break;
                                  default:
                                    break;
                                }

                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Row(
                                    children: [
                                      Text(
                                        '$vitalShortCode:',
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      SizedBox(width: 8),
                                      Container(
                                        width: 50,
                                        child: TextField(
                                          controller: controller,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            enabledBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Colors.black),
                                            ),
                                            focusedBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Colors.black),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text(field['field_unit'] ?? ''),
                                    ],
                                  ),
                                );
                              }).toList(),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                  SizedBox(height: 20),
                  Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      onPressed: () {
                        List _vitals = [];

                        for (var vital in vitalData) {
                          String vitalShortCode =
                              vital['vital_short_code'] ?? '';
                          String vitalName = vital['sVitalName'] ?? '';
                          String vitalId = vital['iVitalID'] ?? '';
                          List<dynamic> fields = [];

                          if (vital['fields'] != null) {
                            for (var field in vital['fields']) {
                              String fieldId = field['field_id'] ?? '';
                              String fieldUnit = field['field_unit'] ?? '';
                              String separator = field['separator'] ?? '';
                              String value = '';

                              switch (vitalShortCode) {
                                case 'Temp':
                                  value = tempController.text;
                                  break;
                                case 'HR':
                                  value = hrController.text;
                                  break;
                                case 'BMI':
                                  value = bmiController.text;
                                  break;
                                case 'RR':
                                  value = rrController.text;
                                  break;
                                case 'BP':
                                  if (fieldId == "14") {
                                    value = bpController1.text;
                                  } else if (fieldId == "15") {
                                    value = bpController2.text;
                                  }
                                  break;
                                case 'Ht':
                                  value = htController.text;
                                  break;
                                case 'Wt':
                                  value = wtController.text;
                                  break;
                                case 'RBS':
                                  value = rbsController.text;
                                  break;
                                default:
                                  value = '';
                              }

                              fields.add({
                                "id": '',
                                "field_id": fieldId,
                                "field_unit": fieldUnit,
                                "separator": separator,
                                "value": value,
                              });
                            }
                          }

                          if (fields.isNotEmpty) {
                            _vitals.add({
                              "vital_name": vitalName,
                              "vital_short_code": vitalShortCode,
                              "vital_id": vitalId,
                              "fields": fields,
                            });
                          }
                          vitals.add({
                            "vital_name": vitalName,
                            "vital_short_code": vitalShortCode,
                            "vital_id": vitalId,
                            "fields": fields,
                          });
                        }

                        String jsonString = json.encode(vitals);

                        print(jsonString);

                        onVitalsSaved(vitals);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.blueApp,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        localText.save,
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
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

  Future<void> saveConsultationDetails(
    String appointmentId,
    String token,
    String userInputText,
    List<Map<String, dynamic>> vitals,
    List<Map<String, String>> icd10Codes,
    List<Map<String, String>> selectedMedicines,
    BuildContext context,
  ) async {
    bool isLoding = false;
    try {
      Utils.onLoading(context);
      // List<String> recommendations = recommendationsList;
      List<Map<String, dynamic>> formattedRecommendations = [];
      if (recommendationsList != null) {
        formattedRecommendations =
            recommendationsList.asMap().entries.map((entry) {
          int index = entry.key;
          String recommendation = entry.value!;
          return {
            // "id":"",
            "service_name": recommendation,
            "service_id": recommendation,
            "reason": ""
          };
        }).toList();
      }
      final Map<String, dynamic> requestData = {
        "diagnosis": {
          "provisional_diagnosis": diagnosisController.text,
          "icd10_codes": icd10Codes,
        },
        "recommendations": formattedRecommendations,
        "followup": {
          "date": followupDateController.text,
          "instruction": followupInstructionController.text
        },
        "symptoms": [
          {
            "selected": 'true',
            "disabled": "",
            "text": "",
            "id": "",
            "title": ""
          }
        ],
        "complaints": [
          {
            "text": complaintsController.text,
            "id": complaintsController.text,
            "days": ""
          }
        ],
        "vitals": [
          {
            "created_at": "",
            "set_id": "",
            "vitals": vitals,
          }
        ],
        "prescription": {
          "instruction": _userInputText, // User input text
          "items": _selectedMedicines.map((medicine) {
            return {
              "drug_id": medicine['drug_id']?.toString() ?? "",
              // Ensure it's not null
              "strength": medicine['strength'] ?? "",
              "roa": medicine['roa'] ?? "",
              "dosage": medicine['dosage'] ?? "",
              "frequency": medicine['frequency'] ?? "",
              "no_of_days": medicine['days'] ?? "",
              "start_date": medicine['start_date'] ?? "",
              "end_date": medicine['end_date'] ?? "",
              "formulation": medicine['formulation'] ?? "",
              "quantity": medicine['quantity'] ?? ""
            };
          }).toList()
        },
        "observations": [],
        "attachments": [],
        "covid19": [],
        "vaccination": {},
        "history": "",
        "doctor_notes": doctorNotesController.text,
        "treatment": '',
        "is_data_generated_from_analyzed_notes": ""
      };

      requestData.forEach((key, value) {
        print("$key: $value");
      });

      print("Selected Medicines: $selectedMedicines");
      print("Request Data save: ${jsonEncode(requestData)}");
      var voice = jsonEncode(requestData);
      final response = await _controller.saveManualConsultationDetails(
          appointmentId, requestData, token);

      if (response != null && response.statusCode == 200) {
        print("Consultation details saved successfully");
        String successMessage = response.data['sMessage'] ?? "";
        isLoding = true;
        Navigator.pop(context);
        _showSuccessDialog(context, successMessage);
        _resetFormData();
      } else {
        print("Failed to save consultation details");
      }
    } catch (e) {
      print("Error while saving consultation details: $e");
    } finally {
      if (isLoding = false) {
        Navigator.pop(context);
      }
    }
  }

  void _resetFormData() {
    setState(() {
      _userInputText = "";
      vitals = [];
      selectedItems.clear();
      _selectedMedicines.clear();
      diagnosisController.clear();
      complaintsController.clear();
      doctorNotesController.clear();
      recommendationsList = [];
      followupDateController.clear();
      followupInstructionController.clear();
    });
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          content: Text(
            message,
            style: TextStyle(
              fontSize: 15,
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomeScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  child: Text("OK"),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _handleSaveDetails() async {
    final String appointmentId =
        widget.appointment.appointmentId?.toString() ?? '';
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    List<Map<String, String>> icd10Codes = selectedItems.map((item) {
      return {
        "code": item['code'] ?? '',
        "description": item['description'] ?? '',
      };
    }).toList();

    try {
      await saveConsultationDetails(
        appointmentId,
        token,
        _userInputText,
        vitals,
        icd10Codes,
        _selectedMedicines,
        context,
      );

      setState(() {
        _isLoading = false; // Stop loader before showing dialog
      });
    } catch (e) {
      print("Error: $e");
      setState(() {
        _isLoading = false; // Stop loader on error
      });
    }
  }

  List<Prescriptions> _prescriptions = [];

  Future<void> fetchPrescriptions(String? keyword) async {
    final input = {"keyword": keyword};
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;

    try {
      final response = await _controller.getPrescriptionsMedicine(input, token);

      if (response != null && response.statusCode == 200) {
        final data = GetPrescriptionsMedicine.fromJson(response.data);
        print("Response data: ${response.data}");

        setState(() {
          _prescriptions = data.sData?.prescriptions ?? [];
          _isLoading = false;
          for (var prescription in _prescriptions) {
            print("Prescription: ${prescription.toJson()}");
          }
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error: $e"); // Print any errors
    }
  }

  void _showMedicineDialog(Prescriptions medicine) {
    final TextEditingController frequencyController = TextEditingController();
    final TextEditingController daysController = TextEditingController();
    final TextEditingController doseController = TextEditingController();
    final TextEditingController instructionsController =
        TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Add Details for ${medicine.genericName}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Frequency',
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: frequencyController,
                        decoration: InputDecoration.collapsed(hintText: null),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Days Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Days',
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: daysController,
                        decoration: InputDecoration.collapsed(hintText: null),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Dose
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Dose',
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: doseController,
                        decoration: InputDecoration.collapsed(hintText: null),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Instructions',
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: instructionsController,
                        decoration: InputDecoration.collapsed(hintText: null),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: ArgonColors.primary, fontSize: 12.sp),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final newMedicine = {
                  'drug_id': medicine.drugId?.toString() ??
                      "", // Ensure drug_id is included
                  'name': medicine.genericName ?? "",
                  'strength': medicine.strength ?? "",
                  'roa': medicine.rOA ?? "", // Route of Administration
                  'formulation': medicine.formulation ?? "",
                  'dosage': doseController.text.trim(),
                  'frequency': frequencyController.text.trim(),
                  'days': daysController.text.trim(),
                  'instructions': instructionsController.text.trim(),
                  'quantity': "",
                  "start_date": medicine.creationDate ?? "",
                  "end_date": medicine.drugExpiryDate ?? "",
                  "formulation": medicine.formulation ?? "",
                };

                print("Adding Medicine: $newMedicine"); // Debugging
                if (newMedicine.values.any((text) => text.isNotEmpty)) {
                  setState(() {
                    _selectedMedicines.add(Map<String, String>.from(
                        newMedicine)); // ✅ Convert Map type
                  });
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
                'Save',
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
            )
          ],
        );
      },
    );
  }

  final ConsultationManualController _controller =
      ConsultationManualController();
  List<IcdCodes> _icdCodes = [];
  bool _isLoading = true;
  List<Map<String, String>> selectedItems = [];

  Future<void> _fetchIcdCodes(String keyword) async {
    final input = {"keyword": keyword};
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;

    try {
      final response = await _controller.getICDCodes(input, token);

      if (response != null && response.statusCode == 200) {
        final data = GetIcdCode.fromJson(response.data);
        setState(() {
          _icdCodes = data.sData?.icdCodes ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool isICDSelected = false;

  void showICD10Dialog() async {
    List<Map<String, String>> filteredData = [];
    List<Map<String, String>> icd10Data = [];
    bool isLoading = true;

    await _fetchIcdCodes("").then((_) {
      icd10Data = _icdCodes.map((icdCode) {
        return {
          "code": icdCode.value ?? "",
          "description": icdCode.description ?? "",
        };
      }).toList();
      isLoading = false;
    });

    final result = await showDialog<List<Map<String, String>>>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: EdgeInsets.zero,
              child: WillPopScope(
                onWillPop: () async {
                  Navigator.of(context).pop(selectedItems);
                  return false;
                },
                child: Scaffold(
                  backgroundColor: Colors.white,
                  appBar: AppBar(
                    automaticallyImplyLeading: false,
                    backgroundColor: Colors.white,
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select ICD-10 Codes',
                          style: TextStyle(fontSize: 20),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () {
                            Navigator.of(context).pop(selectedItems);
                          },
                        ),
                      ],
                    ),
                  ),
                  body: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: 'Search',
                            labelStyle: TextStyle(fontSize: 18),
                            suffixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            floatingLabelBehavior: FloatingLabelBehavior.never,
                          ),
                          onChanged: (value) async {
                            setState(() {
                              isLoading = true;
                            });
                            if (value.length >= 3) {
                              await _fetchIcdCodes(value).then((_) {
                                filteredData = _icdCodes.map((icdCode) {
                                  return {
                                    "code": icdCode.value ?? "",
                                    "description": icdCode.description ?? "",
                                  };
                                }).toList();
                              });

                              // ✅ FIX: keep previously selected items visible in result
                              for (var selected in selectedItems) {
                                if (!filteredData.any(
                                    (e) => e["code"] == selected["code"])) {
                                  filteredData.insert(0, selected);
                                }
                              }
                            } else {
                              filteredData = [];
                            }
                            setState(() {
                              isLoading = false;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: isLoading
                            ? Center(child: CircularProgressIndicator())
                            : filteredData.isEmpty
                                ? Center(
                                    child: Text(
                                      'No ICD-10 Code found',
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    child: DataTable(
                                      columnSpacing: 12,
                                      headingRowHeight: 40,
                                      dataRowMinHeight: 50,
                                      dataRowMaxHeight: double.infinity,
                                      columns: [
                                        DataColumn(
                                          label: Text(
                                            'S.No',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Code',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Description',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Action',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                        ),
                                      ],
                                      rows: (() {
                                        // ✅ Move selected to top
                                        List<Map<String, String>> sortedData = [
                                          ...filteredData
                                        ];

                                        sortedData.sort((a, b) {
                                          bool aSelected = selectedItems.any(
                                              (e) => e["code"] == a["code"]);
                                          bool bSelected = selectedItems.any(
                                              (e) => e["code"] == b["code"]);

                                          if (aSelected && !bSelected)
                                            return -1;
                                          if (!aSelected && bSelected) return 1;
                                          return 0;
                                        });

                                        return sortedData
                                            .asMap()
                                            .entries
                                            .map((entry) {
                                          int index = entry.key;
                                          var item = entry.value;

                                          // ✅ FIX: identify selected by code
                                          bool isSelected = selectedItems.any(
                                              (e) => e["code"] == item["code"]);

                                          return DataRow(
                                            cells: [
                                              DataCell(
                                                Text(
                                                  '${index + 1}',
                                                  style:
                                                      TextStyle(fontSize: 16),
                                                ),
                                              ),
                                              DataCell(
                                                Text(
                                                  item['code']!,
                                                  style:
                                                      TextStyle(fontSize: 16),
                                                ),
                                              ),
                                              DataCell(
                                                Container(
                                                  width: double.infinity,
                                                  child: Text(
                                                    item['description']!,
                                                    style:
                                                        TextStyle(fontSize: 16),
                                                    softWrap: true,
                                                    overflow:
                                                        TextOverflow.visible,
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                IconButton(
                                                  icon: Icon(
                                                    isSelected
                                                        ? Icons.remove
                                                        : Icons.add,
                                                    color: isSelected
                                                        ? Colors.red
                                                        : ArgonColors.green,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      if (isSelected) {
                                                        selectedItems
                                                            .removeWhere((e) =>
                                                                e["code"] ==
                                                                item["code"]);
                                                      } else {
                                                        selectedItems.add(item);
                                                      }
                                                    });
                                                  },
                                                ),
                                              ),
                                            ],
                                          );
                                        }).toList();
                                      })(),
                                    ),
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedItems = result;
        isICDSelected = selectedItems.isNotEmpty;
      });
    }
  }

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  bool hideTakePhotoButton = true;
  bool hideUseAIButton = true;

  void resetButtonVisibility() {
    box.write('hideTakePhotoButton', false);
    box.write('hideUseAIButton', false);
    setState(() {
      hideTakePhotoButton = false;
      hideUseAIButton = false;
    });
  }

  Vitals? getLatestVital(List<Vitals> vitalsList) {
    if (vitalsList.isEmpty) return null;
    vitalsList.sort((a, b) =>
        int.parse(b.setId ?? '0').compareTo(int.parse(a.setId ?? '0')));
    return vitalsList.first;
  }

  TextEditingController tempController = TextEditingController();
  TextEditingController hrController = TextEditingController();
  TextEditingController bmiController = TextEditingController();
  TextEditingController rrController = TextEditingController();
  TextEditingController bpController1 = TextEditingController();
  TextEditingController bpController2 = TextEditingController();
  TextEditingController htController = TextEditingController();
  TextEditingController wtController = TextEditingController();
  TextEditingController rbsController = TextEditingController();
  bool isVitalsEntered = false;
  List<TextEditingController> vitalControllers = [];

  @override
  void initState() {
    super.initState();
    _initializeListeners();
    fetchPrescriptions("");
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);

    var swipedOptions = box.read('swipedOptions')?.cast<String>() ?? [];
    for (var option in swipedOptions) {
      if (option == 'Take Photo') {
        hideTakePhotoButton = false;
      } else if (option == 'Use AI') {
        hideUseAIButton = false;
      } else if (option == 'Write Clinical Notes') {}
    }
    _fetchGetAppointmentData();
    _getDataVoicePlayRecord();
  }

  AppointmentData? getAppointmentData;

  Future<void> _fetchGetAppointmentData() async {
    //  isLoading=true;
    if (await Utils.isConnected()) {
      Utils.onLoading(context);
      try {
        final controller = GetPatientAppointmentsController();
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;
        String appointmentId =
            widget.appointment?.appointmentId?.toString() ?? "";
        print('token: $token');

        final response =
            await controller.getAppointmentData(appointmentId, token);
        print('  ➤ Appointment ID: $appointmentId');
        print('GetAppointmentData: ${response?.data}');

        if (response != null && response.statusCode == 200) {
          print('  ➤ Response Data: ${response?.data}');
          final result = GetAppointmentData.fromJson(response.data);
          setState(() {
            getAppointmentData = result.sData?.appointmentData;
            setData();
          });
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);

        setState(() {
          //   isLoading = false;
        });
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  void setData() {
    var followDate = getAppointmentData?.helpers?.followup?.date ?? "";
    followupInstructionController.text =
        getAppointmentData?.helpers?.followup?.instruction ?? "";
    followupDateController.text = followDate != '01-01-0001' ? followDate : '';
    //diagnosisController.text = getAppointmentData?.helpers?.diagnosis?.provisionalDiagnosis ?? '';

    final diagnosisText =
        getAppointmentData?.helpers?.diagnosis?.provisionalDiagnosis ?? '';

    final uniqueDiagnosisList = diagnosisText
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    final finalDiagnosisText = uniqueDiagnosisList.join(', ');

    diagnosisController.text = finalDiagnosisText ?? '';

    doctorNotesController.text =
        getAppointmentData?.helpers?.doctorNotes?.toString() ?? '';
    vitalControllers.forEach((controller) {
      controller.addListener(_checkVitalsEntered);
    });
    if (getAppointmentData?.helpers?.complaints != null) {
      var uniqueNames = getAppointmentData!.helpers!.complaints!
          .map((c) => c.text)
          .toSet()
          .toList();
      String uniqueString = uniqueNames.join(', ');

      // Split by comma and trim each entry
      List<String> parts = uniqueString
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      // Remove duplicates (case-insensitive, optional)
      List<String> uniqueParts = parts.toSet().toList();

      // Join back to string
      complaintsController.text = uniqueParts.join(', ');
    }
    /*complaintsController.text = getAppointmentData!.helpers!.complaints!
        .map((complaint) => '${complaint.text ?? 'Unknown Complaint'}')
        .join(', ') ??
        '';*/
    recommendationsList = getAppointmentData?.helpers?.recommendations
            ?.map((recommendation) => recommendation.serviceName ?? '')
            .toList() ??
        [];
    _selectedMedicines =
        getAppointmentData?.helpers?.prescription?.items?.map((prescription) {
              return {
                'drug_id': prescription.drugId?.toString() ?? "",
                'name': prescription.genericName ?? "",
                'strength': prescription.strength ?? "",
                'roa': prescription.roa?.toString() ?? "",
                'formulation': prescription.formulation ?? "",
                'dosage': prescription.dosage ?? "",
                'frequency': prescription.frequency ?? "",
                'days': prescription.noOfDays ?? "",
                'instructions': '',
                'quantity': prescription.quality ?? "",
                'start_date': prescription.startDate?.toString() ?? "",
                'end_date': prescription.endDate?.toString() ?? "",
                'formulation': prescription.formulation?.toString() ?? "",
              };
            }).toList() ??
            [];
    /*_userInputText = getAppointmentData?.helpers?.prescription?.items
        ?.map((prescription) => prescription.name ?? 'Unknown Medicine')
        .join(', ') ??
        'No prescriptions available';*/

    _userInputText =
        getAppointmentData?.helpers?.prescription?.instruction ?? '';
    if (getAppointmentData?.helpers?.diagnosis?.icd10Codes != null &&
        getAppointmentData!.helpers!.diagnosis!.icd10Codes!.isNotEmpty) {
      List<Map<String, String>>? icd10Codes =
          getAppointmentData?.helpers?.diagnosis!.icd10Codes!.map((item) {
        return {
          'code': item.code ?? '',
          'description': item.text ?? '',
          'text': '${item.code}: ${item.text}',
        };
      }).toList();
      selectedItems = icd10Codes!;
    }

    // Handle vitals data
    if (getAppointmentData?.helpers?.vitals != null &&
        getAppointmentData!.helpers!.vitals!.isNotEmpty) {
      //var latestVitalSet = getAppointmentData!.helpers!.vitals!.last;
      final latestVitalSet =
          getLatestVital(getAppointmentData!.helpers!.vitals ?? []);
      List<VitalsData> vitalList = latestVitalSet?.vitals ?? [];
      vitals.clear();

      try {
        for (var vital in vitalList) {
          String vitalShortCode = vital.vitalShortCode ?? '';
          String vitalName = vital.vitalName ?? '';
          String vitalId = vital.vitalId ?? '';
          List<FieldsAppt> fields = vital.fields ?? [];
          for (var field in fields) {
            String fieldId = field.fieldId ?? '';
            String value = field.value ?? '';

            switch (vitalShortCode) {
              case 'Temp':
                tempController.text = value;
                break;
              case 'HR':
                hrController.text = value;
                break;
              case 'RR':
                rrController.text = value;
                break;
              case 'BP':
                if (fieldId == '14') {
                  bpController1.text = value;
                } else if (fieldId == '15') {
                  bpController2.text = value;
                }
                break;
              case 'Ht':
                htController.text = value;
                break;
              case 'Wt':
                wtController.text = value;
                break;
              case 'BMI':
                bmiController.text = value;
                break;
              case 'RBS':
                rbsController.text = value;
                break;
            }
          }
          vitals.add({
            'vital_name': vitalName,
            'vital_short_code': vitalShortCode,
            'vital_id': vitalId,
            'fields': fields,
          });
        }
      } catch (e) {
        print('a');
      }

      // Print vitals for debugging
      print('Vitals set: ${json.encode(vitals)}');
    } else {
      // Clear controllers if no vitals data
      tempController.clear();
      hrController.clear();
      rrController.clear();
      bpController1.clear();
      bpController2.clear();
      htController.clear();
      wtController.clear();
      bmiController.clear();
      rbsController.clear();
      vitals = [];
    }
  }

  void _initializeListeners() {
    bpController1.addListener(_checkVitalsEntered);
    bpController2.addListener(_checkVitalsEntered);
    vitalControllers.forEach((controller) {
      controller.addListener(_checkVitalsEntered);
    });
  }

  List<SDataList> listRecording = [];

  Future<void> _getDataVoicePlayRecord() async {
    if (await Utils.isConnected()) {
      // Utils.onLoading(context);

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await appointmentcontroller.getAppointmentVC(
            widget.appointment!.appointmentId.toString(), token);

        if (response != null) {
          AppointmentVaResponse appointments =
              AppointmentVaResponse.fromJson(response.data);

          if (appointments.sCode == 200) {
            setState(() {
              if (appointments.sData != null &&
                  appointments.sData!.isNotEmpty) {
                listRecording = appointments.sData!;
              }
            });
          } else {
            // Utils.showToastMessage('${appointments.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        //Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  void _checkVitalsEntered() {
    setState(() {
      isVitalsEntered =
          vitalControllers.any((controller) => controller.text.isNotEmpty) ||
              bpController1.text.isNotEmpty ||
              bpController2.text.isNotEmpty;
    });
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

  bool isPlaying = false;
  AudioPlayer _audioPlayer = AudioPlayer();

  /* Future<void> _playAudio() async {
    String? recordedAudioFilePath = widget.currentFilePath;
    if (recordedAudioFilePath != null &&
        File(recordedAudioFilePath!).existsSync()) {
      if (isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(DeviceFileSource(recordedAudioFilePath!));
      }
      setState(() {
        isPlaying = !isPlaying;
      });
    } else {
      Utils.showToastMessage("No audio file found!");
    }
  }*/

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    bpController1.removeListener(_checkVitalsEntered);
    bpController2.removeListener(_checkVitalsEntered);
    bpController1.dispose();
    bpController2.dispose();
    vitalControllers.forEach((controller) {
      controller.removeListener(_checkVitalsEntered);
      controller.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    // bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    final appointment = widget.appointment;
    return Scaffold(
      drawerEnableOpenDragGesture: false,
      key: _scaffoldKey,
      drawer: ArgonDrawer(currentPage: ''),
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
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (searchFlag)
                    SearchAppointmentWidget(
                      searchController: _searchPatientController,
                      filteredAppointments: filteredPatientData,
                      selectedAppointment: selectedPatient,
                      onAppointmentSelected: (Appointments? appointment) {
                        setState(() {
                          selectedPatient = appointment;
                          _searchPatientController.text =
                              appointment?.patientId.toString() ?? '';
                        });
                      },
                      onCloseButtonClick: (bool? value) {
                        setState(() {
                          searchFlag = value!;
                        });
                      },
                    ),
                  /* Align(
                    alignment: Alignment.centerRight, // Aligns row to the right
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true, // 👈 Important: starts from right
                      child: Row(
                        children: listRecording.asMap().entries.map((entry) {
                          int index = entry.key;
                          var data = entry.value;

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ViewAnalyzedNotesSummary(
                                      appointmentId: appointment.appointmentId?.toString() ?? '',
                                      listRecording: listRecording??[],
                                    ),
                                  ),
                                );
                              },
                              child: Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                                color: ArgonColors.primary,
                                size: 27.sp,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),*/

                  Container(
                    color: Colors.white30,
                    padding: const EdgeInsets.only(
                        left: 12.0, top: 0.0, bottom: 4.0, right: 12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          PatientHistoryScreen(
                                            appointment: appointment,
                                          )),
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    appointment.name ?? '',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 5.0.sp),
                                  if ((appointment.gender != null &&
                                          appointment.gender!.isNotEmpty) ||
                                      (appointment.age != null &&
                                          appointment.age.toString() != "0"))
                                    Text(
                                      '(${(appointment.gender != null && appointment.gender!.isNotEmpty) ? '${appointment.gender!.substring(0, 1)}' : ''}${((appointment.gender != null && appointment.gender!.isNotEmpty) && ((appointment.age != null && appointment.age.toString() != '' && appointment.age.toString() != '0'))) ? '/' : ''}${(appointment.age != null && appointment.age.toString() != '' && appointment.age.toString() != '0') ? appointment.age : ''}${appointment.ageType == 'Years' ? '' : appointment.ageType ?? ''})',

                                      // '(${appointment.gender?[0]}/${appointment.age!}${appointment.ageType == 'Years' ? '' : appointment.ageType})',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  // SizedBox(width: 10),
                                ],
                              ),
                            ),
                            Spacer(),
                            Row(
                              children: [
                                if (appointment?.abha_address != null &&
                                    appointment.abha_address!.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      print(showABHA);
                                      setState(() {
                                        showABHA = !showABHA;
                                      });
                                      print(showABHA);
                                    },
                                    child: Image.asset(
                                      'assets/img/abha_logo.jpg',
                                      height: 32,
                                      width: 32,
                                    ),
                                  ),
                                if (listRecording.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4.0, vertical: 2.0),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ViewAnalyzedNotesSummary(
                                              appointmentId: appointment
                                                      .appointmentId
                                                      ?.toString() ??
                                                  '',
                                              listRecording:
                                                  listRecording ?? [],
                                            ),
                                          ),
                                        );
                                      },
                                      child: Icon(
                                        isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow_rounded,
                                        color: ArgonColors.primary,
                                        size: 27.sp,
                                      ),
                                    ),
                                  ),

                                /* if (widget.tokenResponse != null &&
                                    widget.currentFilePath != null)*/

                                /*                                  // Dynamically generate play/pause icons
                                ...listRecording.asMap().entries.map((entry) {
                                  int index = entry.key;
                                  var data = entry.value;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ViewAnalyzedNotesSummary(
                                              appointmentId: appointment.appointmentId?.toString() ?? '',
                                              recordingId: data.id??'',
                                              addedOn: data.addedOn??'',
                                            ),
                                          ),
                                        );
                                      },
                                      child: Icon(
                                        isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                                        color: ArgonColors.primary,
                                        size: 27.sp,
                                      ),
                                    ),
                                  );
                                }).toList(),
*/
                                /* GestureDetector(
                                  onTap: () {
                                    */ /* Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ConsultationScreen(
                                            appointment: appointment,
                                            tokenResponse: widget.tokenResponse,
                                            currentFilePath: widget.currentFilePath,
                                          ),
                                        ),
                                      );

                                      */ /*

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ViewAnalyzedNotesSummary(
                                              appointmentId: appointment.appointmentId.toString()??'',
                                            ),
                                      ),
                                    );
                                  },
                                  child: Icon(
                                    isPlaying
                                        ? Icons.pause
                                        : Icons.play_arrow_rounded,
                                    color: ArgonColors.primary,
                                    size: 27.sp,
                                  ),
                                ),*/
                                if (appointment.teleconsultationTypeId == 1)
                                  GestureDetector(
                                    onTap: () async {
                                      if (getAppointmentData != null) {
                                        /*showDialog(
                                                                          context: context,
                                                                          builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!,),
                                                                        );*/
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => TeleConsultPage(
                                                appointmentData:
                                                    getAppointmentData!),
                                          ),
                                        );
                                      } else {
                                        Utils.showToastMessage(
                                            "No tele-consult details available");
                                      }
                                    },
                                    child: Icon(
                                      Icons.videocam,
                                      color: Color(0xFF333333),
                                      size: 22.sp,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 4.0),
                        Column(
                          children: [
                            Row(
                              children: [
                                if (appointment.mobile != null &&
                                    appointment.mobile!.isNotEmpty)
                                  IconButton(
                                    icon: Icon(Icons.phone,
                                        color: Colors.black, size: 20),
                                    onPressed: () {
                                      Utils.dialNumber(appointment!.mobile!);
                                    },
                                  ),
                                Text(
                                  appointment.mobile ?? '',
                                  style: TextStyle(
                                    fontSize: 16.0,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4.0),
                            if (showABHA)
                              Row(
                                children: [
                                  Text(
                                    '${appointment!.abha_address ?? ""}',
                                    style: TextStyle(
                                        fontSize: 14, color: ArgonColors.black),
                                  ),
                                ],
                              ),
                          ],
                        )
                      ],
                    ),
                  ),
                  // Medical Summary Section
                  Container(
                    color: Colors.white70,
                    padding: const EdgeInsets.only(left: 12.0, right: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  isSummaryExpanded = !isSummaryExpanded;
                                });
                              },
                              child: Text(
                                localText.medicalSummary,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.0,
                                  color: ArgonColors.primary,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                isSummaryExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: ArgonColors.primary,
                              ),
                              onPressed: () {
                                setState(() {
                                  isSummaryExpanded = !isSummaryExpanded;
                                });
                              },
                            ),
                            Spacer(),
                            /* ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize:
                                Size(35, 35), // Width: 100, Height: 50
                              ),
                              child: const Text(
                                'ABHA Records',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                            ),*/
                          ],
                        ),
                        if (isSummaryExpanded)
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              localText.visitedSummaryText,
                              style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        SizedBox(
                          height: 16,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.complaints,
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            ElevatedButton(
                              onPressed: () {
                                _fetchVitals();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isVitalsEntered
                                    ? ArgonColors.green
                                    : ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize:
                                    Size(30, 30), // Width: 100, Height: 50
                              ),
                              child: Text(
                                localText.vitals,
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: TextField(
                                controller: complaintsController,
                                maxLines: 4,
                                decoration: InputDecoration.collapsed(
                                  hintText: null,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              localText.diagnosis,
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            ElevatedButton(
                              onPressed: showICD10Dialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isICDSelected
                                    ? ArgonColors.green
                                    : ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize:
                                    Size(30, 30), // Width: 100, Height: 50
                              ),
                              child: Text(
                                localText.icd10,
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: TextField(
                                controller: diagnosisController,
                                maxLines: 4,
                                decoration: InputDecoration.collapsed(
                                  hintText: null,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        /*Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: selectedItems
                              .map((item) => Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border:
                                          Border.all(color: ArgonColors.green),
                                    ),
                                    child: Chip(
                                      label: Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text: localText.icd10,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black),
                                            ),
                                            TextSpan(
                                              text:
                                                  "${item['code']}:${item['description']}",
                                              style: TextStyle(
                                                  color: Colors.black),
                                            ),
                                          ],
                                        ),
                                      ),
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                            color: Colors.transparent),
                                      ),
                                      onDeleted: () {
                                        setState(() {
                                          selectedItems.remove(item);
                                        });
                                      },
                                    ),
                                  ))
                              .toList(),
                        ),*/
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: selectedItems.map((item) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: ArgonColors.green),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: "${localText.icd10}: ",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                "${item['code']}: ${item['description'] ?? ''}",
                                            style: const TextStyle(
                                                color: Colors.black),
                                          ),
                                        ],
                                      ),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedItems.remove(item);
                                      });
                                    },
                                    child: const Icon(
                                      Icons.highlight_remove_rounded,
                                      size: 18,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.prescription,
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              child: Stack(
                                children: [
                                  Card(
                                    color: Colors.white,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize
                                            .min, // 🔹 allow auto height
                                        children: [
                                          // 🔹 Search Bar
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  onChanged: (value) {
                                                    setState(() {
                                                      _searchQuery = value;
                                                    });
                                                  },
                                                  decoration: InputDecoration(
                                                    hintText: localText
                                                        .searchMedicinesHint,
                                                    hintStyle: const TextStyle(
                                                        color: Colors.grey),
                                                    border: InputBorder.none,
                                                  ),
                                                ),
                                              ),
                                              const Icon(Icons.search,
                                                  color: Colors.grey),
                                            ],
                                          ),

                                          Divider(
                                              color: Colors.grey[300],
                                              thickness: 1),

                                          // 🔹 User input area
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0),
                                            child: TextField(
                                              onChanged: (value) {
                                                setState(() {
                                                  _userInputText = value;
                                                });
                                              },
                                              decoration: const InputDecoration(
                                                hintText: null,
                                                border: InputBorder.none,
                                              ),
                                              maxLines: 3,
                                            ),
                                          ),

                                          const SizedBox(height: 8),

                                          // 🔹 Selected medicines list
                                          if (_selectedMedicines.isNotEmpty)
                                            Wrap(
                                              spacing:
                                                  6.0, // horizontal space between containers
                                              runSpacing:
                                                  6.0, // vertical space between rows
                                              children: _selectedMedicines
                                                  .map((medicine) {
                                                final details = [
                                                  medicine['name'],
                                                  medicine['frequency'],
                                                  medicine['days'],
                                                  medicine['instructions']
                                                ]
                                                    .where((text) =>
                                                        text != null &&
                                                        text.trim().isNotEmpty)
                                                    .join(', ');

                                                return details.isNotEmpty
                                                    ? Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    8.0),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(20),
                                                          border: Border.all(
                                                              color:
                                                                  Colors.grey),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Flexible(
                                                              child: Text(
                                                                details,
                                                                style:
                                                                    const TextStyle(
                                                                  fontSize: 14,
                                                                  color: Colors
                                                                      .black,
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(width: 4),
                                                            GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  _selectedMedicines
                                                                      .remove(
                                                                          medicine);
                                                                });
                                                              },
                                                              child: const Icon(
                                                                Icons
                                                                    .cancel_outlined,
                                                                color:
                                                                    Colors.red,
                                                                size: 18,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                    : const SizedBox.shrink();
                                              }).toList(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // 🔹 Dropdown Search Results
                                  if (_searchQuery.isNotEmpty)
                                    Positioned(
                                      top: 60,
                                      left: 8,
                                      right: 8,
                                      child: Material(
                                        elevation: 4.0,
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        child: Container(
                                            color: Colors.white,
                                            constraints: BoxConstraints(
                                                maxHeight: 200.h),
                                            child: ListView(
                                              shrinkWrap: true,
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              children: (() {
                                                // Filter
                                                final searchedList = _prescriptions
                                                    .where((medicine) =>
                                                        (medicine.genericName ??
                                                                "")
                                                            .toLowerCase()
                                                            .contains(_searchQuery
                                                                .toLowerCase()))
                                                    .toList();

                                                // Sort: exact match → startsWith → contains → alphabetical
                                                searchedList.sort((a, b) {
                                                  String nameA =
                                                      (a.genericName ?? "")
                                                          .toLowerCase();
                                                  String nameB =
                                                      (b.genericName ?? "")
                                                          .toLowerCase();
                                                  String query = _searchQuery
                                                      .toLowerCase();

                                                  // Exact match priority
                                                  if (nameA == query &&
                                                      nameB != query) return -1;
                                                  if (nameB == query &&
                                                      nameA != query) return 1;

                                                  // startsWith priority
                                                  if (nameA.startsWith(query) &&
                                                      !nameB.startsWith(query))
                                                    return -1;
                                                  if (nameB.startsWith(query) &&
                                                      !nameA.startsWith(query))
                                                    return 1;

                                                  // alphabetical fallback
                                                  return nameA.compareTo(nameB);
                                                });

                                                // Build widgets
                                                return searchedList
                                                    .map((medicine) {
                                                  return ListTile(
                                                    title: Text(
                                                      "${medicine.genericName ?? ""} "
                                                      "(${medicine.drugName ?? ""}) "
                                                      "[${medicine.strength ?? ""} - ${medicine.formulation ?? ""}]",
                                                      style: const TextStyle(
                                                        fontSize: 16.0,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    onTap: () {
                                                      _showMedicineDialog(
                                                          medicine);
                                                      setState(() {
                                                        _searchQuery = "";
                                                      });
                                                    },
                                                  );
                                                }).toList();
                                              })(),
                                            )
/* ListView(
                                            shrinkWrap: true,
                                            physics:
                                                const BouncingScrollPhysics(),
                                            children: _prescriptions
                                                .where((medicine) =>
                                                    (medicine.genericName ?? "")
                                                        .toLowerCase()
                                                        .contains(_searchQuery
                                                            .toLowerCase()))
                                                .map((medicine) => ListTile(
                                                      title: Text(
                                                        "${medicine.genericName ?? ""} "
                                                        "(${medicine.drugName ?? ""}) "
                                                        "[${medicine.strength ?? ""} - ${medicine.formulation ?? ""}]",
                                                        style: const TextStyle(
                                                          fontSize: 16.0,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      onTap: () {
                                                        _showMedicineDialog(
                                                            medicine);
                                                        setState(() {
                                                          _searchQuery = "";
                                                        });
                                                      },
                                                    ))
                                                .toList(),
                                          ),*/
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.doctorsPad,
                                  style: TextStyle(
                                    color: ArgonColors.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                /*SizedBox(width: 16),*/
                              ],
                            ),
                            Container(
                              child: Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localText.recommendations,
                                        style: TextStyle(
                                          color: ArgonColors.primary,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      RecommendationsWidget(
                                          recommendationsList),
                                      SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8.0,
                                        runSpacing: 8.0,
                                        children: recommendationsList
                                            .map((recommendation) {
                                          int index = recommendationsList
                                              .indexOf(recommendation);
                                          return Chip(
                                            backgroundColor:
                                                Colors.grey.shade50,
                                            label: Text(recommendation ?? ''),
                                            deleteIcon: Icon(Icons.close),
                                            shape: RoundedRectangleBorder(
                                              side: BorderSide(
                                                  color: Colors
                                                      .grey), // Black border
                                              borderRadius: BorderRadius.circular(
                                                  8.0), // Optional: Rounded corners
                                            ),
                                            onDeleted: () {
                                              setState(() {
                                                recommendationsList
                                                    .removeAt(index);
                                              });
                                            },
                                          );
                                        }).toList(),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        localText.followUp,
                                        style: TextStyle(
                                          color: ArgonColors.primary,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      GestureDetector(
                                        onTap: () => _selectDate(context),
                                        child: AbsorbPointer(
                                          child: TextField(
                                            controller: followupDateController,
                                            decoration: InputDecoration(
                                              hintText: localText.selectDate,
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8.0),
                                              ),
                                              contentPadding: EdgeInsets.symmetric(
                                                  vertical: 10.0,
                                                  horizontal:
                                                      12.0), // Add padding here
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      TextField(
                                        controller:
                                            followupInstructionController,
                                        maxLines: 4,
                                        decoration: InputDecoration(
                                          hintText: null,
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                              vertical: 10.0,
                                              horizontal:
                                                  12.0), // Add padding here
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.doctorNote,
                                  style: TextStyle(
                                    color: ArgonColors.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                /*SizedBox(width: 16),*/
                              ],
                            ),
                            Container(
                              child: Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: TextField(
                                    controller: doctorNotesController,
                                    maxLines: 4,
                                    decoration: InputDecoration.collapsed(
                                      hintText: null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20.sp),
                            Align(
                              alignment: Alignment.center,
                              child: ElevatedButton(
                                onPressed: _handleSaveDetails,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ArgonColors.primary,
                                  padding: EdgeInsets.symmetric(
                                      vertical: 6.0, horizontal: 20.0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  localText.save,
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 200),
                ],
              ),
            ),
          ),
          /*if(!isKeyboardOpen)*/
          Positioned(
            bottom: 30.0,
            right: 20.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (hideUseAIButton)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => VoiceConsultationScreen(
                                  appointment: appointment,
                                  appointmentData: getAppointmentData,
                                )),
                      );
                    },
                    child: SizedBox(
                      width: 52.sp,
                      height: 52.sp,
                      child: Image.asset(
                        'assets/img/voice_consultation2.png',
                        color: ArgonColors.primary,
                      ),
                    ),
                  ),
                SizedBox(height: 10.0),
                if (hideTakePhotoButton)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ConsultationPhotoScreen(
                                  appointment: appointment,
                                  getAppointmentData: null,
                                )),
                      );
                    },
                    child: SizedBox(
                      width: 52.sp,
                      height: 52.sp,
                      child: Image.asset(
                        'assets/img/photo_consultation2.png',
                        color: ArgonColors.primary,
                        width: 60.sp,
                        height: 60.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
