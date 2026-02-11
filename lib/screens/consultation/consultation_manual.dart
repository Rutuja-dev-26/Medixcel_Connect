import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
//import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/screens/consultation/prescription_screen.dart';
import 'package:outpatient_department/screens/consultation/vitals_screen.dart';
import 'package:outpatient_department/screens/consultation/widgets/complaints_card.dart';
import 'package:outpatient_department/screens/consultation/widgets/diagnosis_card.dart';
import 'package:outpatient_department/screens/consultation/widgets/follow_up_card.dart';
import 'package:outpatient_department/screens/consultation/widgets/header.dart';
import 'package:outpatient_department/screens/consultation/widgets/medical_summary_widget.dart';
import 'package:outpatient_department/screens/consultation/widgets/prescription_card.dart';
import 'package:outpatient_department/screens/consultation/widgets/recommandation_card.dart';

import '../../Controller/consultation_manual_controller.dart';
import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Controller/search_patient_controller.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import '../../Model/ConsultationManual/GetPrescriptionsMedicine.dart'
    show GetPrescriptionsMedicine, Prescriptions;
import '../../Model/clinic/select_clinic_response.dart';
import '../../Model/patient/get_profile_image_resposne.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';
import '../appointment/consultation_photo.dart';
import '../appointment/consultation_voice.dart';
import '../home/home.dart';

class ConsultationManualPage extends StatefulWidget {
  final Appointments appointment;
  AppointmentData? getAppointmentData;

  ConsultationManualPage({
    super.key,
    required this.appointment,
    required this.getAppointmentData,
  });

  @override
  _ConsultationPageState createState() => _ConsultationPageState();
}

class _ConsultationPageState extends State<ConsultationManualPage> {
  bool isSummaryExpanded = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool searchFlag = false;
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatientSearch;
  List<Appointments> filteredPatientData = [];
  TextEditingController _searchMedicineController = TextEditingController();
  List<Prescriptions>? selectedPrescriptionList = [];
  List<Prescriptions>? _prescriptions = [];
  List<Map<String, String>> selectedICDItems = [];
  bool isVitalsFilled = false;
  bool hideUseAIButton = true;
  bool hideTakePhotoButton = true;
  final box = GetStorage();
  AppointmentData? getAppointmentData;
  String _userInputText = '';
  TextEditingController doctorNotesController = TextEditingController();
  TextEditingController complaintsController = TextEditingController();
  TextEditingController diagnosisController = TextEditingController();
  TextEditingController icdController = TextEditingController();
  TextEditingController followupDateController = TextEditingController();
  TextEditingController followupInstructionController = TextEditingController();
  late List<String?> recommendationsList = [];

/*
  Map<String, String> vitals = {
    'Temp': "",
    'HR': "",
    'BMI': "",
    'RR': "",
    'Ht': "",
    'Wt': "",
    'RBS': "",
    'sys': "",
    'dia': "",
  };*/

  // List<Map<String, dynamic>> vitals = [];

  List<dynamic> vitalData = [];

  final ConsultationManualController _controller =
      ConsultationManualController();

  //bool _isLoading = true;

  var vitalClick = false;

  var selectedProfileImage = '';

  Future<void> _fetchVitals() async {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    final String appointmentId =
        widget.appointment.appointmentId?.toString() ?? '';

    if (appointmentId.isEmpty) {
      /*setState(() {
        _isLoading = false;
      });*/
      return;
    }

    try {
      /* setState(() {
        _isLoading = true;
      });*/
      final response = await _controller.getVitals(appointmentId, token);
      if (response != null) {
        print("Response Data: ${response.data}");
        if (response.statusCode == 200) {
          final jsonResponse = response.data;
          if (jsonResponse != null && jsonResponse['sData'] != null) {
            var sData = jsonResponse['sData'];
            if (sData['vital_data'] != null) {
              setState(() {
                vitalData = sData['vital_data'];

                print("e");
              });
            }
            // setState(() {
            //   _isLoading = false;
            // });

            print("Vitals successfully fetched.");
          } else {
            /* setState(() {
              _isLoading = false;
            });*/
          }
        } else {
          /* setState(() {
            _isLoading = false;
          });*/
        }
      } else {
        /* setState(() {
          _isLoading = false;
        });*/
      }
    } catch (e) {
      /* setState(() {
        _isLoading = false;
      });*/
      print("Error during API call: $e");
    }
  }

  Future<void> _getPatientPhoto() async {
    try {
      /*setState(() {
        _isLoading = true;
      });*/
      var clinicResponse = box.read(Constant.clinicTokenResponse);

      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));

      String token = selectClinicResponse.sData!.sAuthToken!;

      SearchPatientController searchPatientController =
          SearchPatientController();
      Response? response = await searchPatientController.getProfileImage(
          token, widget.appointment.patientId ?? '');

      if (response != null && response.statusCode == 200) {
        GetProfileImageResposne getProfileImageResposne =
            GetProfileImageResposne.fromJson(response.data);

        setState(() {
          selectedProfileImage =
              getProfileImageResposne.sData?.profileImage ?? '';
          print('aaa');
        });
      } else {
        print("Failed to fetch patients: ${response?.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
      /*setState(() {
        _isLoading = false;
      });*/
    } finally {
      /*setState(() {
        _isLoading = false;
      });*/
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _getPatientPhoto();

    fetchPrescriptions("");

    if (/*widget.appointment.isServiceCompleted == 1 &&*/
        widget.getAppointmentData != null) {
      getAppointmentData = widget.getAppointmentData;
      setData();
    }

    if (vitalData.isEmpty) {
      _fetchVitals();
    }
  }

  void setData() {
    try {
      if (!mounted) return; // ⛔ Stop if widget removed

      var followDate = getAppointmentData?.helpers?.followup?.date ?? "";
      followupInstructionController.text =
          getAppointmentData?.helpers?.followup?.instruction ?? "";
      followupDateController.text =
          followDate != '01-01-0001' ? followDate : '';

      final diagnosisText =
          getAppointmentData?.helpers?.diagnosis?.provisionalDiagnosis ?? '';

      final uniqueDiagnosisList = diagnosisText
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();

      diagnosisController.text = uniqueDiagnosisList.join(', ');

      doctorNotesController.text =
          getAppointmentData?.helpers?.doctorNotes?.toString() ?? '';

      if (!mounted) return;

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

        /* if (uniqueParts.isNotEmpty) {
          complaintsController.text = uniqueParts[uniqueParts.length - 1];
        }*/
      }

      if (getAppointmentData!.helpers!.recommendations!.isNotEmpty) {
        recommendationsList = getAppointmentData?.helpers?.recommendations
                ?.map((recommendation) => recommendation.serviceName ?? '')
                .toList() ??
            [];
      }

      if (!mounted) return;

      if (getAppointmentData!.helpers!.prescription!.items!.isNotEmpty) {
        for (Items i in getAppointmentData!.helpers!.prescription!.items!) {
          selectedPrescriptionList!.add(Prescriptions(
            drugId: i.drugId,
            drugName: i.genericName,
            strength: i.strength,
            rOA: i.roa,
            formulation: i.formulation,
            dosage: i.dosage,
            frequency: i.frequency,
            days: i.noOfDays,
            instructions: "",
          ));
        }
      }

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
        selectedICDItems = icd10Codes!;
      }

      //if (!mounted) return;

      // vitals
      if (getAppointmentData?.helpers?.vitals != null &&
          getAppointmentData!.helpers!.vitals!.isNotEmpty) {
        final latestVitalSet =
            getLatestVital(getAppointmentData!.helpers!.vitals ?? []);
        List<VitalsData> vitalList = latestVitalSet?.vitals ?? [];

        vitalData = vitalList.map((v) => v.toJson()).toList();

        isVitalsFilled = checkIfAnyVitalFilledFromJson(vitalData);
        print("vital Data");
      }
    } catch (e) {
      print("Errror in setData $e");
    }
  }

  bool checkIfAnyVitalFilledFromJson(List<dynamic> vitalData) {
    for (var item in vitalData) {
      List fields = item["fields"] ?? [];

      for (var f in fields) {
        String value = (f["value"] ?? "").toString().trim();

        if (value.isNotEmpty) {
          return true; // At least one vital is filled
        }
      }
    }
    return false; // All empty
  }

  Vitals? getLatestVital(List<Vitals> vitalsList) {
    if (vitalsList.isEmpty) return null;
    vitalsList.sort((a, b) =>
        int.parse(b.setId ?? '0').compareTo(int.parse(a.setId ?? '0')));
    return vitalsList.first;
  }

  Future<void> fetchPrescriptions(String? keyword) async {
    final input = {"keyword": keyword};
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;

    try {
      // Utils.onLoading(context);

      /* setState(() {
        _isLoading = true;
      });*/
      final response = await _controller.getPrescriptionsMedicine(input, token);

      if (response != null && response.statusCode == 200) {
        final data = GetPrescriptionsMedicine.fromJson(response.data);
        print("Response data: ${response.data}");

        // setState(() {
        _prescriptions = (data.sData?.prescriptions as List<dynamic>?)
                ?.cast<Prescriptions>()
                .toList() ??
            [];

        // _isLoading = false;
        //for (var prescription in _prescriptions!) {
        print("Prescription: prescription.toJson()");
        //}
        //  });
      } else {
        /* setState(() {
          _isLoading = false;
        });*/
      }
    } catch (e) {
      /* setState(() {
        _isLoading = false;
      });*/
      print("Error: $e");
    } finally {
      //  Navigator.pop(context);
    }
  }

  bool isOpen = false;
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: ArgonColors.primary,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ));
    return Scaffold(
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: false,
      endDrawerEnableOpenDragGesture: false,
      endDrawer: SafeArea(
        child: vitalClick
            ? VitalsScreen(
                appointmentId: widget.appointment.appointmentId.toString(),
                apiVitals: vitalData,
                onVitalChanged: (flag) {
                  setState(() => isVitalsFilled = flag);
                },
                onSaveVitals: (value) {
                  setState(() {
                    vitalData = [];
                    vitalData = List<Map<String, dynamic>>.from(value);
                  });

                  _scaffoldKey.currentState?.closeEndDrawer();
                },
              )
            : PrescriptionScreen(
                selectedPrescriptionList: selectedPrescriptionList,
                meds: _prescriptions,
                onAddMedicine: (newMed) {
                  setState(() {
                    if (newMed.isSelected!) {
                      newMed.isSelected = false;
                      int index = selectedPrescriptionList!
                          .indexWhere((med) => med.drugId == newMed.drugId);

                      selectedPrescriptionList![index] = newMed;
                    } else {
                      selectedPrescriptionList!.add(newMed);
                    }
                  });
                  _scaffoldKey.currentState?.closeEndDrawer();
                },
                onRemove: (item) {
                  setState(() => selectedPrescriptionList!.remove(item));
                },
              ), /* PrescriptionScreen(
                selectedPrescriptionList: selectedPrescriptionList ?? [],
                meds: _prescriptions,
                onAddMedicine: (newMed) {
                  setState(() {
                    selectedPrescriptionList!.add(newMed);
                  });
                },
                onRemove: (item) {
                  setState(() => selectedPrescriptionList!.remove(item));
                },
              ),*/ /*BeautifulVitals()*/
      ),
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
          Column(
            children: [
              if (searchFlag)
                SearchAppointmentWidget(
                  searchController: _searchPatientController,
                  filteredAppointments: filteredPatientData,
                  selectedAppointment: selectedPatientSearch,
                  onAppointmentSelected: (Appointments? appointment) {
                    setState(() {
                      selectedPatientSearch = appointment;
                      _searchPatientController.text = appointment?.name ?? '';
                    });
                  },
                  onCloseButtonClick: (bool? value) {
                    setState(() {
                      searchFlag = value!;
                    });
                  },
                ),
              /*Padding(
            padding: const EdgeInsets.only(left: 8),
            child: HeaderWidget(
              name: widget.appointment.name ?? "",//'Amey Kumar Damle',
              mrn: widget.appointment.patientNo ?? "",//'MRN: 025042',
              ageGender: '${widget.appointment.gender}/${widget.appointment.age}',//'M/33',
            ),
          ),*/
              Padding(
                padding: const EdgeInsets.only(left: 10, right: 10),
                child: HeaderWidget(
                    appointment: widget.appointment,
                    showConsultationOption: true,
                    consultationtype: 3,
                    appointmentData: widget.getAppointmentData
                ),
              ),
              /*Padding(
                padding: const EdgeInsets.only(left: 8, right: 30),
                child: HeaderWidget(
                  appointment: widget.appointment,
                ),
              ),*/
              /*MedicalSummaryWidget(
                  appointment: widget.appointment,
                  showConsultationOption: true,
                  consultationtype: 3,
                  appointmentData: widget.getAppointmentData),*/
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      /*WhatsappBubbleMenuHorizontalRTL(
                        mainButtonColor: Colors.blueAccent,
                        mainIconColor: Colors.white,
                        items: [
                          WhatsappBubbleItem(
                            icon: Icons.mic,
                            color: Colors.green,
                            onTap: () => print("Voice tapped"),
                          ),
                          WhatsappBubbleItem(
                            icon: Icons.camera_alt,
                            color: Colors.orange,
                            onTap: () => print("Photo tapped"),
                          ),
                         */ /* WhatsappBubbleItem(
                            icon: Icons.chat,
                            color: Colors.purple,
                            onTap: () => print("Chat tapped"),
                          ),*/ /*
                        ],
                      ),*/
                      /*MedicalSummaryWidget(
                        appointment: widget.appointment, showConsultationOption: true, consultationtype:3, appointmentData:widget.getAppointmentData
                      ),*/
                      /* Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          10, 0, 10, 0), // reduced padding
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Title Row
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    isSummaryExpanded = !isSummaryExpanded;
                                  });
                                },
                                child: Text(
                                  "Medical Summary",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: ArgonColors.black,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  isSummaryExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: ArgonColors.black,
                                ),
                                padding: EdgeInsets.zero,
                                // remove icon button padding
                                constraints: BoxConstraints(),
                                // remove default size
                                onPressed: () {
                                  setState(() {
                                    isSummaryExpanded = !isSummaryExpanded;
                                  });
                                },
                              ),
                            ],
                          ),

                          /// Expanded Content (compact layout)
                          if (isSummaryExpanded)
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 4), // very small spacing
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BulletPoint(
                                      text:
                                          "Visited 15 days ago for hypertension and high cholesterol."),
                                  BulletPoint(
                                      text:
                                          "Complains of headaches and dizziness (6 visits this year)."),
                                  BulletPoint(
                                      text:
                                          "Takes Amlodipine 5 mg and Atorvastatin 20 mg."),
                                  BulletPoint(
                                      text:
                                          "Allergic to penicillin and peanuts."),
                                  BulletPoint(
                                      text:
                                          "Has Type 2 Diabetes for 10 years."),
                                  BulletPoint(
                                      text:
                                          "Smokes 5 cigarettes/day and drinks alcohol occasionally."),
                                  BulletPoint(
                                      text:
                                          "Family history of heart disease and diabetes."),
                                  BulletPoint(
                                      text:
                                          "Recent vitals: BP 150/90, BMI 28."),
                                  BulletPoint(
                                      text:
                                          "Needs dietary changes and smoking cessation for better health."),

                                  SizedBox(height: 4),

                                  /// View full history (compact)
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets
                                          .zero, // remove button padding
                                      minimumSize: Size(0, 0),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () {},
                                    child: Text(
                                      'View Full History',
                                      style: TextStyle(
                                        color: ArgonColors.primary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 4,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),*/
                      ComplaintsCard(
                        isVitalsFilled: isVitalsFilled,
                        complaintsController: complaintsController,
                        scaffoldKey: _scaffoldKey,
                        onVitalButtonClick: (bool) {
                          setState(() {
                            vitalClick = true;
                          });
                          _scaffoldKey.currentState?.openEndDrawer();
                        },
                      ),
                      // SizedBox(height: 12),
                      // VitalsCard(),
                      SizedBox(height: 12),
                      DiagnosisCard(
                        selectedICDItems: selectedICDItems ?? [],
                        icdController: icdController,
                        diagnosisController: diagnosisController,
                        doctorNotesController: doctorNotesController,
                        onSelectedChanged: (list) {
                          setState(() {
                            selectedICDItems = list;
                          });
                          print("Selected ICD list: $list");
                        },
                      ),
                      SizedBox(height: 12),
                      PrescriptionCard(
                        meds: selectedPrescriptionList!,
                        onPrescriptionButtonClick: (bool) {
                          setState(() {
                            for (var item in selectedPrescriptionList!) {
                              item.isSelected = false; // reset all
                            }
                            vitalClick = false;
                          });
                          _scaffoldKey.currentState?.openEndDrawer();
                        },
                        onEditPrescriptionButtonClick:
                            (Prescriptions p1, bool) {
                          setState(() {
                            for (Prescriptions med
                                in selectedPrescriptionList!) {
                              if (med.drugId == p1.drugId) {
                                med.isSelected = true;
                              } else {
                                med.isSelected = false;
                              }
                            }
                            vitalClick = false;
                          });
                          _scaffoldKey.currentState?.openEndDrawer();
                        },
                        onRemove: (item) {
                          setState(
                              () => selectedPrescriptionList!.remove(item));
                        },
                      ),
                      SizedBox(height: 12),
                      RecommandationCard(
                        added: recommendationsList ?? [],
                      ),
                      SizedBox(height: 12),
                      FollowUpCard(
                        followupDateController: followupDateController,
                        followupInstructionController:
                            followupInstructionController,
                      ),
                      SizedBox(height: 0), // spacing for bottom button
                    ],
                  ),
                ),
              ),
            ],
          ),

          /*Positioned(
            top: 10,
            right: 5,
            child: MedicalSummaryWidget(
                appointment: widget.appointment,
                showConsultationOption: true,
                consultationtype: 3,
                appointmentData: widget.getAppointmentData),
          ),*/
          /*Positioned(
            bottom: 20.0,
            right: 20.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                WhatsappBubbleMenu(
                  mainIconColor: Colors.white,
                  mainButtonColor: ArgonColors.primary,
                  items: [
                    WhatsappBubbleItem(
                      icon: Icons.mic,
                      color: Colors.blueAccent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => VoiceConsultationScreen(
                                    appointment: widget.appointment,
                                    appointmentData: getAppointmentData,
                                  )),
                        );
                      },
                    ),
                    WhatsappBubbleItem(
                      icon: Icons.photo_camera,
                      color: Colors.green,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ConsultationPhotoScreen(
                                    appointment: widget.appointment,
                                    getAppointmentData: null,
                                  )),
                        );
                      },
                    ),
                  ],
                )
              ],
            ),
          ),*/
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: ElevatedButton.icon(
            onPressed: _handleSaveDetails,
            icon: Icon(Icons.save),
            label: Text('Save Consultation'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 52),
              backgroundColor: ArgonColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleSaveDetails() async {
    final String appointmentId =
        widget.appointment.appointmentId?.toString() ?? '';
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    List<Map<String, String>> icd10Codes = selectedICDItems.map((item) {
      return {
        "code": item['code'] ?? '',
        "description": item['description'] ?? '',
        "text": "${item['code']}: ${item['description']}",
      };
    }).toList();

    try {
      await saveConsultationDetails(
        appointmentId,
        token,
        _userInputText,
        vitalData,
        icd10Codes,
        selectedPrescriptionList,
        context,
      );

      /*setState(() {
        _isLoading = false; // Stop loader before showing dialog
      });*/
    } catch (e) {
      print("Error: $e");
      /*setState(() {
        _isLoading = false; // Stop loader on error
      });*/
    }
  }

  Future<void> saveConsultationDetails(
    String appointmentId,
    String token,
    String userInputText,
    List<dynamic> vitalData,
    List<Map<String, String>> icd10Codes,
    List<Prescriptions>? selectedMedicines,
    BuildContext context,
  ) async {
    bool isLoding = false;
    try {
      Utils.onLoading(context);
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
            "vitals": vitalData,
          }
        ],
        "prescription": {
          "instruction": _userInputText, // User input text
          "items": selectedPrescriptionList!.map((medicine) {
            return {
              "drug_id":
                  medicine.drugId?.toString() ?? "", // Ensure it's not null
              "strength": medicine.strength ?? "",
              "roa": medicine.rOA ?? "",
              "dosage": medicine.dosage ?? "",
              "frequency": medicine.frequency ?? "",
              "no_of_days": medicine.days ?? "",
              "instruction": medicine.instructions ?? "",
              "start_date": /*medicine['start_date'] ??*/ "",
              "end_date": /* medicine['end_date'] ??*/ "",
              "formulation": medicine.formulation ?? "",
              "quantity": /*medicine['quantity'] ??*/ ""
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
      selectedICDItems.clear();
      selectedPrescriptionList = [];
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
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: ArgonColors.primary, size: 50),
                  SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => HomeScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ArgonColors.primary,
                      padding:
                          EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text("OK", style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class BulletPoint extends StatelessWidget {
  final String text;

  const BulletPoint({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "• ",
            style: TextStyle(fontSize: 15),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
/*SpeedDial buildFabMenu() {
  return SpeedDial(
    icon: Icons.add,
    activeIcon: Icons.close,
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
    overlayOpacity: 0.4,

    spacing: 10,
    spaceBetweenChildren: 12,
    direction: SpeedDialDirection.up, // expands upward

    children: [
      SpeedDialChild(
        child: Icon(Icons.photo_camera, color: Colors.blue),
        backgroundColor: Colors.white,
        label: "Photo Consultation",
        labelStyle: TextStyle(fontSize: 14),
        onTap: () {
          // handle photo
        },
      ),
      SpeedDialChild(
        child: Icon(Icons.mic, color: Colors.blue),
        backgroundColor: Colors.white,
        label: "Voice Consultation",
        labelStyle: TextStyle(fontSize: 14),
        onTap: () {
          // handle voice
        },
      ),
    ],
  );
}*/

class WhatsappBubbleItem {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  WhatsappBubbleItem({
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class WhatsappBubbleMenu extends StatefulWidget {
  final List<WhatsappBubbleItem> items;
  final Color mainButtonColor;
  final Color mainIconColor; // NEW: main icon color

  const WhatsappBubbleMenu({
    Key? key,
    required this.items,
    this.mainButtonColor = Colors.teal,
    this.mainIconColor = Colors.white, // default white
  }) : super(key: key);

  @override
  State<WhatsappBubbleMenu> createState() => _WhatsappBubbleMenuState();
}

class _WhatsappBubbleMenuState extends State<WhatsappBubbleMenu>
    with SingleTickerProviderStateMixin {
  bool isOpen = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );
  }

  void toggle() {
    if (isOpen) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => isOpen = !isOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // MENU ITEMS
        AnimatedBuilder(
          animation: _controller,
          builder: (_, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(widget.items.length, (i) {
                final item = widget.items[i];

                return Transform.translate(
                  offset: Offset(
                    0,
                    (1 - _controller.value) * 20, // slide up animation
                  ),
                  child: Opacity(
                    opacity: _controller.value,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FloatingActionButton.small(
                        heroTag: null,
                        backgroundColor: item.color,
                        onPressed: item.onTap,
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),

        // MAIN SMALL BUTTON
        GestureDetector(
          onTap: toggle,
          child: Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: widget.mainButtonColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black26, blurRadius: 8),
              ],
            ),
            child: Center(
              child: AnimatedIcon(
                icon: AnimatedIcons.menu_close,
                progress: _controller,
                color: widget.mainIconColor, // set main icon color here
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class WhatsappBubbleMenuHorizontalRTL extends StatefulWidget {
  final List<WhatsappBubbleItem> items;
  final Color mainButtonColor;
  final Color mainIconColor;

  const WhatsappBubbleMenuHorizontalRTL({
    Key? key,
    required this.items,
    this.mainButtonColor = Colors.teal,
    this.mainIconColor = Colors.white,
  }) : super(key: key);

  @override
  State<WhatsappBubbleMenuHorizontalRTL> createState() =>
      _WhatsappBubbleMenuHorizontalRTLState();
}

class _WhatsappBubbleMenuHorizontalRTLState
    extends State<WhatsappBubbleMenuHorizontalRTL>
    with SingleTickerProviderStateMixin {
  bool isOpen = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );
  }

  void toggle() {
    if (isOpen) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => isOpen = !isOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // HORIZONTAL MENU ITEMS (appear to the left)
        AnimatedBuilder(
          animation: _controller,
          builder: (_, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(widget.items.length, (i) {
                final item = widget.items[i];

                return Transform.translate(
                  offset: Offset(
                    (1 - _controller.value) * 20, // slide from right
                    0,
                  ),
                  child: Opacity(
                    opacity: _controller.value,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8), // spacing
                      child: buildMenuItem(item, 30),
                    ),
                  ),
                );
              }).reversed.toList(), // reverse to go left from main button
            );
          },
        ),

        // MAIN BUTTON (far right)
        GestureDetector(
          onTap: toggle,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: widget.mainButtonColor,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
            ),
            child: Center(
              child: AnimatedIcon(
                icon: AnimatedIcons.menu_close,
                progress: _controller,
                color: widget.mainIconColor,
                size: 30 * 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildMenuItem(WhatsappBubbleItem item, double size) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: item.color,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: Center(
          child: Icon(
            item.icon,
            size: size * 0.5, // icon scales with button size
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
