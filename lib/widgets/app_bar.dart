import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/Controller/clinic_controller.dart';
import 'package:outpatient_department/Model/Login/VerifyOTPResponse.dart';
import 'package:outpatient_department/Model/clinic/select_clinic_response.dart';
import 'package:outpatient_department/Model/clinic/select_staff_response.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/constants/utils.dart';
import 'package:outpatient_department/screens/abha/abha_screen.dart';
import 'package:outpatient_department/screens/appointment/appointment_screen.dart';
import 'package:outpatient_department/screens/home/home.dart';
import 'package:outpatient_department/widgets/snackbar.dart';

import '../l10n/app_localizations.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Function(bool) onRefresh;
  final String doctorName;
  final String clinicName;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final bool isABDMEnabled;


  CustomAppBar({
    required this.onRefresh,
    required this.doctorName,
    required this.clinicName,
    required this.scaffoldKey,
    required this.isABDMEnabled,
  });

  @override
  _CustomAppBarState createState() => _CustomAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  SelectStaffResponse? staffResponse;
  List<SAttachedClinics> _sAttachedClinics = [];
  final box = GetStorage();
  num? selectedClinic;
  String? selectedClinicHipId;
  num? selectedClinicvalue;
  //var doctorname = '';
  SelectClinicResponse? selectClinicResponse;
  Future<void> _getStaff() async {
    if (await Utils.isConnected()) {
      ClinicController controller = ClinicController();

      try {
        final response = await controller
            .selectStaff(selectClinicResponse?.sData?.sAuthToken);

        if (response != null) {
          staffResponse = SelectStaffResponse.fromJson(response.data);

          if (staffResponse?.sCode == 200) {
            setState(() {
              _sAttachedClinics = staffResponse?.sData?.sAttachedClinics ?? [];
            });
          } else {
            Utils.showToastMessage('${staffResponse?.sMessage}');
          }
        } else {
          Utils.showToastMessage('Something went wrong!');
        }
      } catch (e) {
        print(e);
      }
      finally{


        if(_sAttachedClinics!=null&&_sAttachedClinics.isNotEmpty){


          var clinicDrResponse = box.read(Constant.clinicDrResponse);

          if (clinicDrResponse != null) {
            //final decodedJson = json.decode(clinicDrResponse);

            List<SAttachedClinics> clinicList = (clinicDrResponse as List).cast<SAttachedClinics>();
            for (var clinic in _sAttachedClinics) {
              try {
                final match = clinicList.firstWhere((c) => c.iClinicID == clinic.iClinicID);
                clinic.doctorName = match.doctorName;
              } catch (e) {
                // no match found → skip
              }
            }
          }
        }

        print(_sAttachedClinics);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
  void _navigateToHome() {
    if (selectedClinic == null) {
      Utils.showToastMessage('select your staff');
    } else {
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
          "clinic_id": selectedClinic ?? 0
        };

        final response = await clinicController.selectClinic(data, selectClinicResponse?.sData?.sAuthToken ?? '');

        if (response != null) {
          SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(response.data);

          if (selectClinicResponse.sCode == 200) {
            Navigator.pop(context);
            _isLoading = false;
            String clinicResponse = jsonEncode(response.data);
            box.write(Constant.clinicTokenResponse, clinicResponse);
            box.write(Constant.selectedClinic, selectedClinic);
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
    super.initState();

    var userTypeId=box.read(Constant.userTypeId);

    VerifyOtpResponse? verifyOtpResponse;
    //var loginresponse = box.read(Constant.loginResponse);
    selectedClinicvalue = box.read(Constant.selectedClinic);
   /* if (loginresponse != null && loginresponse != '') {
      verifyOtpResponse =
          VerifyOtpResponse.fromJson(json.decode(loginresponse));
      var doctorname = verifyOtpResponse.sData?.iStaffDetails?.iStaffName ?? '';
      setState(() {
        if (userTypeId == "3") {
          Constant.doctorname = 'Dr. $doctorname';
        } else {
          Constant.doctorname = doctorname;
        }
      });
    }*/
    var clinicResponse = box.read(Constant.clinicTokenResponse);

    if (clinicResponse != null && clinicResponse != '') {
      selectClinicResponse = SelectClinicResponse.fromJson(json.decode(clinicResponse));
      selectedClinicvalue = box.read(Constant.selectedClinic);
      _getStaff();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      // automaticallyImplyLeading: false,
      actions: <Widget>[Container()],
      backgroundColor: ArgonColors.primary,
      iconTheme: IconThemeData(color: Colors.white),
      elevation: 2.0,
      title: Row(
        children: [
          SizedBox(width: 8.0),
          GestureDetector(
            onTap: () {
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HomeScreen(
                          ),
                        ));

                  },

                  child: Text(
                    (Constant.doctorname != null && Constant.doctorname!.trim().isNotEmpty)
                        ? Constant.doctorname!.trim().split(' ').take(2).join(' ')
                        : "",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                  ),
                ),
                Text(
                  widget.clinicName,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 12.0,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
            ),
            onPressed: () async {
              await _getStaff();

              if (_sAttachedClinics.isNotEmpty) {
                final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
                final Offset offset = Offset(70, 100);
                showMenu(
                  context: context,
                  color: Colors.white,
                  position: RelativeRect.fromLTRB(offset.dx, offset.dy, overlay.size.width - offset.dx, overlay.size.height - offset.dy),
                  items: [
                    PopupMenuItem<String>(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: 0.h,  // Minimum height for the menu
                          maxHeight: 400.h, // Maximum height of the popup menu
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: _sAttachedClinics.map<Widget>((clinic) {
                              int index = _sAttachedClinics.indexOf(clinic);
                              return InkWell(
                                onTap: (){
                                  selectedClinic = int.parse(clinic.iClinicID ?? '0');
                                  if (clinic.iHIPID != null && clinic.iHIPID!.isNotEmpty) {
                                    Constant.selectedHipId = clinic.iHIPID;
                                    box.write(Constant.selectedHipIdKey, Constant.selectedHipId); // Save to local storage
                                    print('Selected HIP ID: ${Constant.selectedHipId}');
                                  } else {
                                    print('No HIP ID available for selected clinic.');
                                  }

                                  _navigateToHome();
                                },
                                child:Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          Text(
                                            (clinic.doctorName != null && clinic.doctorName!.trim().isNotEmpty)
                                                ? clinic.doctorName!.trim().split(' ').take(2).join(' ')
                                                : "",
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.0,
                                            ),
                                          ),
                                          Text(
                                            clinic.iClinicName ?? "",
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.normal,
                                              fontSize: 12.0,
                                            ),
                                          ),
                                          SizedBox(height: 10.sp),
                                          if (index != _sAttachedClinics.length - 1)
                                            Divider(thickness: 1, color: ArgonColors.primary),
                                        ],
                                      ),
                                    ),
                                    if (selectedClinicvalue == num.parse(clinic.iClinicID ?? '0'))
                                      Center(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                                          child: Icon(
                                            Icons.check,
                                            color: ArgonColors.green,
                                            size: 20.sp,
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                                /*Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      (Constant.doctorname != null && Constant.doctorname!.trim().isNotEmpty)
                                          ? Constant.doctorname!.trim().split(' ').take(2).join(' ')
                                          : ""
                                      *//*"${Constant.doctorname.split(' ')[0]} ${Constant.doctorname.split(' ')[1]}"*//*,
                                      //"${Constant.doctorname.split(' ')[1]}",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.0,
                                      ),
                                    ),
                                    Text(
                                      clinic.iClinicName ?? "",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal,
                                        fontSize: 12.0,
                                      ),
                                    ),
                                    SizedBox(height: 10.sp),
                                    if (index != _sAttachedClinics.length - 1)
                                      Divider(thickness: 1, color: ArgonColors.primary),

                                  ],
                                )*/,
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ).then((value) {

                });

              }
              else {
                Utils.showToastMessage("No clinics available.");
              }
            },

          ),
          Spacer(),
          Wrap(
            children: [
              IconButton(
                icon: Icon(
                  Icons.search,
                  color: Colors.white,
                ),
                onPressed: () {
                  widget.onRefresh(true);
                },
              ),
              Theme(
                data: Theme.of(context).copyWith(
                  popupMenuTheme: PopupMenuThemeData(
                    color: Colors.white,
                    textStyle: TextStyle(color: Colors.black),
                  ),
                ),
                child: Builder(
                  builder: (context) {
                    final localText = AppLocalizations.of(context)!;
                    return IconButton(
                      icon: Image.asset(
                        'assets/img/add_user.png',
                        height: 19,
                        width: 19,
                      ),
                      onPressed: () {
                        showMenu(
                          context: context,
                          position: RelativeRect.fromLTRB(70, 70, 10, 0),
                          items: <PopupMenuEntry>[
                            if (widget.isABDMEnabled)
                              PopupMenuItem(
                                value: 'Book With ABHA',
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/img/abha_logo.jpg',
                                      height: 35,
                                      width: 35,
                                    ),
                                    /*Icon(Icons.health_and_safety, color: ArgonColors.primary),*/
                                    SizedBox(width: 8),
                                    Text(localText.bookWithAbha, style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.normal,
                                    ),),
                                  ],
                                ),
                              ),
                            PopupMenuItem(
                              value: 'Book Now',
                              child: Row(
                                children: [
                                  SizedBox(width: 4,),
                                  Icon(size: 27,
                                      Icons.calendar_month_outlined, color: ArgonColors.primary),
                                  SizedBox(width: 8),
                                  Text(localText.bookNow, style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.normal,
                                  ),),
                                ],
                              ),
                            ),
                          ],
                        ).then((value) {
                          if (value == 'Book With ABHA' ) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ABHAScreen()),
                            );
                          }
                          else if (value == 'Book Now' ) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => AppointmentScreen(appointments: null)),
                            );
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
