import 'dart:convert';
import 'dart:io';
import 'dart:io' as io;
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/screens/consultationVMP/WritePrescriptionPage.dart';
import 'package:path_provider/path_provider.dart';
import '../../Controller/AppointmentController.dart';
import '../../Controller/consultation_manual_controller.dart';
import '../../Model/Appointment/ExtractPrescriptionResponse.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Appointment/UploadAttachment.dart';
import '../../Model/ConsultationManual/GetPrescriptionsMedicine.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';
import '../appointment/consultation_photo.dart';
import '../home/home.dart';
import 'UploadsPage.dart';
import 'VoiceRxPage.dart';
import 'Widgets/ActionTabs.dart';
import 'Widgets/PatientHeader.dart';
import 'Widgets/PrescriptionActionBar.dart';

class ConsultationMainScreen extends StatefulWidget {
  final Appointments appointment;
  final AppointmentData? appointmentData;
  const ConsultationMainScreen(
      {super.key, required this.appointment, this.appointmentData});

  @override
  State<ConsultationMainScreen> createState() => _ConsultationMainScreenState();
}

class _ConsultationMainScreenState extends State<ConsultationMainScreen>
    with SingleTickerProviderStateMixin {
  int selectedTab = 0;
  bool searchFlag = false;
  bool isABDMEnabled = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  AppointmentData? getAppointmentData;
  List<ExtractPrescriptionResponse>? extractPrescriptionResponse = [];
  List<dynamic> vitalData = [];
  final box = GetStorage();
  final ConsultationManualController _controller =
      ConsultationManualController();
  String _userInputText = '';
  bool isVitalsFilled = false;
  String currentTabName = "";
  List<File> _uploadAttachmentFiles = [];
  List<File> _uploadPrecriptionFiles = [];
  TextEditingController doctorNotesController = TextEditingController();
  TextEditingController complaintsController = TextEditingController();
  TextEditingController diagnosisController = TextEditingController();
  TextEditingController icdController = TextEditingController();
  TextEditingController followupDateController = TextEditingController();
  TextEditingController followupInstructionController = TextEditingController();
  late List<String?> recommendationsList = [];
  List<Prescriptions>? selectedPrescriptionList = [];
  List<Prescriptions>? _prescriptions = [];
  List<Map<String, String>> selectedICDItems = [];
  List<Map<String, dynamic>> medicines = [];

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
          _prescriptions = data!.sData!.prescriptions ?? [];
          // _isLoading = false;
          for (var prescription in _prescriptions!) {
            print("Prescription: ${prescription.toJson()}");
          }
        });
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
    }
  }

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

  late String emrDefault = box.read('selectedOption') ?? "";

  /*late List<Widget> pages = emrDefault == "Use AI"
      ? [
          VoiceRxPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
          WritePrescriptionPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
            meds: _prescriptions ??[],
          ),
          UploadsPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
        ]
      : emrDefault == "Take Photo"
          ? [
              UploadsPage(
                appointment: widget.appointment,
                appointmentData: widget.appointmentData,
              ),
              WritePrescriptionPage(
                appointment: widget.appointment,
                appointmentData: widget.appointmentData,
                meds: _prescriptions ??[],

              ),
              VoiceRxPage(
                appointment: widget.appointment,
                appointmentData: widget.appointmentData,
              ),
            ]
          : [
              WritePrescriptionPage(
                appointment: widget.appointment,
                appointmentData: widget.appointmentData,
                meds: _prescriptions ??[],

              ),
              VoiceRxPage(
                appointment: widget.appointment,
                appointmentData: widget.appointmentData,
              ),
              UploadsPage(
                appointment: widget.appointment,
                appointmentData: widget.appointmentData,
              ),
            ];*/

  List<Widget> _buildPages() {
    if (widget.appointmentData != null &&
        widget.appointmentData?.iIsCompleted == "1") {
      /*if (widget.appointmentData?.consultationType ==
          "Data added through EMR") {
        return [
          VoiceRxPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
          WritePrescriptionPage(
              appointment: widget.appointment,
              appointmentData: widget.appointmentData,
              meds: _prescriptions ?? [],
              isVitalsFilled: isVitalsFilled,
              complaintsController: complaintsController,
              selectedICDItems: selectedICDItems ?? [],
              icdController: icdController,
              diagnosisController: diagnosisController,
              doctorNotesController: doctorNotesController,
              instructionController: followupInstructionController,
              added: recommendationsList ?? [],
              followupDateController: followupDateController,
              selectedPrescriptionList: selectedPrescriptionList),
          UploadsPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
            uploadAttachmentFiles: _uploadAttachmentFiles ?? [],
            uploadPrecriptionFiles: _uploadPrecriptionFiles ?? [],
            medicines: medicines ?? [],
            scaffoldKey: _scaffoldKey,
            extractPrescriptionResponse: extractPrescriptionResponse,
            onPrescriptionAdded: (extractedPrescriptionResponse) {
              setState(() {
                extractPrescriptionResponse = extractedPrescriptionResponse;
              }); // 🔑 rebuild to attach endDrawer

              // 🔑 open drawer AFTER rebuild
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scaffoldKey.currentState?.openEndDrawer();
              });
            },
          ),
        ];
      } else */
      if (widget.appointmentData?.consultationType ==
          "Data added through uploading attachments") {
        return [
          UploadsPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
            uploadAttachmentFiles: _uploadAttachmentFiles ?? [],
            uploadPrecriptionFiles: _uploadPrecriptionFiles ?? [],
            medicines: medicines ?? [],
            scaffoldKey: _scaffoldKey,
            extractPrescriptionResponse: extractPrescriptionResponse,
            onPrescriptionAdded: (extractedPrescriptionResponse) {
              setState(() {
                extractPrescriptionResponse = extractedPrescriptionResponse;
              }); // 🔑 rebuild to attach endDrawer

              // 🔑 open drawer AFTER rebuild
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scaffoldKey.currentState?.openEndDrawer();
              });
            },
          ),
          WritePrescriptionPage(
              appointment: widget.appointment,
              appointmentData: widget.appointmentData,
              meds: _prescriptions ?? [],
              isVitalsFilled: isVitalsFilled,
              complaintsController: complaintsController,
              selectedICDItems: selectedICDItems ?? [],
              icdController: icdController,
              diagnosisController: diagnosisController,
              doctorNotesController: doctorNotesController,
              instructionController: followupInstructionController,
              added: recommendationsList ?? [],
              followupDateController: followupDateController,
              selectedPrescriptionList: selectedPrescriptionList),
          VoiceRxPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
        ];
      } else {
        return [
          WritePrescriptionPage(
              appointment: widget.appointment,
              appointmentData: widget.appointmentData,
              meds: _prescriptions ?? [],
              isVitalsFilled: isVitalsFilled,
              complaintsController: complaintsController,
              selectedICDItems: selectedICDItems ?? [],
              icdController: icdController,
              diagnosisController: diagnosisController,
              doctorNotesController: doctorNotesController,
              instructionController: followupInstructionController,
              added: recommendationsList ?? [],
              followupDateController: followupDateController,
              selectedPrescriptionList: selectedPrescriptionList),
          VoiceRxPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
          UploadsPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
            uploadAttachmentFiles: _uploadAttachmentFiles ?? [],
            uploadPrecriptionFiles: _uploadPrecriptionFiles ?? [],
            medicines: medicines ?? [],
            scaffoldKey: _scaffoldKey,
            extractPrescriptionResponse: extractPrescriptionResponse,
            onPrescriptionAdded: (extractedPrescriptionResponse) {
              setState(() {
                extractPrescriptionResponse = extractedPrescriptionResponse;
              }); // 🔑 rebuild to attach endDrawer

              // 🔑 open drawer AFTER rebuild
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scaffoldKey.currentState?.openEndDrawer();
              });
            },
          ),
        ];
      }
    } else {
      if (emrDefault == "Use AI") {
        return [
          VoiceRxPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
          WritePrescriptionPage(
              appointment: widget.appointment,
              appointmentData: widget.appointmentData,
              meds: _prescriptions ?? [],
              isVitalsFilled: isVitalsFilled,
              complaintsController: complaintsController,
              selectedICDItems: selectedICDItems ?? [],
              icdController: icdController,
              diagnosisController: diagnosisController,
              doctorNotesController: doctorNotesController,
              instructionController: followupInstructionController,
              added: recommendationsList ?? [],
              followupDateController: followupDateController,
              selectedPrescriptionList: selectedPrescriptionList),
          UploadsPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
            uploadAttachmentFiles: _uploadAttachmentFiles ?? [],
            uploadPrecriptionFiles: _uploadPrecriptionFiles ?? [],
            medicines: medicines ?? [],
            scaffoldKey: _scaffoldKey,
            extractPrescriptionResponse: extractPrescriptionResponse,
            onPrescriptionAdded: (extractedPrescriptionResponse) {
              setState(() {
                extractPrescriptionResponse = extractedPrescriptionResponse;
              }); // 🔑 rebuild to attach endDrawer

              // 🔑 open drawer AFTER rebuild
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scaffoldKey.currentState?.openEndDrawer();
              });
            },
          ),
        ];
      } else if (emrDefault == "Take Photo") {
        return [
          UploadsPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
            uploadAttachmentFiles: _uploadAttachmentFiles ?? [],
            uploadPrecriptionFiles: _uploadPrecriptionFiles ?? [],
            medicines: medicines ?? [],
            scaffoldKey: _scaffoldKey,
            extractPrescriptionResponse: extractPrescriptionResponse,
            onPrescriptionAdded: (extractedPrescriptionResponse) {
              setState(() {
                extractPrescriptionResponse = extractedPrescriptionResponse;
              }); // 🔑 rebuild to attach endDrawer

              // 🔑 open drawer AFTER rebuild
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scaffoldKey.currentState?.openEndDrawer();
              });
            },
          ),
          WritePrescriptionPage(
              appointment: widget.appointment,
              appointmentData: widget.appointmentData,
              meds: _prescriptions ?? [],
              isVitalsFilled: isVitalsFilled,
              complaintsController: complaintsController,
              selectedICDItems: selectedICDItems ?? [],
              icdController: icdController,
              diagnosisController: diagnosisController,
              doctorNotesController: doctorNotesController,
              instructionController: followupInstructionController,
              added: recommendationsList ?? [],
              followupDateController: followupDateController,
              selectedPrescriptionList: selectedPrescriptionList),
          VoiceRxPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
        ];
      } else {
        return [
          WritePrescriptionPage(
              appointment: widget.appointment,
              appointmentData: widget.appointmentData,
              meds: _prescriptions ?? [],
              isVitalsFilled: isVitalsFilled,
              complaintsController: complaintsController,
              selectedICDItems: selectedICDItems ?? [],
              icdController: icdController,
              diagnosisController: diagnosisController,
              doctorNotesController: doctorNotesController,
              instructionController: followupInstructionController,
              added: recommendationsList ?? [],
              followupDateController: followupDateController,
              selectedPrescriptionList: selectedPrescriptionList),
          VoiceRxPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
          ),
          UploadsPage(
            appointment: widget.appointment,
            appointmentData: widget.appointmentData,
            uploadAttachmentFiles: _uploadAttachmentFiles ?? [],
            uploadPrecriptionFiles: _uploadPrecriptionFiles ?? [],
            medicines: medicines ?? [],
            scaffoldKey: _scaffoldKey,
            extractPrescriptionResponse: extractPrescriptionResponse,
            onPrescriptionAdded: (extractedPrescriptionResponse) {
              setState(() {
                extractPrescriptionResponse = extractedPrescriptionResponse;
              }); // 🔑 rebuild to attach endDrawer

              // 🔑 open drawer AFTER rebuild
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scaffoldKey.currentState?.openEndDrawer();
              });
            },
          ),
        ];
      }
    }
  }

  late TabController _tabController;
  late List<({String icon, String title})> _tabs;

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    emrDefault = box.read('selectedOption') ?? "";

    print("********** ${widget.appointmentData?.consultationType}");
    if (widget.appointmentData != null &&
        widget.appointmentData?.iIsCompleted == "1") {
      /*if (widget.appointmentData?.consultationType ==
          "Data added through EMR") {
        _tabs = [
          (icon: 'assets/img/mic.png', title: 'Voice RX'),
          (icon: 'assets/img/pencil.png', title: 'Write'),
          (icon: 'assets/img/upload.png', title: 'Upload'),
        ];
      } else*/
      if (widget.appointmentData?.consultationType ==
          "Data added through uploading attachments") {
        _tabs = [
          (icon: 'assets/img/upload.png', title: 'Upload'),
          (icon: 'assets/img/pencil.png', title: 'Write'),
          (icon: 'assets/img/mic.png', title: 'Voice RX'),
        ];
      } else {
        _tabs = [
          (icon: 'assets/img/pencil.png', title: 'Write'),
          (icon: 'assets/img/mic.png', title: 'Voice RX'),
          (icon: 'assets/img/upload.png', title: 'Upload'),
        ];
      }
    } else {
      _tabs = emrDefault == "Use AI"
          ? [
              (icon: 'assets/img/mic.png', title: 'Voice RX'),
              (icon: 'assets/img/pencil.png', title: 'Write'),
              (icon: 'assets/img/upload.png', title: 'Upload'),
            ]
          : emrDefault == "Take Photo"
              ? [
                  (icon: 'assets/img/upload.png', title: 'Upload'),
                  (icon: 'assets/img/pencil.png', title: 'Write'),
                  (icon: 'assets/img/mic.png', title: 'Voice RX'),
                ]
              : [
                  (icon: 'assets/img/pencil.png', title: 'Write'),
                  (icon: 'assets/img/mic.png', title: 'Voice RX'),
                  (icon: 'assets/img/upload.png', title: 'Upload'),
                ];
    }

    _tabController = TabController(length: _tabs.length, vsync: this);

    currentTabName = _tabs.first.title;

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          currentTabName = _tabs[_tabController.index].title;
        });
      }
    });
    fetchPrescriptions("");
    if (widget.appointmentData != null &&
        widget.appointmentData?.iIsCompleted == "1") {
      /*if (widget.appointmentData?.consultationType ==
          "Data added through EMR") {
        currentTabName = "Voice RX";
      } else*/
      if (widget.appointmentData?.consultationType ==
          "Data added through uploading attachments") {
        currentTabName = "Upload";
      } else {
        currentTabName = "Write";
      }
    } else {
      if (emrDefault == "Use AI") {
        currentTabName = "Voice RX";
      } else if (emrDefault == "Take Photo") {
        currentTabName = "Upload";
      } else {
        currentTabName = "Write";
      }
    }

    if (/*widget.appointment.isServiceCompleted == 1 &&*/
        widget.appointmentData != null) {
      getAppointmentData = widget.appointmentData;
      setData();
    }

    if (widget.appointmentData != null &&
        widget.appointmentData!.helpers?.attachments?.isNotEmpty == true) {
      setUploadData();
    }

    if (vitalData.isEmpty) {
      _fetchVitals();
    }
  }

  Future<void> setUploadData() async {
    try {
      List<Attachments> attachments =
          widget.appointmentData!.helpers!.attachments!;

      // ✅ Initialize the list
      List<String> base64List = [];
      List<String> fileNameList = [];

      // ✅ Extract base64 strings safely
      for (Attachments a in attachments) {
        if (a.base64 != null && a.base64!.isNotEmpty) {
          base64List.add(a.base64!);
          fileNameList.add(a.filename!);
        }
      }

      // ✅ Convert all base64 strings to files
      _uploadAttachmentFiles =
          await base64ListToFiles(base64List, fileNameList);

      setState(() {
        _uploadAttachmentFiles;
      });

      print("📁 Uploaded files count: ${_uploadAttachmentFiles.length}");
    } catch (e) {
      print(e);
    }
  }

  Future<List<File>> base64ListToFiles(
    List<String> base64List,
    List<String> filenames,
  ) async {
    final List<File> files = [];

    try {
      if (base64List.length != filenames.length) {
        throw Exception('❌ base64List and filenames length mismatch');
      }

      final directory = await getTemporaryDirectory();

      for (int i = 0; i < base64List.length; i++) {
        try {
          String base64String = base64List[i];
          String filename = filenames[i].trim();

          // 🔹 Ensure filename has a valid extension
          if (!filename.contains('.')) {
            print(
                '⚠️ No file extension found for "$filename". Defaulting to .bin');
            filename = '$filename.bin';
          }

          // 🔹 Clean up Base64 (remove prefix like data:image/png;base64,)
          if (base64String.contains(',')) {
            base64String = base64String.split(',').last;
          }

          // 🔹 Decode Base64 safely
          late List<int> bytes;
          try {
            bytes = base64Decode(base64String);
          } catch (e) {
            print('⚠️ Invalid base64 at index $i: $e');
            continue;
          }

          final filePath = '${directory.path}/$filename';
          final file = File(filePath);

          await file.writeAsBytes(bytes);
          files.add(file);

          final sizeKB = (bytes.length / 1024).toStringAsFixed(2);
          print('✅ Saved: $filename ($sizeKB KB)');
        } catch (e, stack) {
          print('⚠️ Error processing file at index $i (${filenames[i]}): $e');
          print(stack);
        }
      }
    } catch (e, stack) {
      print('🚨 Failed to convert base64 list to files: $e');
      print(stack);
    }

    return files;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: ArgonDrawer(currentPage: ''),
      key: _scaffoldKey,
      //endDrawerEnableOpenDragGesture: false,
      endDrawer: _uploadPrecriptionFiles.isNotEmpty
          ? PrescriptionDrawer(
              imageFile: _uploadPrecriptionFiles.last,
              onAddMedicine: (newMed, extractedMedResp) {
                _scaffoldKey.currentState?.closeEndDrawer();
                setState(() {
                  extractPrescriptionResponse?.add(extractedMedResp);
                  medicines = newMed;
                });
              },
            )
          : Container(),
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
      backgroundColor: const Color(0xFFF8F9FA),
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
          Padding(
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 0),
            child: PatientHeader(
              vitalData: vitalData ?? [],
              isVitalsFilled: isVitalsFilled,
              appointment: widget.appointment,
              appointmentData: widget.appointmentData,
              showConsultationOption: true,
              consultationtype: 1,
              onVitalChanged: (vitals) {
                setState(() {
                  vitalData = vitals;
                });
              },
            ),
          ),
          /*Container(
              color: Colors.white,
              child: Divider(
                thickness: 0.5,
                color: Color(0xFF999999),
              )),*/

          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8.0),
            child: ActionTabs(
              controller: _tabController,
              tabs: _tabs,
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(), // optional
              children: _buildPages(),
            ),
          ),

          /*ActionTabs(
            selectedIndex: selectedTab,

            //onChanged: (i,tabName) => setState(() => selectedTab = i,),
            onChanged: (index, tabName) {
              setState(() {
                selectedTab = index;
                currentTabName = tabName;
                print("object*******");
                print(currentTabName);
                print(tabName);
              });
            },
          ),*/
          /*SizedBox(
            height: 10,
          ),*/
          //Expanded(child: pages[selectedTab]),
          /*Expanded(
            child: IndexedStack(
              index: selectedTab,
              children: _buildPages(),
            ),
          ),*/
        ],
      ),
      bottomNavigationBar: (currentTabName != "Voice RX")
          ? PrescriptionActionBar(
              onSaveDraft: () {},
              onSaveNext: () {
                if (currentTabName == "Write") {
                  _handleSaveDetails();
                }

                if (currentTabName == "Upload") {
                  if (extractPrescriptionResponse!.isNotEmpty) {
                    // Collect complaints
                    final complaints = extractPrescriptionResponse!
                        .map((e) => e.complaints)
                        .where((c) => c != null && c.trim().isNotEmpty)
                        .map((c) => c!)
                        .join(', ');

                    // Collect diagnosis
                    final diagnosis = extractPrescriptionResponse!
                        .map((e) => e.diagnosis)
                        .where((d) => d != null && d.trim().isNotEmpty)
                        .map((d) => d!)
                        .join(', ');

                    // Collect advice
                    final advice = extractPrescriptionResponse!
                        .map((e) => e.advice)
                        .where((a) => a != null && a.trim().isNotEmpty)
                        .map((a) => a!)
                        .join(', ');

                    for (final response in extractPrescriptionResponse ?? []) {
                      for (final Medications med
                          in response.medications ?? []) {
                        String? drugId = _prescriptions
                            ?.firstWhere((p) => p.drugName == med.name,
                                orElse: () => Prescriptions())
                            .drugId;

                        selectedPrescriptionList!.add(new Prescriptions(
                            drugId: drugId ?? "0",
                            drugName: med.name,
                            dosage: med.dosage,
                            formulation: med.formulation,
                            //quantity:med.quantity,
                            frequency: med.frequency));
                      }
                    }

                    setState(() {
                      complaintsController.text = complaints;
                      diagnosisController.text = diagnosis;
                      followupInstructionController.text = advice;
                      selectedPrescriptionList;
                    });
                  }

                  num appointmentId = widget.appointment.appointmentId ?? 0;
                  bool isPressscriptionAttached =
                      extractPrescriptionResponse!.isNotEmpty ? true : false;
                  _uploadAndSaveAppointmentData(context, setState,
                      appointmentId, isPressscriptionAttached);
                }
                print("object");
              },
            )
          : null,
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
              "drug_name": medicine.drugName,
              "timing": medicine.timing,
              "duration": medicine.duration,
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

  Future<void> _uploadAndSaveAppointmentData(
      BuildContext context,
      StateSetter setState,
      num appointmentId,
      bool isPrescriptionAttached) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;

      Utils.onLoading(context);
      String img64 = '';
      List<Map<String, dynamic>> attachments = [];

      for (var image in _uploadAttachmentFiles) {
        String fileName = path.basename(image.path);

        final bytes = io.File(image.path).readAsBytesSync();
        img64 = base64Encode(bytes);

        Map<String, dynamic> attachmentData = {
          "name": "Attachment report for Photo consultation",
          "filename": fileName,
          "base64": img64,
          "date": DateFormat('yyyy-MM-dd').format(DateTime.now()).toString(),
          "description": "Demo Description"
        };

        attachments.add(attachmentData);
      }

      for (var image in _uploadPrecriptionFiles) {
        String fileName = path.basename(image.path);

        final bytes = io.File(image.path).readAsBytesSync();
        img64 = base64Encode(bytes);

        Map<String, dynamic> attachmentData = {
          "name": "Attachment report for Photo consultation",
          "filename": fileName,
          "base64": img64,
          "date": DateFormat('yyyy-MM-dd').format(DateTime.now()).toString(),
          "description": "Demo Description"
        };

        attachments.add(attachmentData);
      }

      Map<String, dynamic> data = {
        "appointment_id": appointmentId,
        "attachments": attachments,
      };

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);

        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await appointmentcontroller
            .uploadAndSaveAppointmentData(data, token);

        if (response != null) {
          UploadAttachment attachment =
              UploadAttachment.fromJson(response.data);
          print('upload Appointment ${attachment}');

          Utils.showToastMessage('${attachment.sMessage}');

          if (attachment.sCode == 200) {
            setState(() {
              // _uploadedFiles.clear();
              _isLoading = false;
            });

            if (isPrescriptionAttached) {
              try {
                final String appointmentId =
                    widget.appointment.appointmentId?.toString() ?? '';
                var clinicResponse = box.read(Constant.clinicTokenResponse);
                SelectClinicResponse selectClinicResponse =
                    SelectClinicResponse.fromJson(json.decode(clinicResponse));
                String token = selectClinicResponse.sData!.sAuthToken!;
                List<Map<String, String>> icd10Codes =
                    selectedICDItems.map((item) {
                  return {
                    "code": item['code'] ?? '',
                    "description": item['description'] ?? '',
                    "text": "${item['code']}: ${item['description']}",
                  };
                }).toList();

                await saveConsultationDetails(
                  appointmentId,
                  token,
                  _userInputText,
                  vitalData,
                  icd10Codes,
                  selectedPrescriptionList,
                  context,
                );
              } catch (e) {
                print("Error: $e");
              }
            } else {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => HomeScreen(),
                ),
                (route) => false,
              );
            }
            //Navigator.pop(context, 1); // Return 1 to trigger refresh
          }
        } else {
          // Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          Navigator.pop(context, 1); // Return 1 to trigger refresh
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
}
