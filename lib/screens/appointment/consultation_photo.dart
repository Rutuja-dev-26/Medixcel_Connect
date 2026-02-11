import 'dart:convert';
import 'dart:io' as io;
import 'dart:io';
import 'dart:math' as Math;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/ExtractPrescriptionResponse.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Controller/AppointmentController.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointments.dart';
import 'package:outpatient_department/Model/Appointment/UploadAttachment.dart';
import 'package:outpatient_department/Model/Login/VerifyOTPResponse.dart';
import 'package:outpatient_department/Model/clinic/select_clinic_response.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/appointment/consultation_voice.dart';
import 'package:outpatient_department/screens/home/home_today_visit.dart';
import 'package:outpatient_department/screens/patient/patient_history_screen.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import 'package:path/path.dart' as path;
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/TeleConsultPopup.dart';
import '../../widgets/searchbar.dart';
import '../consultation/consultation_manual.dart';
import '../consultation/widgets/header.dart';
import '../consultation/widgets/medical_summary_widget.dart';
import '../home/home.dart';
import 'appointment_screen.dart';
import 'consultation_manual.dart';

class ConsultationPhotoScreen extends StatefulWidget {
  final Appointments appointment;
  final AppointmentData? getAppointmentData;

  ConsultationPhotoScreen(
      {super.key, required this.appointment, required this.getAppointmentData});

  @override
  State<ConsultationPhotoScreen> createState() =>
      _UploadeConsultationScreenState();
}

class _UploadeConsultationScreenState extends State<ConsultationPhotoScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  //var doctorname='', clinicName = '';
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  List<File> _uploadedFiles = []; // To store uploaded files
  final ImagePicker _picker = ImagePicker();
  var uploadprescriptionFlag = false;
  final box = GetStorage();

  List<Map<String, dynamic>> medicines = [];

  void updateState() {
    setState(() {}); // Refresh UI
  }

  AppointmentData? getAppointmentData;

  Future<void> _fetchGetAppointmentData(String appointmentId) async {
    if (await Utils.isConnected()) {
      try {
        Utils.onLoading(context);
        final controller = GetPatientAppointmentsController();
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response =
            await controller.getAppointmentData(appointmentId, token);
        print('GetAppointmentData: ${response?.data}');

        if (response != null && response.statusCode == 200) {
          final result = GetAppointmentData.fromJson(response.data);
          setState(() {
            getAppointmentData = result.sData?.appointmentData!;

            if ((getAppointmentData?.helpers?.vitals != null &&
                getAppointmentData!.helpers!.vitals!.isNotEmpty)) {
              String createddate =
                  getAppointmentData!.helpers!.vitals?.last.createdAt ?? '';
              String cleanedCreatedDate =
                  createddate.contains('01-01-1970 05:30:00')
                      ? createddate.replaceAll('01-01-1970 05:30:00', '').trim()
                      : createddate;
              getAppointmentData!.helpers!.vitals?.last.createdAt =
                  cleanedCreatedDate;
            }
          });
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  bool showABHA = false;

  Future<void> _uploadAndSaveAppointmentData(
      BuildContext context, StateSetter setState, num appointmentId) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;

      Utils.onLoading(context);
      String img64 = '';
      List<Map<String, dynamic>> attachments = [];

      for (var image in _uploadedFiles) {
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
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => HomeScreen(),
              ),
              (route) => false,
            );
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

  Future<void> _showUploadDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text("Upload File"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt, color: ArgonColors.blueApp),
                title: const Text("Camera"),
                onTap: () async {
                  Navigator.pop(context);
                  await _checkCameraPermissionAndPick(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: ArgonColors.green),
                title: const Text("Gallery"),
                onTap: () async {
                  Navigator.pop(context);
                  await _checkGalleryPermissionAndPick(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.file_copy_outlined, color: Colors.red),
                title: const Text("Document"),
                onTap: () async {
                  Navigator.pop(context);
                  await _checkStoragePermissionAndPick(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// 📸 CAMERA
  /// 📸 CAMERA
  Future<void> _checkCameraPermissionAndPick(BuildContext context) async {
    PermissionStatus status = await Permission.camera.status;

    if (status.isGranted) {
      final pickedFile = await _picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        if (uploadprescriptionFlag) {
          _scaffoldKey.currentState?.openEndDrawer();
        }
        setState(() {
          _uploadedFiles.add(File(pickedFile.path));
        });
      }
    } else if (status.isDenied) {
      // Ask once
      final newStatus = await Permission.camera.request();
      if (newStatus.isGranted) {
        final pickedFile = await _picker.pickImage(source: ImageSource.camera);
        if (pickedFile != null) {
          if (uploadprescriptionFlag) {
            _scaffoldKey.currentState?.openEndDrawer();
          }
          setState(() {
            _uploadedFiles.add(File(pickedFile.path));
          });
        }
      } else {
        // Optional: Show an explanation dialog
        _showPermissionInfoDialog(context,
            "Camera access is required to take photos. Please go to app settings to enable permission.");
      }
    } else if (status.isPermanentlyDenied) {
      _showPermissionInfoDialog(context,
          "Camera access is required to take photos. Please go to app settings to enable permission.");
    }
  }

  /// 🖼️ GALLERY
  Future<void> _checkGalleryPermissionAndPick(BuildContext context) async {
    PermissionStatus status;

    if (Platform.isAndroid) {
      // Android 13 (API 33) and above use READ_MEDIA_IMAGES
      if (await DeviceInfoPlugin()
          .androidInfo
          .then((info) => info.version.sdkInt >= 33)) {
        // status = await Permission.photos.status;
        Permission permission = await Permission.storage.isGranted
            ? Permission.storage
            : Permission.photos;

        status = await permission.status;
      } else {
        // Below Android 13 uses storage permission
        status = await Permission.storage.status;
      }
    } else {
      // iOS uses photos permission
      status = await Permission.photos.status;
    }

    if (status.isGranted) {
      await _pickImageFromGallery();
    } else if (status.isDenied) {
      final newStatus = await (Platform.isAndroid
          ? (await DeviceInfoPlugin()
                  .androidInfo
                  .then((info) => info.version.sdkInt >= 33)
              ? Permission.photos.request()
              : Permission.storage.request())
          : Permission.photos.request());

      if (newStatus.isGranted) {
        await _pickImageFromGallery();
      } else {
        _showPermissionInfoDialog(
          context,
          "Gallery access is required to pick images. Please go to app settings to enable permission.",
        );
      }
    } else if (status.isPermanentlyDenied) {
      _showPermissionInfoDialog(
        context,
        "Gallery access is required to pick images. Please go to app settings to enable permission.",
      );
    }
  }

  /// 📄 DOCUMENT
  Future<void> _checkStoragePermissionAndPick(BuildContext context) async {
    if (Platform.isAndroid && await _isAndroid13OrAbove()) {
      // No storage permission needed on Android 13+
      await _pickPdf();
      return;
    }

    PermissionStatus status = await Permission.storage.status;

    if (status.isGranted) {
      await _pickPdf();
    } else if (status.isDenied) {
      final newStatus = await Permission.storage.request();
      if (newStatus.isGranted) {
        await _pickPdf();
      } else {
        _showPermissionInfoDialog(context,
            "Storage access is required to upload documents. Please go to app settings to enable permission.");
      }
    } else if (status.isPermanentlyDenied) {
      _showPermissionInfoDialog(context,
          "Storage access is required to upload documents. Please go to app settings to enable permission.");
    }
  }

  /// 🪟 Optional helper
  void _showPermissionInfoDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Permission Required"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (uploadprescriptionFlag) {
        _scaffoldKey.currentState?.openEndDrawer();
      }
      setState(() {
        _uploadedFiles.add(File(pickedFile.path));
      });
    }
  }

  Future<bool> _isAndroid13OrAbove() async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    return androidInfo.version.sdkInt >= 33;
  }

  Future<void> _pickPdf() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      if (uploadprescriptionFlag) {
        _scaffoldKey.currentState?.openEndDrawer();
      }
      setState(() {
        _uploadedFiles.add(File(result.files.single.path!));
      });
    }
  }

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  bool hideUseAIButton = true;
  bool hideWriteNotesButton = true;

  void resetButtonVisibility() {
    box.write('hideUseAIButton', false);
    box.write('hideWriteNotesButton', false);
    setState(() {
      hideUseAIButton = false;
      hideWriteNotesButton = false;
    });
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

  Future<void> setData() async {
    try {
      List<Attachments> attachments =
          widget.getAppointmentData!.helpers!.attachments!;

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
      _uploadedFiles = await base64ListToFiles(base64List, fileNameList);

      setState(() {
        _uploadedFiles;
      });

      print("📁 Uploaded files count: ${_uploadedFiles.length}");
    } catch (e) {}
  }

  @override
  void initState() {
    VerifyOtpResponse? verifyOtpResponse;
    if (widget.getAppointmentData != null &&
        widget.getAppointmentData!.helpers?.attachments?.isNotEmpty == true) {
      setData();
    }

    var loginresponse = box.read(Constant.loginResponse);
    var selectedClinic = box.read(Constant.selectedClinic);

    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
    var swipedOptions = box.read('swipedOptions')?.cast<String>() ?? [];
    for (var option in swipedOptions) {
      if (option == 'Take Photo') {
        //hideTakePhotoButton = false;
      } else if (option == 'Use AI') {
        hideUseAIButton = false;
      } else if (option == 'Write Clinical Notes') {
        hideWriteNotesButton = false;
      }
    }
    /*hideUseAIButton = box.read('hideUseAIButton') ?? false;
    hideWriteNotesButton = box.read('hideWriteNotesButton') ?? false;*/

    super.initState();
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

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    num appointmentId = widget.appointment.appointmentId ?? 0;
    final appointment = widget.appointment;
    return Scaffold(
      drawerEnableOpenDragGesture: false,
      backgroundColor: ArgonColors.white,
      key: _scaffoldKey,
      endDrawer: _uploadedFiles.isNotEmpty
          ? PrescriptionDrawer(
              imageFile: _uploadedFiles.last,
              onAddMedicine: (newMed,extractedMedResp) {
                _scaffoldKey.currentState?.closeEndDrawer();
                setState(() {
                  medicines = newMed;
                });
              },
            )
          : Container(),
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
          SingleChildScrollView(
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
                        _searchPatientController.text = appointment?.name ?? '';
                      });
                    },
                    onCloseButtonClick: (bool? value) {
                      setState(() {
                        searchFlag = value!;
                      });
                    },
                  ),

                // Patient Details Section
                Padding(
                  padding: const EdgeInsets.only(left: 10, right: 10),
                  child: HeaderWidget(
                      appointment: widget.appointment,
                      showConsultationOption: true,
                      consultationtype: 2,
                      appointmentData: widget.getAppointmentData),
                ),
                /*Container(
              color: Colors.white30,
              padding: const EdgeInsets.only(
                  left: 12.0, top: 12.0, bottom: 4.0, right: 12.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PatientHistoryScreen(
                                    appointment: appointment)),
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
                            SizedBox(width: 10),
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
                          if (appointment.teleconsultationTypeId == 1)
                            GestureDetector(
                              onTap: () async {
                                await _fetchGetAppointmentData(
                                    appointment.appointmentId.toString());

                                if (getAppointmentData != null) {
                                  */
                /*showDialog(
                                                                          context: context,
                                                                          builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!,),
                                                                        );*/ /*
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TeleConsultPage(
                                          appointmentData: getAppointmentData!),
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
            ),*/
                // Medical Summary Section

                /* MedicalSummaryWidget(
                  appointment: widget.appointment,
                  showConsultationOption: true,
                  consultationtype: 2,
                  appointmentData: widget.getAppointmentData),*/
                /*Container(
              color: Colors.white70,
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                    ],
                  ),
                  if (isSummaryExpanded)
                    Text(
                      localText.visitedSummaryText,
                      style: TextStyle(fontSize: 16.0, color: Colors.grey[800]),
                    ),
                ],
              ),
            ),*/
                SizedBox(height: 10.sp),
                Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: uploadRow()),

                // 🔥 CALL FILE GRID HERE
                Padding(
                  padding: const EdgeInsets.fromLTRB(5, 10, 5, 0),
                  child: FileGridPreview(
                    files: _uploadedFiles,
                    onDelete: (file) {
                      _uploadedFiles.remove(file);
                      setState(() {});
                    },
                  ),
                ),

                if (medicines.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      /* borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3)),
                ],*/
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 10.0),
                          child: Text(
                            "Medicines :",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: ArgonColors.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        Column(
                          children: medicines.asMap().entries.map((entry) {
                            final index = entry.key;
                            final m = entry.value;

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  )
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  /// --- Medicine Icon ---
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.medication,
                                      color: ArgonColors.primary,
                                      size: 18,
                                    ),
                                  ),
                                  SizedBox(width: 12),

                                  /// --- Name & Details ---
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m["name"] ?? "",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  /// --- Remove button ---
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        medicines
                                            .removeAt(index); // 🔥 update UI
                                      });
                                    },
                                    child: Icon(
                                      Icons.remove_circle,
                                      color: Colors.red,
                                      size: 18,
                                    ),
                                  ),
                                ],
                              ),
                            );

                            /*Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  m["name"] ?? "",
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    medicines.removeAt(index);
                                  });
                                },
                                child: const Icon(Icons.remove_circle,
                                    color: Colors.red, size: 15),
                              ),
                            ],
                          ),
                        );*/
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                // Uploaded Files Section
                // Check if there are uploaded files
                /* if (_uploadedFiles.isNotEmpty)
              Container(
                height: 250.sp,
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: GridView.builder(
                  shrinkWrap: true,
                  //physics: NeverScrollableScrollPhysics(),
                  itemCount: _uploadedFiles.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8.0,
                    mainAxisSpacing: 8.0,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    var file = _uploadedFiles[index];
                    final fileSizeInBytes = file.lengthSync();
                    String fileSizeLabel;

                    if (fileSizeInBytes >= 1024 * 1024) {
                      final sizeInMb = (fileSizeInBytes / (1024 * 1024)).toStringAsFixed(2);
                      fileSizeLabel = "$sizeInMb MB";
                    } else {
                      final sizeInKb = (fileSizeInBytes / 1024).toStringAsFixed(1);
                      fileSizeLabel = "$sizeInKb KB";
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // If it's not a PDF, show image in a dialog
                            if (!file.path.endsWith(".pdf")) {
                              showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                  backgroundColor: Colors.black.withOpacity(0.7),
                                  child: Stack(
                                    children: [
                                      InteractiveViewer(
                                        panEnabled: true,
                                        boundaryMargin: EdgeInsets.all(20),
                                        minScale: 0.5,
                                        maxScale: 3,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: Image.file(file, fit: BoxFit.contain),
                                        ),
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: IconButton(
                                          icon: Icon(Icons.cancel, color: Colors.redAccent, size: 20),
                                          onPressed: () {
                                            Navigator.of(context).pop(); // Close Dialog
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              // PDF file dialog
                              showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                  backgroundColor: Colors.white,
                                  child: Stack(
                                    children: [
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.9,
                                        height: MediaQuery.of(context).size.height * 0.8,
                                        child: PDFView(
                                          filePath: file.path,
                                          autoSpacing: false,
                                          pageFling: false,
                                          pageSnap: false,
                                          onPageChanged: (int? currentPage, int? totalPages) {
                                            print("Page $currentPage of $totalPages");
                                          },
                                        ),
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: IconButton(
                                          icon: Icon(Icons.cancel, color: Colors.redAccent, size: 20),
                                          onPressed: () {
                                            Navigator.of(context).pop(); // Close Dialog
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                          },
                          child: Container(
                            height: 90.sp, // adjust height for image/PDF thumbnail
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey),
                              image: file.path.endsWith(".pdf")
                                  ? null
                                  : DecorationImage(
                                  image: FileImage(file), fit: BoxFit.cover),
                            ),
                            child: Stack(
                              children: [
                                // PDF icon if file is PDF
                                if (file.path.endsWith(".pdf"))
                                  Center(
                                    child: Icon(
                                      Icons.picture_as_pdf,
                                      color: Colors.red,
                                      size: 42,
                                    ),
                                  ),
                                // Cancel icon to remove uploaded file
                                Positioned(
                                  right: -11,
                                  top: -11,
                                  child: IconButton(
                                    icon: Icon(Icons.cancel, color: Colors.redAccent, size: 20),
                                    onPressed: () {
                                      setState(() {
                                        _uploadedFiles.remove(file);
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            fileSizeLabel,
                            style: const TextStyle(fontSize: 10, color: Colors.black),
                          ),
                        ),


                      ],
                    );
                  },
                ),
              )
            else
              SizedBox(height: 40.sp), // Add height when no files are uploaded
*/
                // GestureDetector(
                //   onTap: () {
                //     // _showUploadDialog(context);
                //   },
                //   // onTap: _showUploadDialog,
                //   child: Column(
                //     children: [
                //       /*  Image.asset(
                //         'assets/img/photo_consultation.png',
                //         width: 250.sp,
                //         height: 250.sp,
                //         color: ArgonColors.blueApp,
                //       ),*/
                //       // Text("Click to take photo",
                //       //   style: TextStyle(
                //       //     fontWeight: FontWeight.bold,
                //       //     fontSize: 10.0,
                //       //     color: ArgonColors.primary),),
                //       if (_uploadedFiles.isNotEmpty)
                //         Padding(
                //           padding: const EdgeInsets.all(19.0),
                //           child: ElevatedButton(
                //             onPressed: () {
                //               _uploadAndSaveAppointmentData(
                //                   context, setState, appointmentId);
                //             },
                //             style: ElevatedButton.styleFrom(
                //               backgroundColor: ArgonColors.primary,
                //               padding: EdgeInsets.symmetric(
                //                   vertical: 6.0, horizontal: 20.0),
                //               shape: RoundedRectangleBorder(
                //                   borderRadius: BorderRadius.circular(10)),
                //             ),
                //             child: Text(
                //               localText.save,
                //               style: TextStyle(
                //                   color: Colors.white,
                //                   fontSize: 16.0,
                //                   fontWeight: FontWeight.bold),
                //             ),
                //           ),
                //         ),
                //     ],
                //   ),
                // ),
              ],
            ),
          ),

          /* Positioned(
          top: 10,
          right: 5,
          child: MedicalSummaryWidget(
            appointment: widget.appointment,
            showConsultationOption: true,
            consultationtype: 2,
            appointmentData: widget.getAppointmentData),
        ),*/
        ],
      ),

      /*floatingActionButton: Container(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (hideUseAIButton)
              SizedBox(
                width: 52.sp,
                height: 52.sp,
                child: FloatingActionButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            VoiceConsultationScreen(appointment: appointment),
                      ),
                    );
                  },
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  child: Image.asset(
                    'assets/img/voice_consultation2.png',
                    color: ArgonColors.primary,
                  ),
                ),
              ),
            if (hideWriteNotesButton)
              SizedBox(
                width: 52.sp,
                height: 52.sp,
                child: FloatingActionButton(
                  onPressed: () {
                    */ /*Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ConsultationManualPage(
                          appointment: appointment,
                        ),
                      ),
                    );*/ /*

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ConsultationManualPage(
                            appointment: appointment,
                            getAppointmentData: getAppointmentData,
                          ),
                        ));
                    */ /* Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ManualConsultationScreen(
                          appointment: appointment,
                          tokenResponse: null,
                          analysedTime: "",
                          audioLength: "",
                        ),
                      ),
                    );*/ /*
                  },
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  child: Image.asset(
                    'assets/img/manual_consultation.png',
                    color: ArgonColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),*/
      bottomNavigationBar: _uploadedFiles.isNotEmpty
          ? Container(
              padding: EdgeInsets.all(12),
              color: Colors.white,
              child: SafeArea(
                child: SizedBox(
                  width: 150,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      num appointmentId = widget.appointment.appointmentId ?? 0;
                      _uploadAndSaveAppointmentData(
                          context, setState, appointmentId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ArgonColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Save Consultation",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : SizedBox.shrink(),
    );
  }

  Widget uploadRow() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: uploadOptionSoftAccent(
                title: "Upload Attachment",
                // icon: Icons.upload_file,
                //  color: Colors.blue,
                onTap: () {
                  uploadprescriptionFlag = false;
                  _showUploadDialog(context);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: uploadOptionSoftAccent(
                title: "Upload Prescription",
                //icon: Icons.receipt_long,
                //  color: Colors.green,
                onTap: () {
                  uploadprescriptionFlag = true;
                  _showUploadDialog(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget uploadOptionSoftAccent({
    required String title,
    required VoidCallback onTap,
  }) {
    const primary = Color(0xFF4A90E2);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 64,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FBFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primary.withOpacity(0.28),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center, // 🔑 FIX
          children: [
            /// Accent strip
            Container(
              width: 7,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    primary,
                    primary.withOpacity(0.7),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),

            const SizedBox(width: 14),

            /// Icon container (FIXED)
            SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Image.asset(
                  'assets/img/photo_consultation2.png',
                  width: 22, // 👈 fixed size (not sp)
                  height: 22,
                  fit: BoxFit.contain,
                  color: ArgonColors.blueApp,
                ),
              ),
            ),

            const SizedBox(width: 14),

            /// Title (centered automatically)
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft, // keeps text aligned
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.8,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget uploadBox({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 75,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.04),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // PROPERLY ALIGNED ICON
            Container(
              padding: const EdgeInsets.all(10),
              /* decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),*/
              child: Image.asset(
                'assets/img/photo_consultation2.png',
                width: 30.sp,
                height: 30.sp,
                color: ArgonColors.blueApp,
              ),
            ),
            SizedBox(
              width: 10,
            ),
            // PROPERLY ALIGNED TEXT
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  //height: 1.3, // proper vertical alignment
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FileGridPreview extends StatefulWidget {
  final List<File> files;
  final Function(File) onDelete;

  const FileGridPreview({
    required this.files,
    required this.onDelete,
    super.key,
  });

  @override
  State<FileGridPreview> createState() => _FileGridPreviewState();
}

class _FileGridPreviewState extends State<FileGridPreview> {
  @override
  Widget build(BuildContext context) {
    final files = widget.files;
    if (files.isEmpty) return const SizedBox();

    const double cardSpacing = 8;
    double screenWidth = MediaQuery.of(context).size.width;

    double cardSize = (screenWidth - (cardSpacing * 4)) / 3;

    // 1 file -> centered
    if (files.length == 1) {
      return Center(child: _item(files[0], 0, cardSize));
    }

    // 2 files -> centered
    if (files.length == 2) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _item(files[0], 0, cardSize),
          SizedBox(width: cardSpacing),
          _item(files[1], 1, cardSize),
        ],
      );
    }

    // ⭐⭐⭐ NEW — FIXED 3→6 LOGIC WITH EXACT GRID ALIGNMENT ⭐⭐⭐
    if (files.length <= 6) {
      List<File> firstRow = files.take(3).toList();
      List<File> secondRow = [];

      for (int i = 3; i < files.length; i++) {
        secondRow.add(files[i]);
      }

      return Column(
        children: [
          _rowWithExactColumns(firstRow, cardSize, cardSpacing),
          if (secondRow.isNotEmpty) SizedBox(height: cardSpacing),
          if (secondRow.isNotEmpty)
            _rowWithExactColumns(secondRow, cardSize, cardSpacing),
        ],
      );
    }

    // >6 → scrollable zig-zag blocks
    return _buildScrollableBlocks(files, cardSize, cardSpacing);
  }

  // -----------------------------
  // Scrollable blocks (>6)
  // -----------------------------
  Widget _buildScrollableBlocks(
      List<File> files, double cardSize, double spacing) {
    final int blocks = (files.length / 6).ceil();

    return SizedBox(
      height: cardSize * 2 + spacing,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: blocks,
        padding: EdgeInsets.symmetric(horizontal: spacing),
        itemBuilder: (context, blockIndex) {
          final int start = blockIndex * 6;
          final int end = (start + 6 < files.length) ? start + 6 : files.length;
          final List<File> block = files.sublist(start, end);

          final List<File> row1 = [];
          final List<File> row2 = [];

          if (blockIndex == 0) {
            // normal placement
            for (int i = 0; i < block.length; i++) {
              if (i < 3)
                row1.add(block[i]);
              else
                row2.add(block[i]);
            }
          } else {
            // alternating zigzag
            for (int j = 0; j < block.length; j++) {
              if (j % 2 == 0)
                row1.add(block[j]);
              else
                row2.add(block[j]);
            }
          }

          return Padding(
            padding: EdgeInsets.only(right: spacing),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _rowWithCentering(row1, cardSize, spacing),
                SizedBox(height: spacing),
                _rowWithCentering(row2, cardSize, spacing),
              ],
            ),
          );
        },
      ),
    );
  }

  // -----------------------------
  // ⭐ EXACT COLUMN ALIGNMENT WIDGET ⭐
  // -----------------------------
  Widget _rowWithExactColumns(List<File> row, double cardSize, double spacing) {
    List<Widget> children = [];

    for (int i = 0; i < 3; i++) {
      if (i < row.length) {
        children.add(
          _item(row[i], _globalIndexForFile(row[i]), cardSize),
        );
      } else {
        children.add(
          SizedBox(width: cardSize, height: cardSize),
        );
      }

      if (i < 2) children.add(SizedBox(width: spacing));
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  // -----------------------------
  // Center row if needed
  // -----------------------------
  Widget _rowWithCentering(List<File> items, double cardSize, double spacing) {
    final widgets = items
        .asMap()
        .entries
        .map((e) => _item(e.value, _globalIndexForFile(e.value), cardSize))
        .toList();

    if (widgets.length < 3) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _addSpacing(widgets, spacing),
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: _addSpacing(widgets, spacing),
      );
    }
  }

  List<Widget> _addSpacing(List<Widget> widgets, double spacing) {
    final out = <Widget>[];
    for (int i = 0; i < widgets.length; i++) {
      out.add(widgets[i]);
      if (i != widgets.length - 1) out.add(SizedBox(width: spacing));
    }
    return out;
  }

  int _globalIndexForFile(File f) {
    final idx = widget.files.indexOf(f);
    return idx >= 0 ? idx : 0;
  }

  // -----------------------------
  // File Size Helper
  // -----------------------------
  String _getFileSize(File file) {
    try {
      final int bytes = file.lengthSync();
      if (bytes <= 0) return "0 B";
      const suffixes = ["B", "KB", "MB", "GB"];
      int i = (bytes == 0) ? 0 : ((Math.log(bytes) / Math.log(1024)).floor());
      double size = bytes / Math.pow(1024, i);
      return "${size.toStringAsFixed(size < 10 ? 1 : 0)} ${suffixes[i]}";
    } catch (e) {
      return "";
    }
  }

  // -----------------------------
  // Item UI
  // -----------------------------
  Widget _item(File file, int index, double size) {
    final String fileSize = _getFileSize(file);

    return Container(
      width: size,
      height: size,
      decoration: _cardStyle(),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => _openViewer(file),
              child: file.path.toLowerCase().endsWith(".pdf")
                  ? Container(
                      color: Colors.grey.shade200,
                      child: AbsorbPointer(
                        absorbing: true,
                        child: PDFView(
                          filePath: file.path,
                          autoSpacing: false,
                          pageFling: false,
                          pageSnap: false,
                          enableSwipe: false,
                          swipeHorizontal: false,
                          onPageChanged: (int? currentPage, int? totalPages) {
                            print("Page $currentPage of $totalPages");
                          },
                        ),
                      ),
                    )
                  : Image.file(
                      file,
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                    ),
            ),
          ),

          // #number badge
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.lightBlue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Text(
                "#${index + 1}",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
          ),

          // delete button
          Positioned(
            top: 6,
            right: 6,
            child: InkWell(
              onTap: () => widget.onDelete(file),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(1, 1))
                  ],
                ),
                child: const Icon(Icons.delete_outline,
                    size: 16, color: Colors.red),
              ),
            ),
          ),

          // file size bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: Text(
                fileSize,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardStyle() {
    return BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2)),
        BoxShadow(color: Colors.white, blurRadius: 4, offset: Offset(-2, -2)),
      ],
    );
  }

  /* void _openViewer(File file) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: file.path.toLowerCase().endsWith(".pdf")
                ? const Center(
                child:
                Icon(Icons.picture_as_pdf, size: 120, color: Colors.red))
                : Image.file(file, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }*/

  void _openViewer(File file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: file.path.endsWith(".pdf")
                      ? PDFView(
                          filePath: file.path,
                          autoSpacing: false,
                          pageFling: false,
                          pageSnap: false,
                          onPageChanged: (int? currentPage, int? totalPages) {
                            print("Page $currentPage of $totalPages");
                          },
                        )
                      : Image.file(file, fit: BoxFit.contain),
                ),
              ),

              // Gradient top bar
              Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),

              // Close icon
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class PrescriptionDrawer extends StatefulWidget {
  final Function(List<Map<String, dynamic>>,ExtractPrescriptionResponse) onAddMedicine;
  final File imageFile;


  const PrescriptionDrawer({
    Key? key,
    required this.imageFile,
    required this.onAddMedicine,
  }) : super(key: key);

  @override
  State<PrescriptionDrawer> createState() => _PrescriptionDrawerState();
}

class _PrescriptionDrawerState extends State<PrescriptionDrawer>
    with TickerProviderStateMixin {
  bool isProcessing = false;
  bool showResult = false;
  ExtractPrescriptionResponse? extractPrescriptionResponse;
  int currentStep = 0;
  List<String> steps = [
    "Extracting text",
    "Detecting medicines",
    "Finalizing results"
  ];

  List<Map<String, dynamic>> medicines = [
    /* {"name": "Paracetamol 650mg", "selected": true},
    {"name": "Azithromycin 500mg", "selected": true},
    {"name": "Vitamin C", "selected": true},*/
  ];

  late AnimationController glowController;

  @override
  void initState() {
    super.initState();

    glowController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Drawer(
        width: MediaQuery.of(context).size.width * 0.88,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 12,
              ),
              _buildHeader(),
              _buildImageSection(),

              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 350),
                  child: showResult
                      ? _buildResultSection()
                      : isProcessing
                          ? _buildInteractiveProcessing()
                          : _buildReadySection(),
                ),
              ),

              _buildBottomButton(), // ALWAYS AT BOTTOM
            ],
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text("Prescription Preview",
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // IMAGE PREVIEW
  Widget _buildImageSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: widget.imageFile.path.toLowerCase().endsWith(".pdf")
              ? Container(
                  height: 210,
                  width: 170,
                  child: AbsorbPointer(
                    absorbing: true,
                    child: PDFView(
                      filePath: widget.imageFile.path,
                      autoSpacing: false,
                      pageFling: false,
                      pageSnap: false,
                      enableSwipe: false,
                      swipeHorizontal: false,
                      onPageChanged: (int? currentPage, int? totalPages) {
                        print("Page $currentPage of $totalPages");
                      },
                    ),
                  ),
                )
              : Image.file(widget.imageFile,
                  height: 210, width: 170, fit: BoxFit.cover),
        ),
      ),
    );
  }

  // READY STATE
  Widget _buildReadySection() {
    return Center(
      child: Text(
        "Click the button below to analyze prescription.",
        style: TextStyle(fontSize: 12, color: Colors.black54),
        textAlign: TextAlign.center,
      ),
    );
  }

  // ⭐ NEW INTERACTIVE AI PROCESSING
  Widget _buildInteractiveProcessing() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Column(
        children: [
          SizedBox(height: 20),

          // SPARKING AI LOADER
          AnimatedBuilder(
            animation: glowController,
            builder: (_, child) {
              return Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(glowController.value),
                      blurRadius: 20,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: CircularProgressIndicator(strokeWidth: 3),
          ),

          SizedBox(height: 20),

          Text("Analyzing prescription...",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),

          SizedBox(height: 20),

          Expanded(
            child: ListView.builder(
              itemCount: currentStep + 1,
              itemBuilder: (context, index) {
                return AnimatedOpacity(
                  opacity: 1,
                  duration: Duration(milliseconds: 1000),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, 0.3),
                      end: Offset(0, 0),
                    ).animate(CurvedAnimation(
                      parent: glowController,
                      curve: Curves.easeOut,
                    )),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle,
                            size: 16,
                            color: index == currentStep
                                ? Colors.blue
                                : ArgonColors.green),
                        SizedBox(width: 10),
                        Text(steps[index],
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // OCR RESULT SECTION
  Widget _buildResultSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          Text(
            "Extracted Medicines",
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: ArgonColors.black,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: medicines.isNotEmpty
                ? ListView.builder(
                    itemCount: medicines.length,
                    itemBuilder: (context, index) {
                      bool selected = medicines[index]["selected"];

                      return AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        margin: EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: selected
                                ? [Color(0xFFE8F2FF), Colors.white]
                                : [Colors.white, Colors.white],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? Color(0xFF3A8DFF)
                                : Colors.grey.shade300,
                            width: selected ? 1.3 : 1,
                          ),
                          boxShadow: [
                            /*BoxShadow(
                        color: selected
                            ? Color(0x4D3A8DFF)
                            : Colors.black.withOpacity(0.05),
                        blurRadius: selected ? 0 : 0,
                        offset: Offset(0, 4),
                      ),*/
                          ],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            setState(() {
                              medicines[index]["selected"] = !selected;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 12),
                            child: Row(
                              children: [
                                // Custom Checkbox
                                AnimatedContainer(
                                  duration: Duration(milliseconds: 250),
                                  height: 20,
                                  width: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? Color(0xFF3A8DFF)
                                          : Colors.grey.shade500,
                                      width: 1.8,
                                    ),
                                    color: selected
                                        ? Color(0xFFE8F2FF)
                                        : Colors.white,
                                  ),
                                  child: selected
                                      ? Icon(Icons.check,
                                          size: 14, color: Color(0xFF3A8DFF))
                                      : null,
                                ),

                                const SizedBox(width: 14),

                                // Medicine Name
                                Expanded(
                                  child: Text(
                                    medicines[index]["name"],
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1D1F),
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                // Status Tag
                                AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? Color(0xFFE9FAF3)
                                        : Color(0xFFFFECEC),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    selected ? "Selected" : "Ignored",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? Color(0xFF32C684)
                                          : Color(0xFFEA4E4E),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                // Medicine Icon
                                Icon(
                                  Icons.medication,
                                  size: 20,
                                  color: selected
                                      ? Color(0xFF3A8DFF)
                                      : Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : Center(
                    child: Text(
                      "No medicines detected.",
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _processPrescriptionAPI(
      BuildContext context, StateSetter setState) async {
    if (!await Utils.isConnected()) {
      Utils.showToastMessage(Constant.internetConMsg);
      return;
    }

    try {
      final box = GetStorage();

      /// Get token
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;

      /// Create FormData
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          widget.imageFile.path,
          filename: path.basename(widget.imageFile.path),
        ),
      });

      /// API call
      Appointmentcontroller controller = Appointmentcontroller();
      final response = await controller.extractPrescription(formData, token);

      if (response != null && response.statusCode == 200) {
         extractPrescriptionResponse =
            ExtractPrescriptionResponse.fromJson(response.data);

        setState(() {
          medicines = extractPrescriptionResponse!.medications
                  ?.map((med) => {
                        "name": med.name ?? "",
                        "selected": true,
                      })
                  .toList() ??
              [];
        });

        //Utils.showToastMessage("Prescription processed successfully");
      } else {
        // Utils.showToastMessage("Failed to process prescription");
      }
    } catch (e) {
      debugPrint("Prescription error: $e");

      String errorMessage = "Something went wrong";

      if (e is DioException) {
        final response = e.response;

        if (response != null) {
          final data = response.data;

          if (data is Map<String, dynamic>) {
            errorMessage = data['detail'] ??
                data['message'] ??
                data['error'] ??
                errorMessage;
          } else if (data is String) {
            // Sometimes backend sends plain string
            errorMessage = data;
          }
        }
      }

      Utils.showToastMessage(errorMessage);
    }
  }

  // FIXED BOTTOM BUTTON
  Widget _buildBottomButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: ElevatedButton(
        onPressed: isProcessing
            ? null
            : (showResult
            ? () {
          final selectedMedicine =
          medicines.where((m) => m["selected"] == true).toList();

          widget.onAddMedicine(
            selectedMedicine,
            extractPrescriptionResponse!,
          );
        }
            : startProcessing),
        style: ElevatedButton.styleFrom(
          backgroundColor: ArgonColors.primary,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: /*isProcessing
            ? const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : */Text(
          showResult
              ? "Save & Continue"
              : "Process Prescription",
          style: const TextStyle(fontSize: 12, color: Colors.white),
        ),
      ),
    );
  }

  /*Widget _buildBottomButton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      color: Colors.white,
      child: ElevatedButton(
        onPressed: isProcessing
            ? () {}
            : (showResult
                ? () {
                    var selectedMedicine =
                        medicines.where((m) => m["selected"] == true).toList();
                    widget.onAddMedicine(selectedMedicine,extractPrescriptionResponse!);
                  }
                : startProcessing),
        style: ElevatedButton.styleFrom(
          backgroundColor: ArgonColors.primary,
          minimumSize: Size(double.infinity, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(

          showResult ? "Save & Continue" : "Process Prescription",
          style: TextStyle(fontSize: 12, color: Colors.white),
        ),
      ),
    );
  }*/

  // PROCESS AI STEPS ONE BY ONE
  void startProcessing() {
    setState(() {
      medicines = [];
      isProcessing = true;
      currentStep = 0;
    });

    for (int i = 1; i <= steps.length; i++) {
      Future.delayed(Duration(milliseconds: 900 * i), () async {
        if (!mounted) return;
        await _processPrescriptionAPI(context, setState);

        if (medicines.isEmpty) {
          setState(() {
            isProcessing = false;
            showResult = true;
          });
          return;
        }

        setState(() => currentStep = i - 1);

        if (i == steps.length) {
          Future.delayed(Duration(milliseconds: 900), () {
            if (!mounted) return;

            setState(() {
              isProcessing = false;
              showResult = true;
            });
          });
        }
      });
    }
  }
}
