import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/Model/clinic/select_staff_response.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/constants/utils.dart';
import 'package:outpatient_department/screens/home/home.dart';
import 'package:outpatient_department/screens/home/home_today_visit.dart';
import 'package:outpatient_department/widgets/snackbar.dart';

import '../../Controller/clinic_controller.dart';
import '../../Controller/profile_controller.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../Model/profile/profile_response.dart';
import '../../constants/Constant.dart';
import '../../l10n/app_localizations.dart';
import '../../networking/api_endpoints.dart';
import '../../widgets/drawer.dart';
import '../../widgets/navbar.dart';

class SelectStaffAttachedToClinicScreen extends StatefulWidget {
  @override
  State<SelectStaffAttachedToClinicScreen> createState() =>
      _SelectStaffAttachedToClinicScreenState();
}

class _SelectStaffAttachedToClinicScreenState
    extends State<SelectStaffAttachedToClinicScreen> {
  num? _selectedStaff; // Holds the selected clinic
  final box = GetStorage();
  SelectClinicResponse? selectClinicResponse;
  List<SAttachedClinics> _sAttachedClinics = [];
  SelectStaffResponse? staffResponse;
  String? hipId;

  void _navigateToHome() {
    if (_selectedStaff == null) {
      Utils.showToastMessage('select your staff');
    } else {
      final selectedClinic = _sAttachedClinics.firstWhere(
            (clinic) => int.tryParse(clinic.iClinicID ?? '') == _selectedStaff,
        orElse: () => SAttachedClinics(),
      );

      if (selectedClinic.iHIPID != null && selectedClinic.iHIPID!.isNotEmpty) {
        Constant.selectedHipId = selectedClinic.iHIPID;
        box.write(Constant.selectedHipIdKey, Constant.selectedHipId);
        print("Saved HIP ID: ${Constant.selectedHipId}");
      } else {

        print("HIP ID not available for selected clinic.");
      }

      _getClinicToken();
    }
  }


  Future<void> _getClinicToken() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      ClinicController clinicController = ClinicController();
      try {

        var clinicResponse = box.read(Constant.clinicTokenResponse);
        if(clinicResponse!=null&&clinicResponse!=''){
          selectClinicResponse = SelectClinicResponse.fromJson(json.decode(clinicResponse));
        }

        Map<String, dynamic> data = {
          "clinic_id": _selectedStaff ?? 0
        };

        final response = await clinicController.selectClinic(data, selectClinicResponse?.sData?.sAuthToken ?? '');

        if (response != null) {
          SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(response.data);
print("Resp:$response");
          if (selectClinicResponse.sCode == 200) {
            Navigator.pop(context);
            _isLoading = false;
            String clinicResponse = jsonEncode(response.data);
            box.write(Constant.clinicTokenResponse, clinicResponse);
            box.write(Constant.selectedClinic, _selectedStaff);
            showSnackBar(context, 1, 'welcome');
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
          } else {}
        } else {
          print(response);
        }
      } catch (e) {
        print(e);
      } finally {
        if (_isLoading) {
          Navigator.pop(context);
        }
        setState(() {});
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  @override
  void initState() {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    if (clinicResponse != null && clinicResponse != '') {
      selectClinicResponse = SelectClinicResponse.fromJson(json.decode(clinicResponse));
      _selectedStaff = box.read(Constant.selectedClinic);
      _getStaff();
    }
  }

  Future<void> _getStaff() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;

      Utils.onLoading(context);

      ClinicController controller = ClinicController();
      try {
        final response = await controller
            .selectStaff(selectClinicResponse?.sData?.sAuthToken);

        if (response != null) {
          staffResponse = SelectStaffResponse.fromJson(response.data);
          print("clinic staff: $response");
          if (staffResponse?.sCode == 200) {
            setState(() {
              _sAttachedClinics = staffResponse!.sData!.sAttachedClinics!;
            });
          } else {
            Utils.showToastMessage('${staffResponse?.sMessage}');
          }
        } else {
          Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  bool isValidBase64(String str) {
    final regex = RegExp(r'^[A-Za-z0-9+/]*={0,2}$'); // Valid Base64 pattern
    return regex.hasMatch(str) && (str.length % 4 == 0);
  }
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          primary: true,
          leading:  Container(
            padding: EdgeInsets.all(2.0),
            margin: EdgeInsets.only(left: 16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4.0,
                  spreadRadius: 1.0,
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
              iconSize: 20.0,
              color: Colors.black,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.only(left: 45, bottom: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/img/medixcel_logo.png',
                        height: 72.sp,
                      ),
                      SizedBox(height: 10.sp),
                      Text(
                        //localText.consultFreely,
                       'Consult Freely. Practice Anywhere',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30.sp),
              Text(
                '${localText.hello} ${Constant.doctorname}, ${localText.selectClinic}',
                //'Hello ${Constant.doctorname}, Please select your clinic',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: ArgonColors.black),
                textAlign: TextAlign.center,
              ),
              // **ListView now appears right below the text**
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true, // Important to allow it inside a Column

                  itemCount: _sAttachedClinics.length,
                  itemBuilder: (context, index) {
                    final staffName = _sAttachedClinics[index];

                    String mobile = staffName.iClinicMobile?.isEmpty ?? true
                        ? "N/A"
                        : staffName.iClinicMobile!;
                    String address = staffName.iClinicAddress?.isEmpty ?? true
                        ? "N/A"
                        : staffName.iClinicAddress!;
                    String email = staffName.iClinicEmail?.isEmpty ?? true
                        ? "N/A"
                        : staffName.iClinicEmail!;
                    int clinicID = int.tryParse(staffName.iClinicID ?? '0') ?? 0;


                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedStaff = clinicID; // Update radio button selection
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 12.0,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8.0,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 30.0,
                                backgroundColor: Colors.grey[200],
                                backgroundImage: (staffName.iClinicLogo != null &&
                                    staffName.iClinicLogo!.isNotEmpty &&
                                    isValidBase64(staffName.iClinicLogo!))
                                    ? MemoryImage(base64Decode(staffName.iClinicLogo!))
                                    : AssetImage("assets/img/staff.jpg") as ImageProvider,
                              ),
                              SizedBox(width: 10.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      staffName.iClinicName ?? '',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: ArgonColors.black)
                                    ),
                                    Text(
                                      "Address: $address",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Radio<num>(
                                value: int.parse(staffName.iClinicID ?? '0'),
                                groupValue: _selectedStaff,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedStaff = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 10),
              Center(
                child: Container(
                  height: 40.sp,
                  width: 100.sp,
                  child: ElevatedButton(
                    onPressed: () {
                      _navigateToHome();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ArgonColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 9.0, vertical: 2.0),
                    ),
                    child: Text(
                      localText.confirm,
                     // 'Confirm',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                       // fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
            ],
          ),
        ),

      ),
    );
  }
}
