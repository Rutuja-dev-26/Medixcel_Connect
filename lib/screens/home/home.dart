import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:convert';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:outpatient_department/Database/PrescriptionMaster.dart';
import 'package:outpatient_department/screens/abha/abha_screen.dart';
import 'package:outpatient_department/screens/appointment/appointment_screen.dart';
import 'package:outpatient_department/screens/home/home_today_visit.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import 'package:outpatient_department/widgets/snackbar.dart';

import '../../Controller/AppointmentController.dart';
import '../../Controller/clinic_controller.dart';
import '../../Controller/profile_controller.dart';
import '../../Model/Appointment/PrescriptionResponce.dart';
import '../../Model/Login/VerifyOTPResponse.dart';
import '../../Model/clinic/ClinicDetailsResponse.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../Model/clinic/select_staff_response.dart';
import '../../Model/profile/profile_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/refresh_notifier.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import 'HomeUpcommingVisitsScreen.dart';
import 'home_yesterday_visit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomepageState();
}

class _HomepageState extends State<HomeScreen> with TickerProviderStateMixin {
  String? userTypeId;
  late PageController _pageViewController;
  late TabController _tabController;
  int _currentPageIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  /*var doctorname = '',*/ var clinicName = '';
  final box = GetStorage();
  SelectClinicResponse? selectClinicResponse;
  ProfileResponse? profileResponse;
  bool isABDMEnabled = true;
  SelectStaffResponse? staffResponse;
  List<SAttachedClinics> _sAttachedClinics = [];
  num? selectedClinic;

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
              _sAttachedClinics = (staffResponse?.sData?.sAttachedClinics ?? [])
                  .where((c) =>
                      c.iClinicID != null && c.iClinicID!.trim().isNotEmpty)
                  .toList();
            });
          } else {
            Utils.showToastMessage('${staffResponse?.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
        }
      } catch (e) {
        print(e);
      } finally {
        if (_sAttachedClinics != null && _sAttachedClinics.isNotEmpty) {
          var clinicDrResponse = box.read(Constant.clinicDrResponse);

          if (clinicDrResponse != null) {
            //final decodedJson = json.decode(clinicDrResponse);

            // List<SAttachedClinics> clinicList = (clinicDrResponse as List).map((e) => SAttachedClinics.fromJson(e)).toList();
            List<SAttachedClinics> clinicList =
                (clinicDrResponse as List).cast<SAttachedClinics>();
            for (var clinic in _sAttachedClinics) {
              try {
                final match = clinicList
                    .firstWhere((c) => c.iClinicID == clinic.iClinicID);
                if (match.doctorName == null) {
                  var drName = await _getClinicTokenProfile(clinic.iClinicID);
                  clinic.doctorName = drName;
                } else {
                  clinic.doctorName = match.doctorName;
                }
              } catch (e) {
                // no match found → skip
              }
            }
            box.write(Constant.clinicDrResponse, _sAttachedClinics);
          } else {
            for (var clinic in _sAttachedClinics) {
              var drName = await _getClinicTokenProfile(clinic.iClinicID);
              clinic.doctorName = drName;
            }
            box.write(Constant.clinicDrResponse, _sAttachedClinics);
          }
        }

        setClinicName();
        print(_sAttachedClinics);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  void setClinicName() {
    try {
      var clinicDrResponse = box.read(Constant.clinicDrResponse);

      if (clinicDrResponse != null) {
        List<SAttachedClinics> clinicList =
            (clinicDrResponse as List).cast<SAttachedClinics>();
        final match = clinicList
            .firstWhere((c) => c.iClinicID == selectedClinic.toString());
        clinicName =
            match.iClinicName ?? ''; // Print a specific property of each clinic
        Constant.clinicName = match.iClinicName ?? '';

        setState(() {
          clinicName;
          Constant.clinicName;
        });
        print(_sAttachedClinics);
      }
    } catch (e) {}
  }

  void _navigateToHome() {
    if (selectedClinic == null) {
      Utils.showToastMessage('select your staff');
    } else {
      _getClinicToken();
    }
  }

  /// Generates a Base64 PNG QR code for a UPI ID with error handling
  Future<String?> generateUpiQrCodeBase64(String upiId) async {
    try {
      final qrData = 'upi://pay?pa=$upiId&pn=&cu=INR';

      final painter = QrPainter(
        data: qrData,
        version: QrVersions.auto,
        gapless: false,
      );

      // Convert QR code to image
      final image = await painter.toImage(300); // 300x300 pixels
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      // Convert to Base64 string
      final base64String = base64Encode(pngBytes);
      return base64String;
    } catch (e) {
      print("Error generating UPI QR code: $e");
      return null; // Return null in case of error
    }
  }

  Future<void> _getClinicDetails() async {
    if (await Utils.isConnected()) {
      ClinicController clinicController = ClinicController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await clinicController.getClinicDetails(token ?? '');

        if (response != null) {
          ClinicDetailsResponse clinicResponse =
              ClinicDetailsResponse.fromJson(response.data);

          if (selectClinicResponse.sCode == 200) {
            /* String? qrCode = await generateUpiQrCodeBase64(
                clinicResponse.sData?.clinicDetails?.clinicUpiId ?? "");*/

            setState(() {
              Constant.qrCode =
                  clinicResponse.sData?.clinicDetails?.clinicUpiId ?? "";
              //clinicResponse!.sData!.clinicDetails!.clinicQrCode ?? "";
              String? hipId = clinicResponse.sData?.clinicDetails?.hipId;

              if (hipId != null && hipId.isNotEmpty) {
                Constant.selectedHipId = hipId;
                box.write(Constant.selectedHipIdKey, hipId);
                print("Selected HIP ID for QR: $hipId");
              } else {
                Constant.selectedHipId = null;
                print("HIP ID not found for selected clinic.");
              }
            });
          }
        } else {
          print(response);
        }
      } catch (e) {
        print(e);
      } finally {
        /*  if (_isLoading) {
          Navigator.pop(context);
        }
        setState(() {});

       */
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getClinicToken() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      ClinicController clinicController = ClinicController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        if (clinicResponse != null && clinicResponse != '') {
          selectClinicResponse =
              SelectClinicResponse.fromJson(json.decode(clinicResponse));
        }

        Map<String, dynamic> data = {"clinic_id": selectedClinic ?? 0};

        final response = await clinicController.selectClinic(
            data, selectClinicResponse?.sData?.sAuthToken ?? '');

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

  Future<void> _getRefreshToken(String token) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      ClinicController clinicController = ClinicController();
      try {
        final response = await clinicController.getRefreshToken(token ?? '');

        if (response != null) {
          SelectClinicResponse selectClinicResponse =
              SelectClinicResponse.fromJson(response.data);

          if (selectClinicResponse.sCode == 200) {
            Navigator.pop(context);
            _isLoading = false;
            String clinicResponse = jsonEncode(response.data);
            box.write(Constant.clinicTokenResponse, clinicResponse);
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

  Future<String> getPrescription() async {
    final Appointmentcontroller appointmentcontroller = Appointmentcontroller();
    PrescriptionResponce? prescriptionResponce;

    try {
      final requestData = {
        //"keyword": medicineName,
      };
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      if (clinicResponse == null) {
        debugPrint("Clinic response is null.");
        return '';
      }
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData?.sAuthToken ?? '';
      final response =
          await appointmentcontroller.getPrescription(requestData, token);
      if (response?.statusCode == 200 && response?.data != null) {
        prescriptionResponce = PrescriptionResponce.fromJson(response!.data);
        String? res = jsonEncode(prescriptionResponce);
        savePrescriptionResponse(res);
        /* if (prescriptionResponce?.sData?.prescriptions != null &&
            prescriptionResponce?.sData?.prescriptions != []) {
          return prescriptionResponce?.sData?.prescriptions?[0].drugId ?? '';
        }*/
        debugPrint(
            "Message: ${prescriptionResponce?.sMessage ?? 'No message'}");
      } else {
        debugPrint(
            "API Error: ${response?.statusCode} - ${response?.statusMessage}");
      }
    } catch (e) {
      debugPrint("Exception occurred: $e");
    }
    return '';
  }

  Future<void> savePrescriptionResponse(String response) async {
    try {
      await PrescriptionMasterTable.initializeDatabase();

      final box = GetStorage();

      String userTypeId = box.read(Constant.userTypeId);

      Map<String, dynamic> data = {
        'response': response,
        'isactive': '1',
        'created_by': userTypeId,
        'created_dt': DateTime.now().toIso8601String(),
      };

      bool recordExists =
          await PrescriptionMasterTable.checkExistence("isactive = ?", [1]);
      if (recordExists) {
        int result =
            await PrescriptionMasterTable.update(data, "isactive = ?", [1]);
      } else {
        int result = await PrescriptionMasterTable.insert(data);
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();

    userTypeId = box.read(Constant.userTypeId);

    VerifyOtpResponse? verifyOtpResponse;
    var loginresponse = box.read(Constant.loginResponse);
    selectedClinic = box.read(Constant.selectedClinic);
    if (loginresponse != null && loginresponse != '') {
      verifyOtpResponse =
          VerifyOtpResponse.fromJson(json.decode(loginresponse));
      //doctorname = verifyOtpResponse.sData?.iStaffDetails?.iStaffName ?? '';
      setState(() {
        /* if (userTypeId == "3") {
          Constant.doctorname = 'Dr. $doctorname';
          doctorname = Constant.doctorname;
        } else {
          Constant.doctorname = doctorname;
        }*/
      });

      if (selectedClinic != null && selectedClinic != '') {
        var listAttractive = verifyOtpResponse.sData?.aClinics
            ?.where((element) => element.clinicId == selectedClinic.toString());
        listAttractive?.forEach((element) {
          clinicName = element.clinicName ??
              ''; // Print a specific property of each clinic
          Constant.clinicName = element.clinicName ??
              ''; // Print a specific property of each clinic
        });
      }
      setState(() {
        // doctorname;
        clinicName;
      });
      getPrescription();
    }

    var clinicResponse = box.read(Constant.clinicTokenResponse);
    if (clinicResponse != null && clinicResponse != '') {
      selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      //_getRefreshToken(selectClinicResponse?.sData?.sAuthToken ?? '');
      getProfile();
      _getClinicDetails();
    }

    if (clinicResponse != null && clinicResponse != '') {
      selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      selectedClinic = box.read(Constant.selectedClinic);
      setClinicName();
      _getStaff();
    }

    _currentPageIndex = 1;
    _pageViewController = PageController(initialPage: 1);
    _tabController =
        TabController(length: 3, vsync: this); // Changed length to 3

    getVersionName();
  }

  void getVersionName() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    Constant.versionName = packageInfo.version;
  }

  @override
  void dispose() {
    super.dispose();
    _pageViewController.dispose();
    _tabController.dispose();
    var clinicResponse = box.read(Constant.clinicTokenResponse);

    if (clinicResponse != null && clinicResponse != '') {
      selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      selectedClinic = box.read(Constant.selectedClinic);
      _getStaff();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: Constant.home),
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        //automaticallyImplyLeading: false,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 2.0,
        title: Row(
          children: [
            /* SizedBox(width: 8.0),*/
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (Constant.doctorname != null &&
                          Constant.doctorname!.trim().isNotEmpty)
                      ? Constant.doctorname!.trim().split(' ').take(2).join(' ')
                      : "" /*"${Constant.doctorname.split(' ')[0]} ${Constant.doctorname.split(' ')[1]}"*/,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.0.sp,
                  ),
                ),
                Text(
                  clinicName,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 12.0.sp,
                  ),
                ),
              ],
            ),
            IconButton(
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
              ),
              onPressed: () async {
                await _getStaff();
                if (_sAttachedClinics.isNotEmpty) {
                  final RenderBox overlay = Overlay.of(context)
                      .context
                      .findRenderObject() as RenderBox;
                  final Offset offset = Offset(70, 100);
                  showMenu(
                    context: context,
                    color: Colors.white,
                    position: RelativeRect.fromLTRB(
                        offset.dx,
                        offset.dy,
                        overlay.size.width - offset.dx,
                        overlay.size.height - offset.dy),
                    items: [
                      PopupMenuItem<String>(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: 0.h, // Minimum height for the menu
                            maxHeight:
                                400.h, // Maximum height of the popup menu
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: _sAttachedClinics.map<Widget>((clinic) {
                                int index = _sAttachedClinics.indexOf(clinic);
                                return InkWell(
                                  onTap: () {
                                    selectedClinic =
                                        int.parse(clinic.iClinicID ?? '0');
                                    _navigateToHome();
                                  },
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Text(
                                              (clinic.doctorName != null &&
                                                      clinic.doctorName!
                                                          .trim()
                                                          .isNotEmpty)
                                                  ? clinic.doctorName!
                                                      .trim()
                                                      .split(' ')
                                                      .take(2)
                                                      .join(' ')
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
                                            if (index !=
                                                _sAttachedClinics.length - 1)
                                              Divider(
                                                  thickness: 1,
                                                  color: ArgonColors.primary),
                                          ],
                                        ),
                                      ),
                                      if (selectedClinic ==
                                          num.parse(clinic.iClinicID ?? '0'))
                                        Center(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10.0),
                                            child: Icon(
                                              Icons.check,
                                              color: ArgonColors.green,
                                              size: 20.sp,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ) /*Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        (Constant.doctorname != null && Constant.doctorname!.trim().isNotEmpty)
                                            ? Constant.doctorname!.trim().split(' ').take(2).join(' ')
                                            : ""
                                        */ /*"${Constant.doctorname.split(' ')[0]} ${Constant.doctorname.split(' ')[1]}"*/ /*,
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
                                        Divider(
                                            thickness: 1,
                                            color: ArgonColors.primary),
                                    ],
                                  )*/
                                  ,
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ).then((value) {});
                } else {
                  Utils.showToastMessage("No clinics available.");
                }

                /* if (_sAttachedClinics.isNotEmpty) {
                  showMenu(
                    context: context,
                    color: Colors.white,
                    position: const RelativeRect.fromLTRB(70, 100, 70, 70),
                    items: [
                      PopupMenuItem<String>(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: 0.h, // Minimum height for the menu
                            maxHeight:
                            400.h, // Maximum height of the popup menu
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: _sAttachedClinics.map((clinic) {
                                int index = _sAttachedClinics.indexOf(clinic);
                                return InkWell(
                                  onTap: (){
                                    selectedClinic = int.parse(clinic.iClinicID ?? '0');
                                    _navigateToHome();
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${doctorname.split(' ')[0]}${doctorname.split(' ')[1]}",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.0.sp,
                                        ),
                                      ),
                                      Text(
                                        clinic.iClinicName ?? "",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.normal,
                                          fontSize: 12.0.sp,
                                        ),
                                      ),
                                      SizedBox(height: 10.sp),
                                      if (index != _sAttachedClinics.length - 1)
                                        Divider(thickness: 1, color: ArgonColors.primary),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ).then((value) {
                   */ /* selectedClinic = int.parse(value ?? '0');
                    _navigateToHome();*/ /*
                  });
                } else {
                  Utils.showToastMessage("No clinics available.");
                }*/
              },
            ),
            Spacer(),
            Wrap(children: [
              IconButton(
                icon: Icon(
                  Icons.search,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    Constant.searchFlag = !Constant.searchFlag;
                  });
                },
              ),
              Theme(
                data: Theme.of(context).copyWith(
                  popupMenuTheme: PopupMenuThemeData(
                    color: Colors.white, // White background for the popup menu
                    textStyle: TextStyle(color: Colors.black), // Text color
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
                            if (isABDMEnabled)
                              PopupMenuItem(
                                value: 'Book With ABHA',
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/img/abha_logo.jpg',
                                      height: 35,
                                      width: 35,
                                    ),
                                    SizedBox(width: 8),
                                    Text(localText.bookWithAbha),
                                  ],
                                ),
                              ),
                            PopupMenuItem(
                              value: 'Book Now',
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 4,
                                  ),
                                  Icon(
                                      size: 27,
                                      Icons.calendar_month_outlined,
                                      color: ArgonColors.primary),
                                  SizedBox(width: 8),
                                  Text(localText.bookNow),
                                ],
                              ),
                            ),
                          ],
                        ).then((value) async {
                          if (value == 'Book With ABHA') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ABHAScreen()),
                            );
                            // Handle Book with ABHA logic
                            print('Book with ABHA selected');
                          } else if (value == 'Book Now') {
                            /*
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => AppointmentScreen(appointments: null)),
                            );

                             */
                            final result =
                                await Navigator.of(context).push<int>(
                              MaterialPageRoute(
                                  builder: (context) =>
                                      AppointmentScreen(appointments: null)),
                            );

                            if (result == 1) {
                              refreshNotifier.value =
                                  true; // Notify Body to Refresh
                            }
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            ])
          ],
        ),
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          PageView(
            controller: _pageViewController,
            onPageChanged: _handlePageViewChanged,
            children: <Widget>[
              HomeYesterdayVisitScreen(),
              HomeTodayVisitScreen(),
              HomeUpcommingVisitsScreen(),
            ],
          ),
          PageIndicator(
            tabController: _tabController,
            currentPageIndex: _currentPageIndex,
            onUpdateCurrentPageIndex: _updateCurrentPageIndex,
          ),
        ],
      ),
    );
  }

  void _handlePageViewChanged(int currentPageIndex) {
    setState(() {
      _currentPageIndex = currentPageIndex;
    });
  }

  void _updateCurrentPageIndex(int index) {
    _tabController.index = index;
    _pageViewController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  // Reusable AppBar
  AppBar buildCommonAppBar(String title) {
    return AppBar(
      title: Text(title),
      centerTitle: true,
    );
  }

  Future<void> getProfile() async {
    box.write(Constant.profileResponse, '');
    if (await Utils.isConnected()) {
      ProfileController profileController = ProfileController();
      try {
        final response = await profileController
            .getProfileDetails(selectClinicResponse?.sData?.sAuthToken);
        if (response != null) {
          profileResponse = ProfileResponse.fromJson(response.data);
          if (profileResponse?.sCode == 200) {
            setState(() {
              profileResponse;
              var name =
                  profileResponse?.sData?.sUserProfileDetails?.iStaffName ?? '';

              if (profileResponse?.sData?.sUserProfileDetails?.iStaffGender ==
                  "Male") {
                Constant.appointmentNoDataImage = "maleNoData.jpg";
              } else {
                Constant.appointmentNoDataImage = "femaleNoData.jpg";
              }

              if (userTypeId == "3") {
                Constant.doctorname = Utils.formatDoctorName(name);
                //doctorname = Constant.doctorname;
              } else {
                Constant.doctorname = name;
              }
              String loginResponse = jsonEncode(response.data);
              box.write(Constant.profileResponse, loginResponse);
            });
          } else {}
        } else {}
      } catch (e) {
        print(e);
      } finally {}
    } else {}
  }

  Future<String> _getClinicTokenProfile(var selectedClinic) async {
    if (await Utils.isConnected()) {
      ClinicController clinicController = ClinicController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        if (clinicResponse != null && clinicResponse != '') {
          selectClinicResponse =
              SelectClinicResponse.fromJson(json.decode(clinicResponse));
        }

        Map<String, dynamic> data = {"clinic_id": selectedClinic ?? 0};

        final response = await clinicController.selectClinic(
            data, selectClinicResponse?.sData?.sAuthToken ?? '');

        if (response != null) {
          SelectClinicResponse selectClinicResponse =
              SelectClinicResponse.fromJson(response.data);

          if (selectClinicResponse.sCode == 200) {
            return getProfileClinic(selectClinicResponse);
          } else {}
        } else {
          print(response);
        }
      } catch (e) {
        print(e);
      } finally {}
    } else {}
    return '';
  }

  Future<String> getProfileClinic(
      SelectClinicResponse selectClinicResponse) async {
    if (await Utils.isConnected()) {
      ProfileController profileController = ProfileController();
      try {
        final response = await profileController
            .getProfileDetails(selectClinicResponse?.sData?.sAuthToken);
        if (response != null) {
          ProfileResponse profileResponse =
              ProfileResponse.fromJson(response.data);
          if (profileResponse?.sCode == 200) {
            var name =
                profileResponse?.sData?.sUserProfileDetails?.iStaffName ?? '';
            if (userTypeId == "3") {
              //Constant.doctorname = 'Dr. $name';
            } else {
              //Constant.doctorname = name;
            }
            return name;
          } else {}
        } else {}
      } catch (e) {
        print(e);
      } finally {}
    } else {}
    return "";
  }
}

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.tabController,
    required this.currentPageIndex,
    required this.onUpdateCurrentPageIndex,
  });

  final int currentPageIndex;
  final TabController tabController;
  final void Function(int) onUpdateCurrentPageIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[],
      ),
    );
  }
}
