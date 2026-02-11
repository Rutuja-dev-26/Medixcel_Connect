import 'dart:convert';
import 'dart:io';
import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Controller/PatientController.dart';
import 'package:outpatient_department/constants/utils.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../Model/patient/AddPatientResponse.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import '../abha/abha_screen.dart';

class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});
  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  File? _profilePhoto;
  TextEditingController patientName = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController guardianNameController = TextEditingController();
  final box = GetStorage();
  bool isGuardian = false;

  String? selectedGender = "";

  final ImagePicker picker = ImagePicker();

  bool _isGuardianPresent = false; // Initial state of the checkbox

  void _toggleGuardianPresence(bool? value) {
    setState(() {
      _isGuardianPresent = value ?? false;
    });
  }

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
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.pop(context);

                  PermissionStatus status = await Permission.camera.status;
                  if (!status.isGranted) {
                    status = await Permission.camera.request();
                  }

                  // 🕐 Add small delay to prevent instant dialog popup
                  await Future.delayed(const Duration(milliseconds: 200));

                  if (status.isPermanentlyDenied||status.isDenied) {
                    // ✅ Only show settings dialog if user reopens picker again
                    if (mounted) {
                      showDialog(
                        context: parentContext,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Permission Required"),
                          content: const Text(
                            "Camera permission is permanently denied. Please grant permission from settings to take pictures.",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await openAppSettings();
                              },
                              child: const Text("Open Settings"),
                            ),
                          ],
                        ),
                      );
                    }
                    return;
                  }

                 /* if (status.isDenied) {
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
                title: const Text('Gallery'),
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

                  if (status.isPermanentlyDenied||status.isDenied) {
                    if (mounted) {
                      showDialog(
                        context: parentContext,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Permission Required"),
                          content: const Text(
                            "Gallery permission is permanently denied. Please grant permission from settings to select images.",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await openAppSettings();
                              },
                              child: const Text("Open Settings"),
                            ),
                          ],
                        ),
                      );
                    }
                    return;
                  }

               /*   if (status.isDenied) {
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

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _profilePhoto = File(pickedFile.path);
      });
    } else {
      print('No image selected.');
    }
  }

  Future<void> _addPatient() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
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
      if (selectedGender == "Male") {
        title = "Mr";
      } else if (selectedGender == "Female") {
        title = "Mrs";
      } else if (selectedGender == "Other") {
        title = "Mx";
      }

      Map<String, dynamic> data = {
        "title": title, // "Mr", // Mr, Mrs, Ms
        "patient_first_name":
            patientName.text ?? "", // "Sukrut Dattatray Hindlekar",
        "patient_middle_name": "",
        "patient_last_name": "",
        "patient_gender": selectedGender ?? "", // Male, Female, Other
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
            Navigator.of(context).pop(true);
          } else {
            Utils.showToastMessage('${responseAddPatient.sMessage}');
          }
        } else {
          Utils.showToastMessage('Something went wrong');
          print(response);
        }
      } catch (e) {
        Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          Navigator.of(context).pop(true);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: ArgonColors.primary,
      body: Column(
        children: [
          Container(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 50.sp),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 28.0,
                    ),
                  ),
                  SizedBox(height: 15.sp),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      localText.addPatient,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26.0.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    localText.fillDetailsToAddPatient,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 15),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40.0),
                  topRight: Radius.circular(40.0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 30.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: GestureDetector(
                                onTap: (){
                                  _showImagePickerDialog(context);
                                },
                                //onTap: _showImagePickerDialog,
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 50,
                                      backgroundColor: Colors.grey[300],
                                      backgroundImage: _profilePhoto != null
                                          ? FileImage(_profilePhoto!)
                                          : null,
                                      child: _profilePhoto == null
                                          ? Icon(
                                              Icons.camera_alt,
                                              color: Colors.grey[600],
                                              size: 40.0,
                                            )
                                          : null, // Hide icon if photo is uploaded
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      localText.uploadProfilePhoto,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 40.0),
                            TextFormField(
                              controller: patientName,
                              style: TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                labelText: localText.patientFullName,
                                labelStyle: TextStyle(color: Colors.grey),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                              ),
                              keyboardType: TextInputType.name,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')), // ✅ Only letters & spaces
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return localText.enterPatientFullName;
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 20.sp),
                            TextFormField(
                              controller: dobController,
                              onTap: () async {
                                // ✅ Step 1: Determine which date to show when picker opens
                                DateTime initialDate = DateTime.now();
                                if (dobController.text.isNotEmpty) {
                                  try {
                                    initialDate = DateFormat('dd-MM-yyyy')
                                        .parse(dobController.text);
                                  } catch (e) {
                                    initialDate = DateTime.now();
                                  }
                                }

                                // ✅ Step 2: Call the date picker and pass the last selected date
                                String selectedDate = await Utils.selectDate(
                                  context,
                                  initialDate: initialDate,
                                );

                                // ✅ Step 3: Update DOB & Age if user picked a date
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
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText: localText.dob,
                                labelStyle: const TextStyle(color: Colors.grey),
                                enabledBorder: const UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                              ),
                            ),
                            SizedBox(height: 20.sp),
                            TextFormField(
                              controller: ageController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), // ✅ Only digits 0–9 allowed
                              ],
                              decoration: InputDecoration(
                                labelText: localText.age,
                                labelStyle: TextStyle(color: Colors.grey),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  // ✅ When field is cleared
                                  if (value.isEmpty) {
                                    isGuardian = false;
                                    _isGuardianPresent = false;
                                    guardianNameController.clear();
                                    dobController.text = '';
                                    return;
                                  }

                                  // ✅ Parse age safely
                                  int enteredAge = int.tryParse(value) ?? 0;
                                  DateTime now = DateTime.now();
                                  int year = now.year - enteredAge;

                                  // ✅ Update DOB if age > 0
                                  if (enteredAge > 0) {
                                    dobController.text =
                                    '${now.day.toString().padLeft(2, '0')}-'
                                        '${now.month.toString().padLeft(2, '0')}-'
                                        '$year';
                                  }

                                  // ✅ Guardian logic (<= 12)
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

                              /* onChanged: (value) {
                                if (value.isNotEmpty) {
                                  setState(() {
                                    DateTime now = new DateTime.now();
                                    DateTime date = new DateTime(
                                        now.year, now.month, now.day);
                                    var year = now.year -
                                        int.parse(ageController.text ?? '0');
                                    dobController.text =
                                        '${now.day}-${now.month}-${year}';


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
                              },*/
                              /* validator: (value) {
                                if (value == null || value.isEmpty) {
                                  if (dobController.text.isEmpty) {
                                    return "Please enter the age";
                                  }
                                }
                                return null;
                              },*/
                            ),
                            SizedBox(height: 20.sp),
                            TextFormField(
                              controller: mobileController,
                              decoration: InputDecoration(
                                labelText: localText.mobileNumber,
                                labelStyle: TextStyle(color: Colors.grey),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                                counterText: "",
                              ),
                              maxLength: 10,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), // ✅ Only digits 0–9 allowed
                              ],
                              /*validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please enter the mobile number";
                                }
                                return null;
                              },*/
                            ),
                            SizedBox(height: 20.sp),
                            Text(
                              localText.gender,
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: selectedGender == "Male"
                                        ? ArgonColors.primary
                                        : Colors.white,
                                    //padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      selectedGender = "Male";
                                    });
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        localText.male,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: selectedGender == "Male"
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: selectedGender == "Female"
                                        ? ArgonColors.primary
                                        : Colors.white,
                                    //padding: EdgeInsets.symmetric(horizontal: 17, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      selectedGender = "Female";
                                    });
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        localText.female,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: selectedGender == "Female"
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: selectedGender == "Other"
                                        ? ArgonColors.primary
                                        : Colors.white,
                                    // padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      selectedGender = "Other";
                                    });
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        localText.other,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: selectedGender == "Other"
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.sp),
                            if (isGuardian)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: CheckboxListTile(
                                      contentPadding:
                                          EdgeInsets.symmetric(horizontal: 0),
                                      title: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(localText.isGuardianPresent,
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              color: Colors.black,
                                            )),
                                      ),
                                      value: _isGuardianPresent,
                                      onChanged: _toggleGuardianPresence,
                                    ),
                                  ),
                                  TextFormField(
                                    controller: guardianNameController,
                                    decoration: InputDecoration(
                                      labelText: localText.guardianFullName,
                                      labelStyle: TextStyle(color: Colors.grey),
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(color: Colors.grey),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (isGuardian &&
                                          (guardianNameController
                                              .text.isEmpty)) {
                                        return localText.enterGuardianFullName;
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 20.sp),
                                ],
                              ),

                            /* ABHAScreen(),
                            SizedBox(height: 20.sp),*/
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 10),
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          if (mobileController.text.isNotEmpty &&
                              mobileController.text.length != 10) {
                            Utils.showToastMessage(
                                localText.enterValidMobileNumber);
                          } else if (ageController.text.isNotEmpty &&
                              (int.parse(ageController.text) <= 12) &&
                              !isGuardian) {
                            setState(() {
                              isGuardian = true;
                              Utils.showToastMessage(
                                  localText.enterGuardianFullName);
                            });
                          } else if (isGuardian) {
                            if (_isGuardianPresent) {
                              _addPatient();
                            } else {
                              Utils.showToastMessage(
                                  localText.guardian_check_message);
                            }
                          }
                          /*else if (selectedGender==null||selectedGender!.isEmpty){
                            Utils.showToastMessage('Please select gender');
                          }*/
                          else {
                            //Utils.showToastMessage('Success');
                            _addPatient();
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 14.0, horizontal: 24.0),
                      ),
                      child: Center(
                        child: Text(
                          localText.addPatientButton,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.0.sp,
                          ),
                        ),
                      ),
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
