import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Controller/PatientController.dart';
import 'package:outpatient_department/Model/clinic/select_clinic_response.dart';
import 'package:outpatient_department/Model/patient/PatientList.dart';
import 'package:outpatient_department/constants/utils.dart';
import 'package:outpatient_department/screens/patient/add_patient_screen.dart';
import 'package:outpatient_department/screens/patient/patient_details.dart';
import 'package:outpatient_department/screens/patient/patient_history_screen.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/patient/AddPatientResponse.dart';
import '../../Model/patient/search_patient.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/navbar.dart';
import '../../widgets/searchbar.dart';
import 'package:path/path.dart' as path;
import 'dart:io' as io;

class PatientlistScreen extends StatefulWidget {
  const PatientlistScreen({super.key});

  @override
  State<PatientlistScreen> createState() => _PatientlistScreenState();
}

class _PatientlistScreenState extends State<PatientlistScreen> {
  List<Patient> filteredPatients = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  final _formKey = GlobalKey<FormState>();
  File? _profilePhoto;
  TextEditingController patientNameController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController guardianNameController = TextEditingController();
  bool isGuardian = false;
  bool _isGuardianPresent = false; // Initial state of the checkbox

  void _toggleGuardianPresence(bool? value) {
    setState(() {
      _isGuardianPresent = value ?? false;
    });
  }

  List gender = ["Male", "Female", "Other"];

  String? select;
  Future<void> _showImagePickerDialog(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final parentContext = context; // ✅ store safe parent context

    showModalBottomSheet(
      context: parentContext,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera',style: TextStyle(fontSize: 12)),
                onTap: () async {
                  Navigator.pop(context);

                  PermissionStatus status = await Permission.camera.status;
                  if (!status.isGranted) {
                    status = await Permission.camera.request();
                  }

                  // 🕐 Add small delay to prevent instant dialog popup
                  await Future.delayed(const Duration(milliseconds: 200));

                  if (status.isPermanentlyDenied || status.isDenied) {
                    // ✅ Only show settings dialog if user reopens picker again
                    if (mounted) {
                      showDialog(
                        context: parentContext,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Permission Required", style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: ArgonColors.black)),
                          content: const Text(
                            "Camera permission is permanently denied. Please grant permission from settings to take pictures.",style: TextStyle(fontSize: 12),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancel",style: TextStyle(fontSize: 12)),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await openAppSettings();
                              },
                              child: const Text("Open Settings",style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      );
                    }
                    return;
                  }

                  /*if (status.isDenied) {
                    if (mounted) {
                      ScaffoldMessenger.of(parentContext).showSnackBar(
                        const SnackBar(
                          content: Text("Camera access denied."),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                    return;
                  }*/

                  final XFile? image =
                      await picker.pickImage(source: ImageSource.camera);
                  if (image != null && mounted) {
                    setState(() {
                      _profilePhoto = File(image.path);
                    });
                    print("Picked image from camera: ${image.path}");
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery',style: TextStyle(fontSize: 12)),
                onTap: () async {
                  Navigator.pop(context);

                  Permission permission = await Permission.storage.isGranted
                      ? Permission.storage
                      : Permission.photos;

                  PermissionStatus status = await permission.status;
                  if (!status.isGranted) {
                    status = await permission.request();
                  }

                  // 🕐 Add same small delay
                  await Future.delayed(const Duration(milliseconds: 200));

                  if (status.isPermanentlyDenied || status.isDenied) {
                    if (mounted) {
                      showDialog(
                        context: parentContext,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Permission Required", style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: ArgonColors.black)),
                          content: const Text(
                            "Gallery permission is permanently denied. Please grant permission from settings to select images.",
                              style: TextStyle(fontSize: 12)
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancel",style: TextStyle(fontSize: 12)),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await openAppSettings();
                              },
                              child: const Text("Open Settings",style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      );
                    }
                    return;
                  }

                  /*if (status.isDenied) {
                    if (mounted) {
                      ScaffoldMessenger.of(parentContext).showSnackBar(
                        const SnackBar(
                          content: Text("Gallery access denied."),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                    return;
                  }*/

                  final XFile? image =
                      await picker.pickImage(source: ImageSource.gallery);
                  if (image != null && mounted) {
                    setState(() {
                      _profilePhoto = File(image.path);
                    });
                    print("Picked image from gallery: ${image.path}");
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Row addRadioButton(int btnValue, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Radio(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          activeColor: Theme.of(context).primaryColor,
          value: gender[btnValue],
          groupValue: select,
          onChanged: (value) {
            setState(() {
              print(value);
              select = value;
            });
          },
        ),
        Text(
          title,
          style: TextStyle(color: Colors.grey[800], fontSize: 12),
        )
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    fetchPatientsList();
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
  }

  final Patientcontroller _patientController = Patientcontroller();
  List<PatientList> _patients = [];
  bool _isLoading = true;
  String? _error;
  final box = GetStorage();
  /*Future<void> fetchPatientsList() async {
    setState(() {
      _isLoading = true;
    });
    try {
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;
      Response? response =
          await _patientController.getPatientList({"limit": "10"}, token);
      print("Response: ${response?.data}");
      if (response != null && response.statusCode == 200) {

        PatientListClass patientData = PatientListClass.fromJson(response.data);
        setState(() {
          _patients = patientData.sData?.patientList ?? [];
          for (var patient in _patients) {
            if (patient.patientName != null &&
                patient.patientName!.isNotEmpty) {
              patient.patientName = patient.patientName!
                  .split(' ')
                  .map((word) => word.isNotEmpty
                      ? word[0].toUpperCase() + word.substring(1)
                      : '')
                  .join(' ');
            }
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }*/
  Future<void> fetchPatientsList() async {
    if (!mounted) return; // ✅ safety check
    setState(() {
      _isLoading = true;
    });

    try {
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;

      Response? response =
          await _patientController.getPatientList({"limit": "20"}, token);

      print("Response: ${response?.data}");

      if (!mounted) return; // ✅ check again AFTER API completes

      if (response != null && response.statusCode == 200) {
        PatientListClass patientData = PatientListClass.fromJson(response.data);

        if (!mounted) return; // ✅ before setState
        setState(() {
          _patients = patientData.sData?.patientList ?? [];

          for (var patient in _patients) {
            if (patient.patientName != null &&
                patient.patientName!.isNotEmpty) {
              patient.patientName = patient.patientName!
                  .split(' ')
                  .map((word) => word.isNotEmpty
                      ? word[0].toUpperCase() + word.substring(1)
                      : '')
                  .join(' ');
            }
          }
          _isLoading = false;
        });
      } else {
        if (!mounted) return; // ✅
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      if (!mounted) return; // ✅
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _addPatient() async {
    if (await Utils.isConnected()) {
      Utils.onLoading(context);

      String img64 = '';
      if (_profilePhoto != null) {
        String fileName = path.basename(_profilePhoto!.path);

        final bytes = io.File(_profilePhoto!.path).readAsBytesSync();
        img64 = base64Encode(bytes);
      }
      var clinicResponse = box.read(Constant.clinicTokenResponse);

      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;

      String title = "";
      if (select == "Male") {
        title = "Mr";
      } else if (select == "Female") {
        title = "Mrs";
      } else if (select == "Other") {
        title = "Mx";
      }

      Map<String, dynamic> data = {
        "patient_id": '',
        "title": title,
        "patient_first_name":
            patientNameController.text ?? "", // "Sukrut Dattatray Hindlekar",
        "patient_middle_name": "",
        "patient_last_name": "",
        "patient_gender": select ?? "", // Male, Female, Other
        "patient_dob": dobController.text ??
            "", //"29-01-1997", //Format DD-MM-YYYY eg: 29-01-1995
        "patient_blood_group": "", // A+, A- , B+, B-, O+, O-, AB+, AB-
        "mother_first_name": guardianNameController.text ?? '',
        "mother_last_name": "",
        "mother_dob": "", //Format DD-MM-YYYY eg: 29-01-1995
        "mother_weight": "",
        "mother_mobile": "",
        "mother_email": "",
        "father_first_name": "",
        "father_last_name": "",
        "father_mobile": "",
        "father_email": "",
        "patient_aadhaar_number": "",
        "patient_mobile": mobileController.text ?? "", //"9552045547",
        "patient_email": "",
        "patient_office_email": "",
        "patient_address": "",
        "patient_country_id": "", // Pass country ID from getCountries API
        "patient_state_id": "", // Pass state ID from getState API
        "patient_city": "",
        "patient_pincode": "",
        "patient_office_address": "",
        "patient_office_country_id": "",
        "patient_office_state_id": "",
        "patient_office_city": "",
        "patient_office_pincode": "",
        "patient_base64": img64
      };

      print('data $data');
      Patientcontroller controller = Patientcontroller();
      try {
        final response = await controller.addPatient(data, token);

        if (response != null) {
          AddPatientResponse responseAddPatient =
              AddPatientResponse.fromJson(response.data);
          if (responseAddPatient.sCode == 200) {
            Utils.showToastMessage('${responseAddPatient.sMessage}');
          } else {
            Utils.showToastMessage('${responseAddPatient.sMessage}');
          }
        } else {
          print(response);
        }
      } catch (e) {
        print(e);
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  int _currentPage = 1;
  final int _itemsPerPage = 10;

  /*List<PatientList> get _paginatedPatients {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = (_currentPage * _itemsPerPage);

    if (start >= _patients.length) return [];
    return _patients.sublist(
      start,
      end > _patients.length ? _patients.length : end,
    );
  }
*/

/*  Widget paginationWidget() {
    int totalPages = (_patients.length / _itemsPerPage).ceil();

    int start = ((_currentPage - 1) * _itemsPerPage) + 1;
    int end = (_currentPage * _itemsPerPage);
    if (end > _patients.length) end = _patients.length;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: Colors.white,
      child: Row(
        children: [
          // LEFT SIDE (empty to balance alignment)
          Expanded(child: SizedBox()),

          // CENTER TEXT (always centered)
          Text(
            "$end / ${_patients.length}",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),

          // RIGHT SIDE BUTTONS
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // PREV button
                ElevatedButton(
                  onPressed: _currentPage > 1
                      ? () => setState(() => _currentPage--)
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size(50, 28),
                    textStyle: TextStyle(fontSize: 12),
                    backgroundColor:
                    _currentPage > 1 ? Colors.blue : Colors.grey.shade300,
                    foregroundColor:
                    _currentPage > 1 ? Colors.white : Colors.grey.shade600,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left, size: 16),
                      SizedBox(width: 4),
                      Text("Prev"),
                    ],
                  ),
                ),

                SizedBox(width: 6),

                // NEXT button
                ElevatedButton(
                  onPressed: _currentPage < totalPages
                      ? () => setState(() => _currentPage++)
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size(50, 28),
                    textStyle: TextStyle(fontSize: 12),
                    backgroundColor: _currentPage < totalPages
                        ? Colors.blue
                        : Colors.grey.shade300,
                    foregroundColor: _currentPage < totalPages
                        ? Colors.white
                        : Colors.grey.shade600,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Next"),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }*/



  /*Widget paginationWidget() {
    int totalPages = (_patients.length / _itemsPerPage).ceil();

    int start = ((_currentPage - 1) * _itemsPerPage) + 1;
    int end = (_currentPage * _itemsPerPage);
    if (end > _patients.length) end = _patients.length;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // PREV Button
          *//*ElevatedButton(
            onPressed: _currentPage > 1
                ? () => setState(() => _currentPage--)
                : null,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size(50, 28),
              textStyle: TextStyle(fontSize: 12),
              backgroundColor:
              _currentPage > 1 ? Colors.blue : Colors.grey.shade300,
              foregroundColor:
              _currentPage > 1 ? Colors.white : Colors.grey.shade600,
            ),
            child: Text("Prev"),
          ),

          SizedBox(width: 6),*//*

          // Previous Arrow
          IconButton(
            iconSize: 25,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
            icon: Icon(Icons.chevron_left,color:_currentPage > 1?ArgonColors.primary:ArgonColors.border ,),
            onPressed: _currentPage > 1
                ? () => setState(() => _currentPage--)
                : null,
          ),

          //SizedBox(width: 6),

          // CENTER TEXT
          Text(
            "$end / ${_patients.length}",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),

         // SizedBox(width: 6),

          // Next Arrow
          IconButton(
            iconSize: 25,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
            icon: Icon(Icons.chevron_right,color:  _currentPage < totalPages?ArgonColors.primary:ArgonColors.border,),
            onPressed: _currentPage < totalPages
                ? () => setState(() => _currentPage++)
                : null,
          ),

          *//*SizedBox(width: 6),

          // NEXT Button
          ElevatedButton(
            onPressed: _currentPage < totalPages
                ? () => setState(() => _currentPage++)
                : null,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size(50, 28),
              textStyle: TextStyle(fontSize: 12),
              backgroundColor:
              _currentPage < totalPages ? Colors.blue : Colors.grey.shade300,
              foregroundColor:
              _currentPage < totalPages ? Colors.white : Colors.grey.shade600,
            ),
            child: Text("Next"),
          ),*//*
        ],
      ),
    );
  }*/

  Widget paginationWidget() {
    int totalPages = (_patients.length / _itemsPerPage).ceil();

    int start = ((_currentPage - 1) * _itemsPerPage) + 1;
    int end = (_currentPage * _itemsPerPage);
    if (end > _patients.length) end = _patients.length;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Arrow
          IconButton(
            iconSize: 25,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
            icon: Icon(
              Icons.chevron_left,
              color: _currentPage > 1 ? ArgonColors.primary : ArgonColors.border,
            ),
            onPressed: _currentPage > 1
                ? () => setState(() => _currentPage--)
                : null,
          ),

          // CENTER TEXT: UPDATED
          Text(
            "$start–$end of ${_patients.length}",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),

          // Next Arrow
          IconButton(
            iconSize: 25,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
            icon: Icon(
              Icons.chevron_right,
              color: _currentPage < totalPages
                  ? ArgonColors.primary
                  : ArgonColors.border,
            ),
            onPressed: _currentPage < totalPages
                ? () => setState(() => _currentPage++)
                : null,
          ),
        ],
      ),
    );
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
  BoxDecoration fieldBox() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black12.withOpacity(0.05),
          blurRadius: 8,
          offset: Offset(0, 3),
        )
      ],
      border: Border.all(color: Colors.grey.shade200),
    );
  }
  Widget _buildAddPatientForm(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Container(
      color: ArgonColors.white,
      child: Column(
        children: [
          Container(
            color: ArgonColors.primary,
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 25),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    localText.addPatient,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  localText.fillDetailsToAddPatient,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,

                  ),
                ),
                SizedBox(height: 25),
              ],
            ),
          ),
          SizedBox(height: 0),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      onTap: () {
                        _showImagePickerDialog(context);
                      },
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Outer Glow Circle
                              Container(
                                width: 115,
                                height: 115,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey[200],
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 10,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                              ),
                             CircleAvatar(
                                radius: 55,
                                backgroundColor: Colors.grey[300],
                                backgroundImage: _profilePhoto != null
                                    ? FileImage(_profilePhoto!)
                                    : null,
                                child: _profilePhoto == null
                                    ? Icon(
                                  Icons.person_rounded,
                                  color: Colors.grey[600],
                                  size: 50.0,
                                )
                                    : null,
                              ),

                              // --- CAMERA BADGE ---
                              Positioned(
                                bottom: 6,
                                right: 8,
                                child: Container(
                                  padding: EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey[700],
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 10),

                          // --- TEXT BELOW ---
                          Text(
                            localText.uploadProfilePhoto,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localText.patientsFullName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),

                      Container(
                        decoration: fieldBox(), // 🔥 same design as item()
                        child: TextFormField(
                          controller: patientNameController,
                          keyboardType: TextInputType.name,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                          ],
                          style: const TextStyle(fontSize: 12),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: InputBorder.none,
                          ),

                          // 🔥 SAME VALIDATION (not changed)
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return localText.pleaseEnterPatientsFullName;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.age,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),

                            Container(
                              decoration: fieldBox(),
                              child: TextFormField(
                                controller: ageController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                                ],
                                style: const TextStyle(fontSize: 12),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),

                                // 🔥 ORIGINAL AGE LOGIC (unchanged)
                                onChanged: (value) {
                                  setState(() {
                                    if (value.isEmpty) {
                                      isGuardian = false;
                                      _isGuardianPresent = false;
                                      guardianNameController.clear();
                                      dobController.clear();
                                      return;
                                    }

                                    DateTime now = DateTime.now();
                                    int enteredAge = int.tryParse(value) ?? 0;
                                    int year = now.year - enteredAge;

                                    if (enteredAge > 0) {
                                      dobController.text =
                                      '${now.day.toString().padLeft(2, '0')}-'
                                          '${now.month.toString().padLeft(2, '0')}-'
                                          '$year';
                                    }

                                    if (enteredAge <= 12) {
                                      isGuardian = true;
                                      _isGuardianPresent = false;
                                      guardianNameController.clear();
                                    } else {
                                      isGuardian = false;
                                      _isGuardianPresent = false;
                                      guardianNameController.clear();
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.dateOfBirth,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),

                            Container(
                              decoration: fieldBox(),
                              child: TextFormField(
                                controller: dobController,
                                readOnly: true,
                                style: const TextStyle(fontSize: 12),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                                onTap: () async {
                                  String selectedDate = await Utils.selectDate(
                                    context,
                                    initialDate: dobController.text.isNotEmpty
                                        ? DateFormat('dd-MM-yyyy').parse(dobController.text)
                                        : DateTime.now(),
                                  );

                                  if (selectedDate.isNotEmpty) {
                                    setState(() {
                                      dobController.text = selectedDate;
                                      int age = Utils.calculateAge(selectedDate);
                                      ageController.text = age.toString();

                                      if (ageController.text.isNotEmpty &&
                                          (int.parse(ageController.text) <= 12) &&
                                          !isGuardian) {
                                        isGuardian = true;
                                        _isGuardianPresent = false;
                                        guardianNameController.clear();
                                      } else {
                                        _isGuardianPresent = false;
                                        isGuardian = false;
                                        guardianNameController.clear();
                                      }
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                    ],
                  ),
                  SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localText.mobileNumber,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),

                      Container(
                        decoration: fieldBox(), // 🔥 same design as your item() widget
                        child: TextFormField(
                          controller: mobileController,
                          maxLength: 10,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                          ],
                          style: const TextStyle(fontSize: 12),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: InputBorder.none,
                            counterText: "", // 🔥 keep same behavior
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    localText.gender,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: <Widget>[
                      addRadioButton(0, localText.male),
                      addRadioButton(1, localText.female),
                      addRadioButton(2, localText.other),
                    ],
                  ),
                  if (isGuardian)
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      mainAxisAlignment:
                      MainAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: CheckboxListTile(
                            contentPadding:
                            EdgeInsets.symmetric(
                                horizontal: 0),
                            title: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                  localText.isGuardianPresent,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,)),
                            ),
                            value: _isGuardianPresent,
                            onChanged:
                            _toggleGuardianPresence,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.guardianFullName,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),

                            Container(
                              decoration: fieldBox(), // 🔥 same box UI as item()
                              child: TextFormField(
                                controller: guardianNameController,
                                style: const TextStyle(fontSize: 12),
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  border: InputBorder.none,
                                ),
                                validator: (value) {
                                  if (isGuardian && guardianNameController.text.isEmpty) {
                                    return localText.pleaseEnterGuardianFullName;
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.sp),
                      ],
                    ),
                  SizedBox(
                    height: 20.0,
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: false,
      endDrawerEnableOpenDragGesture: false,
      endDrawer: SafeArea(
        child: Drawer(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: _buildAddPatientForm(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      if (mobileController.text.isNotEmpty &&
                          mobileController.text.length != 10) {
                        Utils.showToastMessage(
                            localText.pleaseEnterValidMobileNumber);
                      } else if (ageController.text.isNotEmpty &&
                          (int.parse(ageController.text) <= 12) &&
                          !isGuardian) {
                        setState(() {
                          isGuardian = true;
                          Utils.showToastMessage(
                              localText.pleaseEnterGuardianFullName);
                        });
                      } else if (isGuardian) {
                        if (_isGuardianPresent) {
                          await _addPatient();
                          Navigator.pop(context); // close loader
                          await fetchPatientsList();
                        } else {
                          Utils.showToastMessage(
                              localText.guardian_check_message);
                        }
                      } else {
                        await _addPatient();
                        Navigator.pop(context); // close loader

                        await fetchPatientsList();
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    minimumSize: const Size.fromHeight(50), // full-width
                  ),
                  child: Text(
                    (selectedPatient != null && selectedPatient?.patientNo != null)
                        ? localText.update
                        : localText.addPatientButton,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
      backgroundColor: ArgonColors.primary,
      drawer: ArgonDrawer(currentPage: Constant.patient),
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
          if (!_isLoading && _patients.isNotEmpty)
            paginationWidget(),
          Expanded(
            child: Container(
              color: Colors.white,
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator()) // Show loading state
                  : _patients.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 250,
                                child: Image.asset('assets/img/nodata.jpg'),
                              ),
                              SizedBox(height: 20),
                              Text(
                                localText.noPatients,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              vertical: 0.0, horizontal: 10.0),
                          itemCount: _patients.length,
                          itemBuilder: (context, index) {
                            PatientList patient = _patients[index];
                            return PatientCard(
                              patientId: int.parse(patient!.patientId ?? ""),
                              name: patient.patientName ?? '',
                              patient_no: patient.patientNo ?? '',
                              imgUrl: patient.imagePath ?? "",
                              avatarUrl:
                                  /* patient.imagePath ??*/
                                  'https://randomuser.me/api/portraits/men/1.jpg',
                              age: patient.age ?? '',
                              gender: (patient.gender != null &&
                                      patient.gender!.isNotEmpty)
                                  ? patient.gender![0]
                                  : '',
                              ABHA: '',
                              mobile: patient.mobile ?? '',
                            );
                          },
                        ),
            ),
          ),
          if (!_isLoading && _patients.isNotEmpty)
            paginationWidget(),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 27.0),
        child: Container(
          height: 50.0,
          child: FloatingActionButton(
            onPressed: () async {
              setState(() {
                isGuardian = false;
                _isGuardianPresent = false;
                patientNameController.clear();
                select = "";
                guardianNameController.clear();
                dobController.clear();
                ageController.clear();
                mobileController.clear();
                _profilePhoto = null;
              });
              _scaffoldKey.currentState?.openEndDrawer();
              /*final result = await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AddPatientScreen()),
              );
              if (result == true) {
                await fetchPatientsList();
                setState(() {});
              }

               */
            },
          /*  label: Padding(
              padding: EdgeInsets.all(0),
              child: Text(""
                *//*localText.addPatient*//*,
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),*/
            child: Icon(
              Icons.add,
              color: Colors.white,
              size: 20,
            ),
            backgroundColor: ArgonColors.primary,
            shape: const CircleBorder(), // Forces perfect circle
            /*shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100.0),
            ),*/
          ),
        ),
      ),
    );
  }
}

class Patient {
  final String name;
  final String patientNo;
  final String age;
  final String gender;
  final String avatarUrl;
  final String ABHA;
  final String mobile;

  Patient({
    required this.name,
    required this.patientNo,
    required this.age,
    required this.gender,
    required this.avatarUrl,
    required this.ABHA,
    required this.mobile,
  });
}

class PatientCard extends StatelessWidget {
  final int patientId;
  final String name;
  final String patient_no;
  final String age;
  final String gender;
  final String avatarUrl;
  final String imgUrl;
  final String ABHA;
  final String mobile;

  const PatientCard({
    required this.patientId,
    required this.name,
    required this.patient_no,
    required this.age,
    required this.gender,
    required this.avatarUrl,
    required this.imgUrl,
    required this.ABHA,
    required this.mobile,
  });

  Future<void> requestCallPermission(BuildContext context) async {
    if (await Permission.phone.request().isGranted) {
      await dialNumber(phoneNumber: mobile, context: context);
    } else {
      Utils.showToastMessage('Phone call permission denied.');
    }
  }

  Future<void> dialNumber({
    required String phoneNumber,
    required BuildContext context,
  }) async {
    final url = "tel:$phoneNumber";
    if (await canLaunch(url)) {
      try {
        await launch(url);
      } catch (e) {
        Utils.showToastMessage('Error: Unable to initiate call');
      }
    } else {
      Utils.showToastMessage(
          'Unable to call $phoneNumber. No suitable app found.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Appointments appointment = new Appointments();
        appointment.patientNo = patient_no;
        appointment.patientId = patientId;
        appointment.name = name;
        appointment.age = num.parse(age);
        appointment.gender = gender;
        appointment.mobile = mobile;
        appointment.ageType = 'Years';
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) =>
                  PatientHistoryScreen(appointment: appointment)),
        );
      },
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15.0),
              border: Border.all(
                color: Colors.grey[200]!,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8.0,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    (imgUrl.isNotEmpty)
                        ? Container(
                            alignment: Alignment.centerLeft,
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                image: MemoryImage(base64Decode(imgUrl)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : Container(
                            alignment: Alignment.centerLeft,
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: (gender != null &&
                                      gender.isNotEmpty)
                                  ? AssetImage((int.parse(age) < 5)
                                      ? 'assets/img/profile_children.png'
                                      : ((gender == 'Female' || gender == 'F')
                                          ? 'assets/img/female_icon.png'
                                          : 'assets/img/male_icon.png'))
                                  : NetworkImage(avatarUrl),
                              /*backgroundImage: avatarUrl.isNotEmpty
                            ? NetworkImage(avatarUrl)
                            : null,*/
                              child: avatarUrl.isEmpty
                                  ? Text(
                                      name[0].toUpperCase(),
                                      style: TextStyle(color: Colors.white),
                                    )
                                  : null,
                            ),
                          ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: InkWell(
                                  onTap: () {
                                    Appointments appointment =
                                        new Appointments();
                                    appointment.patientId = patientId;
                                    appointment.patientNo = patient_no;
                                    appointment.name = name;
                                    appointment.age = num.parse(age);
                                    appointment.gender = gender;
                                    appointment.mobile = mobile;
                                    appointment.ageType = 'Years';
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                PatientHistoryScreen(
                                                  appointment: appointment,
                                                )));
                                  },
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1, // Ensures sifngle-line display
                                    softWrap: false,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              if ((gender.isNotEmpty) ||
                                  (age.toString() != "0" && age.isNotEmpty))
                                Text(
                                  ' - ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              if (gender.isNotEmpty && gender != "")
                                Text(
                                  gender,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              if (gender.isNotEmpty &&
                                  (age.isNotEmpty && age != '0'))
                                Text(
                                  "/",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              if (age.isNotEmpty && age != '0')
                                Text(
                                  age,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4.0),
                          if (patient_no.isNotEmpty && patient_no != "")
                            Text(
                              patient_no,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          if (ABHA.isNotEmpty && ABHA != "")
                            Text(
                              ABHA,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          if (mobile.isNotEmpty && mobile != "")
                            Text(
                              mobile,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
