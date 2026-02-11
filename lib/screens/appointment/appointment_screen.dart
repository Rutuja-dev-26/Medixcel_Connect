import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as path;
import 'dart:io' as io;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Model/Appointment/AddAppointmentResponse.dart';
import 'package:outpatient_department/Model/Appointment/GetAllowedTimesForDateForClinic.dart';
import 'package:outpatient_department/Model/Appointment/GetAvailableDatesForClinic.dart';
import 'package:outpatient_department/Model/Appointment/GetAvailableServices.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../Controller/AppointmentController.dart';
import '../../Controller/PatientController.dart';
import '../../Controller/app_setting_controller.dart';
import '../../Controller/search_patient_controller.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../Model/patient/AddPatientResponse.dart';
import '../../Model/patient/get_profile_image_resposne.dart';
import '../../Model/patient/search_patient.dart';

import '../../Model/profile/profile_response.dart';
import '../../Model/profile/setting_details.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/TimeSlotSelector.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/qr_code.dart';
import '../../widgets/searchbar.dart';
import '../../widgets/searchbarappoinmnet.dart';
import '../patient/add_patient_screen.dart';

/*
class Patient {
  final String patientNo;
  final String name;
  final String gender;
  final int age;

  Patient(
      {required this.patientNo,
        required this.name,
        required this.gender,
        required this.age});
}

 */

class AppointmentScreen extends StatefulWidget {
  final Appointments? appointments;
  final Patients? patients;
  const AppointmentScreen({
    Key? key,
    required this.appointments,
    this.patients,
  }) : super(key: key);
  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final _scrollController = ScrollController();
  bool isPaymentCollect = false;
  final box = GetStorage();
  List<AvailableServices> availableServices = [];
  AvailableServices selectedService = new AvailableServices();
  AvailableServices selectedServiceByWalkin = new AvailableServices();
  AvailableServices selectedServiceByTele = new AvailableServices();
  bool timeLoading = false;
  bool showABHA = false;
  List<String>? appointmentAvailableDates = [];
  bool isABDMEnabled = true;
  int selectedIndex = 0;
  TextEditingController discountController = TextEditingController();
  TextEditingController paymentController = TextEditingController();
  String selectedPaymentMode = 'Cash';
  double totalAmount = 0.00;
  double netAmount = 0.00;
  double pendingAmount = 0.00;
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isNewPatient = false;
  String? selectedTimeSlot;
  String? selectedPeriod;
  String? selectedConsultant = "Walk-in Consultation";
  bool isWalkinConsultation = true;
  bool isTeleConsultation = false;

  bool isListShow = true;
  List<String> paymentModes = [];
  String? userTypeId;
  final _formKey = GlobalKey<FormState>();
  File? _profilePhoto;
  TextEditingController patientNameController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController guardianNameController = TextEditingController();

  bool _isLoading = false;
  String? token;
  //String? selectedGender = "Male";
  final ImagePicker picker = ImagePicker();
  DateTime currentDate = DateTime.now();

  List<Patients> _patientsList = [];
  var selectedProfileImage = '';
  Patients? selectedPatient;

  bool isLoading = false;
  double updatedPendingAmount = 0.0;
  bool isGuardian = false;
  bool _isGuardianPresent = false; // Initial state of the checkbox

  void _toggleGuardianPresence(bool? value) {
    setState(() {
      _isGuardianPresent = value ?? false;
    });
  }

  DateTime? selectedDate;
  bool isTimeSelected = false;
  bool isSlotSelected = false;

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatientSearch;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  bool isPatientorConsultantDrawer = true;
/*
  void getPreviousMonth() {
    setState(() {
      currentDate = DateTime(currentDate.year, currentDate.month - 1);
    });
  }

  void getNextMonth() {
    setState(() {
      currentDate = DateTime(currentDate.year, currentDate.month + 1);
    });
  }*/

  void getPreviousMonth() {
    setState(() {
      currentDate = DateTime(currentDate.year, currentDate.month - 1);

      DateTime now = DateTime.now();

      // If going to the same month as today → select today
      if (currentDate.year == now.year && currentDate.month == now.month) {
        //selectedDate = now;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToDate(now.day - 1);
        });
      } else {
        // Otherwise select 1st day
        //selectedDate = DateTime(currentDate.year, currentDate.month, 1);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToDate(0);
        });
      }
    });
  }

  void getNextMonth() {
    setState(() {
      currentDate = DateTime(currentDate.year, currentDate.month + 1);

      DateTime now = DateTime.now();

      if (currentDate.year == now.year && currentDate.month == now.month) {
        //selectedDate = now;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToDate(now.day - 1);
        });
      } else {
        //selectedDate = DateTime(currentDate.year, currentDate.month, 1);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToDate(0);
        });
      }
    });
  }

  void _scrollToDate(int index) {
    double position = index * 60; // width + padding estimate
    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
  }

  String getCurrentMonth() {
    return '${currentDate.month < 10 ? '0${currentDate.month}' : currentDate.month}';
  }

  String getCurrentYear() {
    return '${currentDate.year}';
  }

  String getMonthName() {
    final months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    return months[currentDate.month - 1];
  }

  List<String> morningSlots = [];

  List<String> afternoonSlots = [];

  List<String> nightSlots = [];

  SettingDetailsClass? settingDetailsClass;
  Future<void> fetchAppSettingDetails() async {
    try {
      final AppSettingController _appSettingController = AppSettingController();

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
            settingDetailsClass = settingDetails.sData?.settingDetails;
          });
        }
      }
    } catch (error) {
      print("Error fetching settings: $error");
    }
  }

  void selectPeriod(
      BuildContext context, String period, bool isSlot, bool isTime) {
    setState(() {
      isSlotSelected = isSlot;
      isTimeSelected = isTime;
      /*
      if(selectedPeriod!=period){
         selectedTimeSlot = null;
         isTimeSelected = false;
      }
       */
      selectedPeriod = period;
    });
  }

  void selectTimeSlot(String slot) {
    setState(() {
      isSlotSelected = true;
      isTimeSelected = true;
      selectedTimeSlot = slot;
    });
  }

  List<String> getTimeSlotsForSelectedPeriod() {
    if (selectedPeriod == morning) {
      return morningSlots;
    } else if (selectedPeriod == afternoon) {
      return afternoonSlots;
    } else if (selectedPeriod == evening) {
      return nightSlots;
    }
    return [];
  }

  int getNumberOfDaysInMonth() {
    int nextMonth = currentDate.month == 12 ? 1 : currentDate.month + 1;
    int nextMonthYear =
        currentDate.month == 12 ? currentDate.year + 1 : currentDate.year;
    DateTime nextMonthDate = DateTime(nextMonthYear, nextMonth, 1);
    return nextMonthDate.subtract(Duration(days: 1)).day;
  }

/*
  void _performSearch(String query) async {
    setState(() {
      isLoading = true;
      //patients = originalList;
    });


    await Future.delayed(Duration(seconds: 1));
    final filteredPatients = patients.where((patient) {
      return patient.name.toLowerCase().contains(query.toLowerCase());
    }).toList();

    setState(() {
      patients = filteredPatients;
      isLoading = false;
    });
  }

 */

  void showAcceptPaymentDialog(BuildContext context) {
    updatedPendingAmount = pendingAmount;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final FocusNode focusNode = FocusNode();
        return GestureDetector(
          onTap: () {
            // Remove focus when tapping outside the TextField
            FocusScope.of(context).requestFocus(FocusNode());
          },
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return SingleChildScrollView(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: ArgonColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ---- Header ----
                        Text(
                          'Accept Payment',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: ArgonColors.black,
                          ),
                        ),
                        SizedBox(height: 20),

                        // ---- Body ----
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ---- Payment Mode ----
                              Row(
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "Payment Mode",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 150,
                                    child: DropdownButtonFormField<String>(
                                      value: selectedPaymentMode,
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          selectedPaymentMode = newValue!;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(),
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 2, horizontal: 10),
                                      ),
                                      items: paymentModes
                                          .map<DropdownMenuItem<String>>(
                                              (String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(
                                            value,
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 8),

                              // ---- Amount ----
                              Row(
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "Amount",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 150,
                                    child: TextFormField(
                                      controller: paymentController,
                                      focusNode: focusNode,
                                      style: TextStyle(fontSize: 12),
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(),
                                        hintStyle: TextStyle(fontSize: 14),
                                        hintText: 'Enter Payment',
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 2, horizontal: 10),
                                      ),
                                      onChanged: (value) {
                                        final enteredAmount =
                                            double.tryParse(value) ?? 0.0;
                                        setState(() {
                                          updatedPendingAmount =
                                              pendingAmount - enteredAmount;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 8),

                              // ---- Pending Amount ----
                              Row(
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "Pending Amount",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 150,
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Rs. ${updatedPendingAmount.toStringAsFixed(2)}',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // ---- QR Code for UPI ----
                              if (selectedPaymentMode == "UPI" &&
                                  Constant.qrCode != '')
                                Padding(
                                  padding: EdgeInsets.only(top: 20),
                                  child: Center(
                                    child: generateQrCodeWidget(
                                      amount: double.tryParse(
                                              paymentController.text) ??
                                          0.0,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        SizedBox(height: 30),

                        // ---- Buttons ----
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                isPaymentCollect = true;
                                Navigator.of(context).pop();
                                // _validate();
                                _addAppointment();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ArgonColors.primary,
                              ),
                              child: Text(
                                'Collect',
                                style: TextStyle(
                                    color: ArgonColors.white, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  /* void showAcceptPaymentDialog(BuildContext context) {
    //TextEditingController paymentController = TextEditingController();
    updatedPendingAmount = pendingAmount;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final FocusNode focusNode = FocusNode();
        return GestureDetector(
          onTap: () {
            // When the user taps outside, we remove the focus from the TextFormField
            FocusScope.of(context)
                .requestFocus(FocusNode()); // This removes focus
          },
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return SingleChildScrollView(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: ArgonColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Accept Payment',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: ArgonColors.black,
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Payment Mode",
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  SizedBox(
                                    width: 150,
                                    child: DropdownButtonFormField<String>(
                                      value: selectedPaymentMode,
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          selectedPaymentMode = newValue!;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(),
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 2, horizontal: 10),
                                      ),
                                      items: paymentModes
                                          .map<DropdownMenuItem<String>>(
                                              (String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(value,
                                              style: TextStyle(fontSize: 12)),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Amount",
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                  SizedBox(
                                    width: 150,
                                    child: TextFormField(
                                      controller: paymentController,
                                      focusNode: focusNode,
                                      style: TextStyle(fontSize: 12),
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(),
                                        hintStyle: TextStyle(fontSize: 14),
                                        hintText: 'Enter Payment',
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 2, horizontal: 10),
                                      ),
                                      onChanged: (value) {
                                        final enteredAmount =
                                            double.tryParse(value) ?? 0.0;
                                        setState(() {
                                          //paymentController.text=enteredAmount.toString();
                                          updatedPendingAmount =
                                              pendingAmount - enteredAmount;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Pending Amount",
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                    'Rs. ${updatedPendingAmount.toStringAsFixed(2)}',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              if (selectedPaymentMode == "UPI" &&
                                  Constant.qrCode != '')
                                Padding(
                                  padding: EdgeInsets.only(top: 20),
                                  child: Center(
                                    child: generateQrCodeWidget(
                                      amount: double.tryParse(paymentController
                                              .text
                                              .toString()) ??
                                          0.0,
                                    ),
                                  ),
                                ),
                              */ /*Padding(
                                  padding: EdgeInsets.only(top: 20),
                                  child: Center(
                                    child: Utils.base64ToImage(Constant.qrCode),
                                  ),
                                )*/ /*
                            ],
                          ),
                        ),
                        SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                isPaymentCollect = true;
                                Navigator.of(context).pop();
                                _validate();
                              },
                              child: Text('Collect',
                                  style: TextStyle(color: ArgonColors.white)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ArgonColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }*/

  void clearFields() {
    setState(() {
      _profilePhoto = null;
      _searchController.clear();
      patientNameController.clear();
      dobController.clear();
      mobileController.clear();
      ageController.clear();
      select = 'Male';
    });
  }

  var morning, afternoon, evening = '';

  void initState() {
    super.initState();
    fetchAppSettingDetails();
    userTypeId = box.read(Constant.userTypeId);

    setState(() {
      if (userTypeId != "5") {
        paymentModes = ['Cash', 'Card', 'UPI'];
      } else {
        paymentModes = ['Cash', 'UPI'];
      }
    });
    userTypeId = box.read(Constant.userTypeId);

    setState(() {
      if (userTypeId != "5") {
        paymentModes = ['Cash', 'Card', 'UPI'];
      } else {
        paymentModes = ['Cash', 'UPI'];
      }
    });

    setState(() {
      selectedDate = currentDate;
      selectedTimeSlot = null;
      selectedPeriod = null;
    });
    _searchPatientController.addListener(_filterAppointments);

    if (widget.appointments != null) {
      Patients patient = Patients(
        patientNo: widget.appointments?.patientNo.toString() ?? '',
        patientId: widget.appointments?.patientId.toString() ?? '',
        patientName: widget.appointments!.name ?? '',
        gender: widget.appointments!.gender ?? '',
        age: widget.appointments!.age.toString() ?? '0',
      );
      selectedPatient = patient;
    }

    if (widget.patients != null) {
      setState(() {
        isNewPatient = true;
        selectedPatient = widget.patients;
      });
    }

    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final localText = AppLocalizations.of(context)!;
      morning = localText.morning;
      afternoon = localText.afternoon;
      evening = localText.evening;
      // int currentDayIndex = DateTime.now().day;

      int currentDayIndex = DateTime.now().day - 1;
      scrollToSelectedDate(currentDayIndex);
      _getAvailableServices();
      _getAvailableDatesForClinic();
      _getAllowedTimesForDateForClinic(
          DateFormat('yyyy-MM-dd').format(currentDate).toString());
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

  void _onSearchChanged() {
    if (_searchController.text.isNotEmpty &&
        _searchController.text.length > 0) {
      _fetchToken();
    } else {
      setState(() {
        _patientsList = [];
      });
    }
  }

  void _fetchToken() {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    if (clinicResponse != null) {
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      token = selectClinicResponse.sData!.sAuthToken!;
      _searchPatient(_searchController.text);
    }
  }

  Future<void> _getPatientPhoto() async {
    selectedProfileImage = '';
    if (token == null) {
      print("Token is null. Cannot perform search.");
      return;
    }

    /* setState(() {
      _isLoading = true;
    });*/

    try {
      SearchPatientController searchPatientController =
          SearchPatientController();
      Response? response = await searchPatientController.getProfileImage(
          token, selectedPatient?.patientId ?? '');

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
    } finally {
      /* setState(() {
        _isLoading = false;
      });*/
    }
  }

  Future<void> _searchPatient(String keyword) async {
    if (token == null) {
      print("Token is null. Cannot perform search.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      var jsonData = {
        "keyword": keyword,
      };

      SearchPatientController searchPatientController =
          SearchPatientController();
      Response? response =
          await searchPatientController.SearchPatient(jsonData, token);

      print(response);
      if (response != null && response.statusCode == 200) {
        SearchPatient searchPatient = SearchPatient.fromJson(response.data);
        //List<dynamic> data = response.data['patients'];
        print('aaa');
        setState(() {
          _patientsList = searchPatient.sData!.patients ?? [];
          print('aaa');
        });
      } else {
        print("Failed to fetch patients: ${response?.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void scrollToSelectedDate(int index) {
    if (_scrollController.hasClients) {
      double position = index * 60.0;
      _scrollController.jumpTo(position);
    }
  }

  Future<void> _getAvailableServices() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      //Utils.onLoading(context);

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);

        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));

        String token = selectClinicResponse.sData!.sAuthToken!;

        final response =
            await appointmentcontroller.getAvailableServices(token);

        if (response != null) {
          GetAvailableServices services =
              GetAvailableServices.fromJson(response.data);

          print('Service ${response}');
          if (services.sCode == 200) {
            setState(() {
              availableServices = services!.sData!.availableServices!;
              pendingAmount = (availableServices?[0].rate ?? 0).toDouble();
              updatedPendingAmount = pendingAmount;
              /*selectedService = services!.sData!.availableServices!.first;
              selectedServiceByTele = selectedService;
              selectedServiceByWalkin = selectedService;*/
            });
          } else {
            Utils.showToastMessage('${services.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        //if(_isLoading){
        //Navigator.pop(context);
        //  }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getAvailableDatesForClinic() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      //Utils.onLoading(context);

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);

        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));

        String token = selectClinicResponse.sData!.sAuthToken!;

        final response =
            await appointmentcontroller.getAvailableDatesForClinic(token);

        if (response != null) {
          GetAvailableDatesForClinic clinicDates =
              GetAvailableDatesForClinic.fromJson(response.data);

          if (clinicDates.sCode == 200) {
            if (settingDetailsClass?.isBackdatedAppointmentsEnabled == "1") {
              setState(() {
                appointmentAvailableDates =
                    clinicDates!.sData!.appointmentAvailableDates!;
              });
            } else {
              String currentDate =
                  DateFormat('yyyy-MM-dd').format(DateTime.now());

              appointmentAvailableDates =
                  clinicDates!.sData!.appointmentAvailableDates!;

              List<String>? upcomingDates = appointmentAvailableDates!
                  .where((date) => date.compareTo(currentDate) >= 0)
                  .toList();

              setState(() {
                appointmentAvailableDates = upcomingDates;
              });
            }

            print(appointmentAvailableDates);
          } else {
            Utils.showToastMessage('${clinicDates.sMessage}');
          }
        } else {
          // Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        //if(_isLoading){
        //Navigator.pop(context);
        //  }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getAllowedTimesForDateForClinic(String selectedDt) async {
    if (await Utils.isConnected()) {
      /*setState(() {
        timeLoading = true;
      });*/
      bool _isLoading = true;
      //Utils.onLoading(context);

      Map<String, dynamic> data = {
        "date": selectedDt, // DateFormat('yyyy-MM-dd').format(DateTime.now()),
      };

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);

        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));

        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await appointmentcontroller
            .getAllowedTimesForDateForClinic(data, token);

        if (response != null) {
          GetAllowedTimesForDateForClinic clinicTime =
              GetAllowedTimesForDateForClinic.fromJson(response.data);

          if (clinicTime.sCode == 200) {
            bool isToday = (selectedDate?.year == DateTime.now().year &&
                    selectedDate?.month == DateTime.now().month &&
                    selectedDate?.day == DateTime.now().day)
                ? true
                : false;

            if (settingDetailsClass?.isBackdatedAppointmentsEnabled == "1") {
              for (String time in clinicTime!.sData!.times!) {
                DateTime dateTime = DateFormat("HH:mm").parse(time);
                int hour = dateTime.hour;

                if (hour >= 8 && hour < 12) {
                  morningSlots.add(time);
                } else if (hour >= 12 && hour < 15) {
                  afternoonSlots.add(time);
                } else if (hour >= 15 && hour < 20) {
                  nightSlots.add(time);
                }
              }

              setState(() {
                morningSlots = morningSlots;
                afternoonSlots = afternoonSlots;
                nightSlots = nightSlots;
              });

              final currentTime = DateTime.now();
              final hour = currentTime.hour;

              if (morningSlots.isNotEmpty && hour >= 8 && hour < 12) {
                setState(() {
                  selectedPeriod = morning;
                });
              } else if (afternoonSlots.isNotEmpty && hour >= 12 && hour < 15) {
                setState(() {
                  if (isToday) {
                    selectedPeriod = afternoon;
                  } else {
                    selectedPeriod = morning;
                  }
                });
              } else if (nightSlots.isNotEmpty && hour >= 15 && hour < 20) {
                setState(() {
                  if (isToday) {
                    selectedPeriod = evening;
                  } else {
                    selectedPeriod = morning;
                  }
                });
              }
            } else {
              if ((DateTime(selectedDate!.year, selectedDate!.month,
                          selectedDate!.day)
                      .isAfter(DateTime(currentDate.year, currentDate.month,
                          currentDate.day)) ||
                  DateTime(selectedDate!.year, selectedDate!.month,
                          selectedDate!.day)
                      .isAtSameMomentAs(DateTime(currentDate.year,
                          currentDate.month, currentDate.day)))) {
                for (String time in clinicTime!.sData!.times!) {
                  DateTime dateTime = DateFormat("HH:mm").parse(time);
                  int hour = dateTime.hour;
                  int minute = dateTime.minute;

                  if (DateTime(selectedDate!.year, selectedDate!.month,
                          selectedDate!.day)
                      .isAtSameMomentAs(DateTime(currentDate.year,
                          currentDate.month, currentDate.day))) {
                    DateTime currentTime = DateTime.now();
                    if (hour < currentTime.hour ||
                        (hour == currentTime.hour &&
                            minute < currentTime.minute)) {
                      continue;
                    }
                  }

                  if (hour >= 8 && hour < 12) {
                    morningSlots.add(time);
                  } else if (hour >= 12 && hour < 15) {
                    afternoonSlots.add(time);
                  } else if (hour >= 15 && hour < 20) {
                    nightSlots.add(time);
                  }
                }

                setState(() {
                  morningSlots = morningSlots;
                  afternoonSlots = afternoonSlots;
                  nightSlots = nightSlots;
                });

                final currentTime = DateTime.now();
                final hour = currentTime.hour;

                if (morningSlots.isNotEmpty && hour >= 8 && hour < 12) {
                  setState(() {
                    selectedPeriod = morning;
                  });
                } else if (afternoonSlots.isNotEmpty &&
                    hour >= 12 &&
                    hour < 15) {
                  setState(() {
                    if (isToday) {
                      selectedPeriod = afternoon;
                    } else {
                      selectedPeriod = morning;
                    }
                  });
                } else if (nightSlots.isNotEmpty && hour >= 15 && hour < 20) {
                  setState(() {
                    if (isToday) {
                      selectedPeriod = evening;
                    } else {
                      selectedPeriod = morning;
                    }
                  });
                }
              }
            }
          } else {
            Utils.showToastMessage('${clinicTime.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        // Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        //if(_isLoading){
        //Navigator.pop(context);
        //  }
        /*if (timeLoading) {
          setState(() {
            timeLoading = false;
          });
        }*/
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  void _validate() {
    String serviceId = selectedService.serviceId ?? "0";

    if (selectedPatient == null) {
      Utils.showToastMessage("Please select patient name");
    } else if (selectedDate == null) {
      Utils.showToastMessage("Please select date");
    } else if (selectedTimeSlot == null) {
      Utils.showToastMessage("Please select available slot");
    } else if (selectedConsultant == null) {
      Utils.showToastMessage("Please select consultant type");
    } else if (serviceId == "0") {
      Utils.showToastMessage('Please select service');
    }
    /*
    else if (isPaymentCollect == false) {
      Utils.showToastMessage("Please make payment");
    }
    */
    else {
      _addAppointment();
    }
  }

  void _validateBeforePayment() {
    String serviceId = selectedService.serviceId ?? "0";

    if (selectedPatient == null) {
      Utils.showToastMessage("Please select patient name");
    } else if (selectedDate == null) {
      Utils.showToastMessage("Please select date");
    } else if (selectedTimeSlot == null) {
      Utils.showToastMessage("Please select available slot");
    } else if (selectedConsultant == null) {
      Utils.showToastMessage("Please select consultant type");
    } else if (serviceId == "0") {
      Utils.showToastMessage('Please select service');
    }
    /*
    else if (isPaymentCollect == false) {
      Utils.showToastMessage("Please make payment");
    }
    */
    else {
      showAcceptPaymentDialog(context);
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
        setState(() {
          selectedProfileImage = img64;
        });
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
        "patient_id": selectedPatient?.patientId ?? '',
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
            //String patientNo= (responseAddPatient?.sData?.patientNo ?? "").toString();
            // String lastFourDigits = patientNo.length >= 4 ? patientNo.substring(patientNo.length - 4) : patientNo;

            Patients patient = Patients(
                patientNo:
                    (responseAddPatient?.sData?.patientNo ?? "").toString(),
                patientName: patientNameController.text ?? '',
                gender: select ?? '',
                patientId:
                    (responseAddPatient?.sData!.patientId ?? "").toString(),
                age: ageController.text.toString() ?? "0");
            _scaffoldKey.currentState?.closeEndDrawer();

            setState(() {
              isNewPatient = true;

              selectedPatient = patient;
            });

            Utils.showToastMessage('${responseAddPatient.sMessage}');

            // Navigator.of(context).pop();
          } else {
            Utils.showToastMessage('${responseAddPatient.sMessage}');
          }
        } else {
          // Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        // Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        Navigator.pop(context);
        // if (_isLoading) {
        // Navigator.pop(context);
        //}
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _addAppointment() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      ProfileResponse? profileData;

      var profileResponse = box.read(Constant.profileResponse);
      if (profileResponse != null && profileResponse != '') {
        profileData = ProfileResponse.fromJson(json.decode(profileResponse));
      }
      var clinicResponse = box.read(Constant.clinicTokenResponse);

      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));

      String token = selectClinicResponse.sData!.sAuthToken!;

      int selectedPayment = 0;

      if (selectedPaymentMode == "Cash") {
        setState(() {
          selectedPayment = 1;
        });
      } else if (selectedPaymentMode == "Card") {
        setState(() {
          selectedPayment = 2;
        });
      } else if (selectedPaymentMode == "UPI") {
        setState(() {
          selectedPayment = 4;
        });
      }
      int isTeleconsult = (selectedService == selectedServiceByTele) ? 1 : 0;

      // if (selectedConsultant != null) {
      //   if (selectedConsultant == 'WalkinConsultation') {
      //     isTeleconsult = 0;
      //   } else if (selectedConsultant == 'Teleconsultation') {
      //     isTeleconsult = 1;
      //   }
      //   /* setState(() {
      //     if (availableServices.isNotEmpty) {
      //       selectedConsultant = availableServices?.first.serviceId ?? "0";
      //     } else {
      //       selectedConsultant = "0";
      //     }
      //
      //     //pendingAmount = (availableServices?.first.rate ?? 0).toDouble();
      //     */ /*isTeleconsult =
      //     (availableServices!.first.serviceName == "Consultation" ? 1 : 0);*/ /*
      //   });*/
      // }

      String date = DateFormat('yyyy-MM-dd').format(selectedDate!).toString();

      String updatedTimeSlot = DateTime(
              0,
              1,
              1,
              int.parse(selectedTimeSlot!.split(':')[0]),
              int.parse(selectedTimeSlot!.split(':')[1]))
          .add(Duration(minutes: 20))
          .toString()
          .substring(11, 16);

      var res = box.read(Constant.profileResponse);
      ProfileResponse pres = ProfileResponse.fromJson(jsonDecode(res));

      int minDiff =
          int.parse(pres.sData?.sUserProfileDetails?.iStaffTimeslot ?? "0");

      DateTime dateTime = DateFormat("HH:mm").parse(selectedTimeSlot!);

      DateTime updatedDateTime = dateTime.add(Duration(minutes: minDiff));
      String newTime = DateFormat("HH:mm").format(updatedDateTime);

      Map<String, dynamic> data = {
        "appointment_from_datetime":
            date + ' ' + selectedTimeSlot!, // "2025-01-23 17:00",
        "appointment_to_datetime": date + ' ' + newTime, //"2025-01-23 17:20",
        "doctor_id":
            profileData!.sData!.sUserProfileDetails!.iStaffID ?? "0", //12391,
        "patient_id": selectedPatient!.patientId ?? "0", //4054,
        "service_id":
            selectedService.serviceId ?? "0", // selectedConsultant ?? "0",
        "is_teleconsultation":
            isTeleconsult, //Is opted for teleconsultation or not
        "net_amount": pendingAmount, // Rate of service
        "discount": 0, // If discount provided else pass 0
        "pending_amount": updatedPendingAmount,
        "paid_amount": isPaymentCollect == false
            ? 0
            : paymentController.text, // Paid amount
        "payment_mode": selectedPayment,
        //2, // Mode of paid amount ->  Pass id  (1 for  Cash , 2 for Card, 4 for UPI), if not paid can pass 0
        "notes": "Added appointment from API",
        "schedule_id": widget.appointments?.scheduleId ?? 0,
      };

      print('data $data');
      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        final response =
            await appointmentcontroller.addAppointment(data, token);

        if (response != null) {
          AddAppointmentResponse responseAddAppointment =
              AddAppointmentResponse.fromJson(response.data);
          if (responseAddAppointment.sCode == 200) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return Center(
                  child: CircularProgressIndicator(),
                );
              },
            );

            var dialogMsg = widget.appointments?.scheduleId != null
                ? 'rescheduled'
                : 'booked';
            Future.delayed(Duration(seconds: 2), () {
              Navigator.of(context).pop();
              showAppointmentSuccessDialog(context, dialogMsg);
            });
          } else {
            Utils.showToastMessage('${responseAddAppointment.sMessage}');
          }
        } else {
          // Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        // Utils.showToastMessage('Something went wrong!');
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
                title: const Text(
                  'Camera',
                  style: TextStyle(fontSize: 12),
                ),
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
                          title: const Text("Permission Required",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: ArgonColors.black)),
                          content: Text(
                            "Camera permission is permanently denied. Please grant permission from settings to take pictures.",
                            style: TextStyle(fontSize: 12),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancel",
                                  style: TextStyle(
                                      //fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: ArgonColors.black)),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await openAppSettings();
                              },
                              child: const Text("Open Settings",
                                  style: TextStyle(
                                      //fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: ArgonColors.black)),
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
                title: const Text(
                  'Gallery',
                  style: TextStyle(fontSize: 12),
                ),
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
                          title: const Text("Permission Required",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: ArgonColors.black)),
                          content: Text(
                            "Gallery permission is permanently denied. Please grant permission from settings to select images.",
                            style: TextStyle(fontSize: 12),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text(
                                "Cancel",
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await openAppSettings();
                              },
                              child: const Text(
                                "Open Settings",
                                style: TextStyle(fontSize: 15),
                              ),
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

  void _showLoader(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Colors.blue),
      ),
    );
  }

  /* Future<void> _showImagePickerDialog(BuildContext context) async {
    final ImagePicker picker = ImagePicker();

    showModalBottomSheet(
      context: context,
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

                  if (status.isGranted) {
                    final XFile? image =
                        await picker.pickImage(source: ImageSource.camera);
                    if (image != null) {
                      Future.delayed(Duration(milliseconds: 200), () {
                        if (mounted) {
                          setState(() {
                            _profilePhoto = File(image.path);
                          });
                        }
                      });
                      print("Picked image from camera: ${image.path}");
                    }
                  } else {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Permission Required"),
                        content: const Text(
                          "Camera permission is required to take pictures. Please grant permission from settings.",
                        ),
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
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () async {
                  Navigator.pop(context);

                  // 🧩 Handle permission properly for gallery
                  Permission permission = Permission.photos;
                  if (await Permission.storage.isGranted) {
                    permission = Permission.storage;
                  }

                  PermissionStatus status = await permission.status;
                  if (!status.isGranted) {
                    status = await permission.request();
                  }

                  if (status.isGranted) {
                    final XFile? image =
                        await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setState(() {
                        _profilePhoto = File(image.path);
                      });
                      print("Picked image from gallery: ${image.path}");
                    }
                  } else {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Permission Required"),
                        content: const Text(
                          "Gallery permission is required to select images. Please grant permission from settings.",
                        ),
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
                },
              ),
            ],
          ),
        );
      },
    );
  }*/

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

  List gender = ["Male", "Female", "Other"];

  String? select;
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

                              // --- PROFILE IMAGE ---
                              selectedProfileImage.isNotEmpty
                                  ? ClipOval(
                                      child: base64ToImage(
                                          selectedProfileImage, 110.0, 110.0),
                                    )
                                  : CircleAvatar(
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
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z\s]')),
                          ],
                          style: const TextStyle(fontSize: 12),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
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
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9]')),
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
                                        ? DateFormat('dd-MM-yyyy')
                                            .parse(dobController.text)
                                        : DateTime.now(),
                                  );

                                  if (selectedDate.isNotEmpty) {
                                    setState(() {
                                      dobController.text = selectedDate;
                                      int age =
                                          Utils.calculateAge(selectedDate);
                                      ageController.text = age.toString();

                                      if (ageController.text.isNotEmpty &&
                                          (int.parse(ageController.text) <=
                                              12) &&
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
                        decoration:
                            fieldBox(), // 🔥 same design as your item() widget
                        child: TextFormField(
                          controller: mobileController,
                          maxLength: 10,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                          ],
                          style: const TextStyle(fontSize: 12),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      addRadioButton(0, localText.male),
                      addRadioButton(1, localText.female),
                      addRadioButton(2, localText.other),
                    ],
                  ),
                  if (isGuardian)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: CheckboxListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: 0),
                            title: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(localText.isGuardianPresent,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ),
                            value: _isGuardianPresent,
                            onChanged: _toggleGuardianPresence,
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
                              decoration:
                                  fieldBox(), // 🔥 same box UI as item()
                              child: TextFormField(
                                controller: guardianNameController,
                                style: const TextStyle(fontSize: 12),
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  border: InputBorder.none,
                                ),
                                validator: (value) {
                                  if (isGuardian &&
                                      guardianNameController.text.isEmpty) {
                                    return localText
                                        .pleaseEnterGuardianFullName;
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
    return PopScope(
      canPop: false, // equivalent to returning true in old WillPopScope
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return; // Flutter already handled the pop
        // Same as: Navigator.of(context).pop(1);
        Navigator.of(context).pop(1);
      },
      child: Scaffold(
        drawerEnableOpenDragGesture: false,
        endDrawerEnableOpenDragGesture: false,
        key: _scaffoldKey,
        backgroundColor: ArgonColors.white,
        endDrawer: SafeArea(
          child: Drawer(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: widget.appointments == null
                        ? _buildAddPatientForm(
                            context) // ✨ moved large code into a method (shown below)
                        : Container(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 15.0, vertical: 10),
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
                            //_showLoader(context);
                            await _addPatient();
                            //Navigator.pop(context); // close loader
                            /*await Future.delayed(const Duration(milliseconds: 100));
                                                  Navigator.pop(context, true); // back to appointment*/
                          } else {
                            Utils.showToastMessage(
                                localText.guardian_check_message);
                          }
                        } else {
                          // _showLoader(context);
                          await _addPatient();
                          //Navigator.pop(context); // close loader
                          /*await Future.delayed(const Duration(milliseconds: 100));
                                                Navigator.pop(context, true); */ // back to appointment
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
                      (selectedPatient != null &&
                              selectedPatient?.patientNo != null)
                          ? localText.update
                          : localText.addPatientButton,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.0,
                        //fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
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
        body: SingleChildScrollView(
            padding: EdgeInsets.all(0.0),
            child: Column(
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
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (selectedPatient == null)
                            Row(
                              children: [
                                Expanded(
                                  child: SearchAppointmentPatientWidget(
                                    searchController: _searchController,
                                    filteredAppointments: filteredPatientData,
                                    selectedAppointment: selectedPatientSearch,
                                    onAppointmentSelected: (Patients? patient) {
                                      if (patient != null) {
                                        setState(() {
                                          patient.patientNo =
                                              (patient?.patientNo ?? "")
                                                  .toString();
                                          selectedPatient = patient;
                                          _searchController.text =
                                              patient?.patientName ?? '';

                                          if (selectedPatient?.dateOfBirth !=
                                                  null &&
                                              selectedPatient!
                                                  .dateOfBirth!.isNotEmpty) {
                                            dobController.text =
                                                Utils.convertDateFormat(
                                                    selectedPatient!
                                                        .dateOfBirth!);
                                          }

                                          patientNameController.text =
                                              selectedPatient?.patientName ??
                                                  '';
                                          mobileController.text =
                                              selectedPatient?.mobile ?? '';
                                          ageController.text =
                                              selectedPatient?.age ?? '';
                                          select =
                                              selectedPatient?.gender ?? '';
                                        });

                                        _getPatientPhoto();
                                      }
                                    },
                                    onCloseButtonClick: (bool? value) {
                                      setState(() {
                                        searchFlag = value!;
                                      });
                                    },
                                  ),

                                  /*DropdownMenu<Patients>(
                                    controller: _searchController,
                                    width: 340,
                                    textStyle: TextStyle(
                                        color: Colors.black, fontSize: 13),
                                    hintText: selectedPatient == null
                                        ? localText.searchPatientName
                                        : localText.searchPatientName,
                                    selectedTrailingIcon: GestureDetector(
                                      onTap: () {
                                        if (_searchController.text.isEmpty) {
                                          Utils.showToastMessage(
                                              localText.enterPatientName);
                                        }
                                      },
                                      child: Icon(
                                        Icons.search_outlined,
                                        color: ArgonColors.blueApp,
                                      ),
                                    ),
                                    trailingIcon: GestureDetector(
                                      onTap: () {
                                        if (_searchController.text.isEmpty) {
                                          Utils.showToastMessage(
                                              localText.enterPatientHint);
                                        }
                                      },
                                      child: Icon(
                                        Icons.search_outlined,
                                        color: ArgonColors.blueApp,
                                      ),
                                    ),
                                    requestFocusOnTap: true,
                                    enableFilter: true,
                                    inputDecorationTheme: InputDecorationTheme(
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: ArgonColors.primary,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: ArgonColors.primary,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      hintStyle: TextStyle(
                                          color: Colors.black, fontSize: 14),
                                    ),
                                    menuStyle: MenuStyle(
                                      backgroundColor: MaterialStatePropertyAll(Colors.white),
                                      surfaceTintColor: MaterialStatePropertyAll(Colors.transparent),
                                    ),
                                    onSelected: (Patients? patient) {
                                      if (patient != null) {
                                        setState(() {
                                          patient.patientNo =
                                              (patient?.patientNo ?? "")
                                                  .toString();
                                          selectedPatient = patient;
                                          _searchController.text =
                                              patient?.patientName ?? '';

                                          if (selectedPatient?.dateOfBirth !=
                                                  null &&
                                              selectedPatient!
                                                  .dateOfBirth!.isNotEmpty) {
                                            dobController.text =
                                                Utils.convertDateFormat(
                                                    selectedPatient!
                                                        .dateOfBirth!);
                                          }

                                          patientNameController.text =
                                              selectedPatient?.patientName ??
                                                  '';
                                          mobileController.text =
                                              selectedPatient?.mobile ?? '';
                                          ageController.text =
                                              selectedPatient?.age ?? '';
                                          select =
                                              selectedPatient?.gender ?? '';
                                        });

                                        _getPatientPhoto();
                                      }
                                    },
                                    menuHeight:
                                        _patientsList.length == 0 ? 0 : 300,
                                    dropdownMenuEntries: _patientsList
                                        .map<DropdownMenuEntry<Patients>>((Patients patient) {
                                      return DropdownMenuEntry<Patients>(
                                        value: patient,
                                          label: "${patient.patientName} ${patient.mobile} ${patient.patientNo} ${patient.abhaAddress}",
                                        // CUSTOM DESIGN
                                        labelWidget: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                Utils.toCamelCase(patient.patientName ?? ''),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              SizedBox(height: 3),
                                              Text(
                                                Utils.searchPatientDropdown(patient),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        style: MenuItemButton.styleFrom(
                                          backgroundColor: Colors.white, // Force white background
                                          surfaceTintColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                        ),
                                      );
                                    }).toList(),

                                  ),*/
                                ),
                                SizedBox(
                                  width: 5,
                                ),
                                Container(
                                  width: 115.0,
                                  height: 50.0,
                                  decoration: BoxDecoration(
                                    color: ArgonColors.primary,
                                    //borderRadius: BorderRadius.zero,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: TextButton(
                                    onPressed: () {
                                      setState(() {
                                        isGuardian = false;
                                        _isGuardianPresent = false;
                                        isPatientorConsultantDrawer = true;
                                        patientNameController.text =
                                            _searchController.text;
                                      });

                                      _scaffoldKey.currentState
                                          ?.openEndDrawer();
                                    },
                                    child: Text(
                                      localText.addNew,
                                      style: TextStyle(
                                        color: ArgonColors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          //SizedBox(height: 10),
                          if (isLoading)
                            Center(
                              child: SizedBox(
                                width: 24.0,
                                height: 24.0,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.0,
                                ),
                              ),
                            ),
                          if (selectedPatient != null)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    base64ToImage(
                                        selectedProfileImage, 50.0, 50.0),
                                  ],
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${selectedPatient!.patientName} (${(selectedPatient?.patientNo ?? "").toString().padLeft(4, '0').substring((selectedPatient?.patientNo ?? "").toString().length - 4)})',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: ArgonColors.black),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 4),
                                      if (selectedPatient?.age != null &&
                                          selectedPatient!.age!.isNotEmpty &&
                                          selectedPatient?.age != "0")
                                        Text(
                                          '${localText.ageLabel}${selectedPatient?.age}',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: ArgonColors.black),
                                        ),
                                      if (selectedPatient?.gender != null &&
                                          selectedPatient!.gender!.isNotEmpty)
                                        Text(
                                          '${localText.genderLabel}${selectedPatient!.gender}',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: ArgonColors.black),
                                        ),
                                      if (showABHA)
                                        Text(
                                          '${localText.abhaIdLabel}${selectedPatient!.abhaAddress}',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: ArgonColors.black),
                                        ),
                                    ],
                                  ),
                                ),
                                if (widget.appointments == null)
                                  Row(
                                    children: [
                                      if (selectedPatient?.abhaAddress !=
                                              null &&
                                          selectedPatient!
                                              .abhaAddress!.isNotEmpty)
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
                                            height: 30,
                                            width: 30,
                                          ),
                                        ),
                                      GestureDetector(
                                        onTap: () {
                                          _scaffoldKey.currentState
                                              ?.openEndDrawer();
                                          setState(() {
                                            if (selectedPatient?.dateOfBirth !=
                                                    null &&
                                                selectedPatient!
                                                    .dateOfBirth!.isNotEmpty) {
                                              dobController.text =
                                                  Utils.convertDateFormat(
                                                      selectedPatient!
                                                          .dateOfBirth!);
                                            }
                                            isPatientorConsultantDrawer = true;
                                            patientNameController.text =
                                                selectedPatient?.patientName ??
                                                    '';
                                            mobileController.text =
                                                selectedPatient?.mobile ?? '';
                                            ageController.text =
                                                selectedPatient?.age ?? '';
                                            select =
                                                selectedPatient?.gender ?? '';
                                          });
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              top: 5,
                                              bottom: 5),
                                          child: Icon(
                                            Icons.edit,
                                            size: 22,
                                            color: ArgonColors.black,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          //_scaffoldKey.currentState?.openEndDrawer();
                                          setState(() {
                                            selectedPatient = null;
                                            isGuardian = false;
                                            selectedProfileImage = "";
                                            clearFields();
                                          });
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                              left: 10,
                                              right: 10,
                                              top: 5,
                                              bottom: 5),
                                          child: Icon(
                                            Icons.cancel,
                                            size: 22,
                                            color: ArgonColors.black,
                                          ),
                                        ),
                                      ),
                                      //SizedBox(height: 10),
                                    ],
                                  ),
                              ],
                            ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${getMonthName()} ${getCurrentYear()}",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: ArgonColors.black,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.chevron_left),
                                onPressed: getPreviousMonth,
                              ),
                              IconButton(
                                icon: Icon(Icons.chevron_right),
                                onPressed: getNextMonth,
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        controller: _scrollController,
                        child: Row(
                          children:
                              List.generate(getNumberOfDaysInMonth(), (index) {
                            DateTime day = DateTime(
                                currentDate.year, currentDate.month, index + 1);
                            String dayOfWeek = [
                              localText.mon,
                              localText.tue,
                              localText.wed,
                              localText.thu,
                              localText.fri,
                              localText.sat,
                              localText.sun
                            ][day.weekday - 1];

                            String formattedDate =
                                "${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";
                            bool isAvailable = appointmentAvailableDates
                                    ?.contains(formattedDate) ??
                                false;

                            bool isSelected = selectedDate != null &&
                                selectedDate!.year == day.year &&
                                selectedDate!.month == day.month &&
                                selectedDate!.day == day.day;

                            return Padding(
                              padding: EdgeInsets.only(right: 10),
                              child: GestureDetector(
                                onTap: isAvailable
                                    ? () async {
                                        setState(() {
                                          selectedDate = day;
                                          nightSlots = [];
                                          morningSlots = [];
                                          afternoonSlots = [];
                                          selectedPeriod = null;
                                          selectedTimeSlot = null;
                                          isTimeSelected = false;
                                          isSlotSelected = false;
                                          timeLoading = true;
                                        });
                                        await _getAllowedTimesForDateForClinic(
                                            formattedDate);

                                        setState(() {
                                          timeLoading = false;
                                        });
                                      }
                                    : null,
                                child: Container(
                                  width: 55,
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isAvailable
                                        ? ArgonColors.secondary_color
                                        : Colors.grey[100],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        dayOfWeek,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: ArgonColors.black,
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: isAvailable
                                              ? (isSelected
                                                  ? ArgonColors.primary
                                                  : Colors.lightBlue[50])
                                              : ArgonColors.border,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          "${day.day}",
                                          style: TextStyle(
                                            color: isAvailable
                                                ? (isSelected
                                                    ? ArgonColors.white
                                                    : ArgonColors.black)
                                                : Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            localText.availableSlots,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: ArgonColors.black,
                            ),
                          ),
                        ],
                      ),
                      if (timeLoading)
                        Center(
                          child: SizedBox(
                            width: 24.0,
                            height: 24.0,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.0,
                            ),
                          ),
                        ),
                      if (!timeLoading) ...[
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: !isSlotSelected
                              ? [
                                  _buildPeriodButton(context, localText.morning,
                                      Icons.sunny_snowing, morningSlots),
                                  _buildPeriodButton(
                                      context,
                                      localText.afternoon,
                                      Icons.sunny,
                                      afternoonSlots),
                                  _buildPeriodButton(context, localText.evening,
                                      Icons.mode_night, nightSlots),
                                ]
                              : [
                                  _buildSelectedPeriodButtonSingle(
                                      context, selectedPeriod ?? '')
                                ],
                        ),

                        //SizedBox(height: 5),
                        Divider(
                          thickness: 1,
                          color: ArgonColors.border,
                          indent: 20,
                          endIndent: 20,
                        ),
                        Column(
                          children: [
                            if (isTimeSelected == true)
                              Container(
                                padding: const EdgeInsets.only(left: 15),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      isTimeSelected = false;
                                      isSlotSelected = false;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.lightBlue[50],
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color:
                                            ArgonColors.primary, // Border color
                                        width: 2, // Border thickness
                                      ),
                                    ),
                                    child: Text(
                                      "$selectedTimeSlot",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: ArgonColors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (isTimeSelected == false)
                              getTimeSlotsForSelectedPeriod().isNotEmpty
                                  ? TimeSlotSelector(
                                      timeSlots:
                                          getTimeSlotsForSelectedPeriod(),
                                      selectedSlot: selectedTimeSlot,
                                      onSelect: (slot) => selectTimeSlot(slot),
                                      selectedDate: selectedDate,
                                    )
                                  /* Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    children: getTimeSlotsForSelectedPeriod()
                                        .map((timeSlot) {
                                      return Container(
                                        width: 80.sp,
                                        height: 32.sp,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                              side: BorderSide(
                                                color: selectedTimeSlot ==
                                                        timeSlot
                                                    ? ArgonColors
                                                        .primary // Border color when selected
                                                    : Colors
                                                        .white, // Default border color
                                                width:
                                                    2, // Thickness of the border
                                              ),
                                            ),
                                          ),
                                          onPressed: () =>
                                              selectTimeSlot(timeSlot),
                                          child: Text(
                                            timeSlot,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color:  selectedTimeSlot == timeSlot
                                            ? ArgonColors.black //white
                                            :
                                                  ArgonColors.black,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  )*/
                                  : Container(
                                      padding: const EdgeInsets.only(left: 15),
                                      child: (selectedPeriod != null &&
                                              selectedPeriod!.isNotEmpty)
                                          ? Text(
                                              '${selectedPeriod} ${localText.msg_no_slots_available}')
                                          : Container()),
                          ],
                        ),
                      ],

                      SizedBox(height: 10),
                      Text(
                        localText.consultantFees,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: ArgonColors.black,
                        ),
                      ),
                      SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.only(left: 0.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildConsultationButton(
                              selected: selectedConsultant ==
                                  localText.walkInConsultation,
                              icon: Icons.local_hospital,
                              price: (selectedServiceByWalkin?.rate != null &&
                                      selectedServiceByWalkin?.rate
                                              .toString() !=
                                          '' &&
                                      selectedConsultant ==
                                          localText.walkInConsultation)
                                  ? "₹${selectedServiceByWalkin?.rate ?? ""}"
                                  : '',
                              //"₹${availableServices?.isNotEmpty == true ? ( (availableServices!=null&&availableServices!.length>2)?(availableServices?[0].rate) : 0).toString() : '0'}",
                              label: localText.walkInConsultation,
                              onPressed: () {
                                setState(() {
                                  isListShow = true;
                                  isTeleConsultation = false;
                                  isWalkinConsultation = true;
                                  selectedConsultant =
                                      localText.walkInConsultation;
                                  selectedService = selectedServiceByWalkin;
                                  print(
                                      "📞 Teleconsultation CLICKED → = $isWalkinConsultation");
                                });
                              },
                            ),
                            SizedBox(width: 10),
                            _buildConsultationButton(
                              selected: selectedConsultant ==
                                  localText.teleconsultation,
                              icon: Icons.call,
                              price: (selectedServiceByTele?.rate != null &&
                                      selectedServiceByTele?.rate.toString() !=
                                          '' &&
                                      selectedConsultant ==
                                          localText.teleconsultation)
                                  ? "₹${selectedServiceByTele?.rate ?? ""}"
                                  : '',
                              //"₹${availableServices?.isNotEmpty == true ? ( (availableServices!=null&&availableServices!.length>2)?(availableServices?[1].rate) : 0).toString() : '0'}",
                              label: localText.teleconsultation,
                              onPressed: () {
                                setState(() {
                                  isListShow = false;
                                  isWalkinConsultation = false;
                                  selectedConsultant =
                                      localText.teleconsultation;
                                  selectedService = selectedServiceByTele;
                                  isPatientorConsultantDrawer = false;
                                  isTeleConsultation = true;
                                  print(
                                      "📞 Teleconsultation CLICKED → isTeleConsultation = $isTeleConsultation");
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      //if (isWalkinConsultation)
                      SizedBox(height: 10),
                      if (isListShow || isTeleConsultation)
                        Text(
                          localText.selectConsultantType,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      if (isListShow)
                        Column(
                          children: availableServices!.map((services) {
                            return CheckboxListTile(
                              dense: true,
                              value: selectedServiceByWalkin == services,
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value != null && value) {
                                    isListShow = false;
                                    selectedServiceByWalkin = services;
                                    selectedService = selectedServiceByWalkin;
                                  } else {
                                    selectedServiceByWalkin =
                                        new AvailableServices();
                                    selectedService = selectedServiceByWalkin;
                                  }
                                });
                              },
                              title: Text(
                                "${services.serviceName ?? ""} (${services.serviceType ?? ""})",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black,
                                ),
                              ),
                              activeColor: ArgonColors.blueApp,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              tileColor: Colors.white,
                              visualDensity:
                                  VisualDensity(horizontal: -4, vertical: -4),
                            );
                          }).toList(),
                        ),
                      if (isTeleConsultation)
                        Column(
                          children: availableServices!.map((services) {
                            return CheckboxListTile(
                              dense: true,
                              value: selectedServiceByTele == services,
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value != null && value) {
                                    selectedServiceByTele = services;
                                    selectedService = selectedServiceByTele;
                                    isTeleConsultation = false;
                                    //Navigator.pop(context);
                                  } else {
                                    selectedServiceByTele =
                                        new AvailableServices();
                                    selectedService = selectedServiceByTele;
                                  }
                                });
                              },
                              title: Text(
                                "${services.serviceName ?? ""} (${services.serviceType ?? ""})",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black,
                                ),
                              ),
                              activeColor: ArgonColors.blueApp,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              tileColor: Colors.white,
                              visualDensity:
                                  VisualDensity(horizontal: -4, vertical: -4),
                            );
                          }).toList(),
                        ),

                      if (!isListShow && !isTeleConsultation)
                        //if(selectedConsultant!=null)
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isWalkinConsultation) {
                                  isListShow = true;
                                } else {
                                  //_scaffoldKey.currentState?.openEndDrawer();
                                  isTeleConsultation = true;
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.lightBlue[50],
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: ArgonColors.primary, // Border color
                                  width: 2, // Border thickness
                                ),
                              ),
                              child: Text(
                                isWalkinConsultation
                                    ? "${selectedServiceByWalkin.serviceName ?? ""} (${selectedServiceByWalkin.serviceType ?? ""})"
                                    : "${selectedServiceByTele.serviceName ?? ""} (${selectedServiceByTele.serviceType ?? ""})",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: ArgonColors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 20),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.center,
                      //   children: [
                      //     Container(
                      //       //width: 150,
                      //       decoration: BoxDecoration(
                      //         color: ArgonColors.primary,
                      //         borderRadius: BorderRadius.circular(25),
                      //       ),
                      //       child: ElevatedButton(
                      //         style: ElevatedButton.styleFrom(
                      //             backgroundColor: ArgonColors.primary,
                      //             elevation: 0),
                      //         onPressed: () {
                      //           /* String serviceId =
                      //               selectedService.serviceId ?? "0";
                      //           if (serviceId == "0") {
                      //             Utils.showToastMessage(
                      //                 'Please select service');
                      //           } else {*/
                      //           setState(() {
                      //             pendingAmount =
                      //                 (selectedService!.rate ?? 0.0).toDouble();
                      //             paymentController.text =
                      //                 pendingAmount.toString();
                      //             updatedPendingAmount = pendingAmount;
                      //           });
                      //           _validateBeforePayment();
                      //           //showAcceptPaymentDialog(context);
                      //           //}
                      //         },
                      //         child: Text(
                      //           localText.payNow,
                      //           style: const TextStyle(
                      //             fontWeight: FontWeight.bold,
                      //             fontSize: 14,
                      //             color: ArgonColors.white,
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //     SizedBox(width: 15.sp),
                      //     Container(
                      //       // width: 150,
                      //       decoration: BoxDecoration(
                      //         color: ArgonColors.primary,
                      //         borderRadius: BorderRadius.circular(25),
                      //       ),
                      //       child: ElevatedButton(
                      //         style: ElevatedButton.styleFrom(
                      //             backgroundColor:
                      //                 ArgonColors.primary /*Colors.blue*/,
                      //             // minimumSize: Size(160.0, 40.0),
                      //             elevation: 0),
                      //         onPressed: () {
                      //           _validate();
                      //         },
                      //         child: Text(
                      //           localText.payLater,
                      //           style: const TextStyle(
                      //             fontWeight: FontWeight.bold,
                      //             fontSize: 14,
                      //             color: ArgonColors.white,
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      // SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            )),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: ArgonColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.primary, elevation: 0),
                    onPressed: () {
                      setState(() {
                        pendingAmount =
                            (selectedService!.rate ?? 0.0).toDouble();
                        paymentController.text = pendingAmount.toString();
                        updatedPendingAmount = pendingAmount;
                      });
                      _validateBeforePayment();
                    },
                    child: Text(
                      localText.payNow,
                      style: const TextStyle(
                        fontWeight: FontWeight.normal,
                        fontSize: 12,
                        color: ArgonColors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: ArgonColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.primary, elevation: 0),
                    onPressed: () {
                      _validate();
                    },
                    child: Text(
                      localText.payLater,
                      style: const TextStyle(
                        fontWeight: FontWeight.normal,
                        fontSize: 12,
                        color: ArgonColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodButtonContent(IconData icon, String label) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.yellow,
          size: 17.sp,
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: ArgonColors.black,
            //selectedPeriod == label ? ArgonColors.white : ArgonColors.black,
          ),
        ),
      ],
    );
  }

  bool flagBookedAppoinmentAlert = false;

  void showAppointmentSuccessDialog(BuildContext context, var dialogMsg) {
    flagBookedAppoinmentAlert = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        final localText = AppLocalizations.of(context)!;
        return PopScope(
            canPop: false, // ❌ disables back button closing
            onPopInvokedWithResult: (didPop, result) {
              // This will not close dialog even if back is pressed
              // You can log or ignore it if needed
            },
            child: AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              contentPadding: EdgeInsets.all(15),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.55,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle,
                        color: ArgonColors.green, size: 30),
                    SizedBox(height: 12),
                    Text(
                      localText.success,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: ArgonColors.green,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Your appointment has been $dialogMsg successfully!",
                      style: TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    TextButton(
                      onPressed: () {
                        flagBookedAppoinmentAlert = false;
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(
                            context, 1); // Return 1 to trigger refresh
                      },
                      child: Text(
                        localText.ok,
                        style: TextStyle(
                          fontSize: 15,
                          color: ArgonColors.primary,
                          //fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ));
      },
    );
  }

  Widget _buildConsultationButton({
    required bool selected,
    required IconData icon,
    required String price,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: /* selected ? ArgonColors.primary :*/
            ArgonColors.white,
        //padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: BorderSide(
            color: selected
                ? ArgonColors.primary // Border color when selected
                : ArgonColors.white, // Default border color
            width: 2, // Thickness of the border
          ),
        ),
      ),
      onPressed: onPressed,
      child: Container(
        width: 108.w,
        height: 140.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            //if (label != "Walk-in Consultation") SizedBox(height: 20.sp),
            SizedBox(height: 20.sp),
            Container(
              width: 30.sp,
              height: 30.sp,
              decoration: BoxDecoration(
                color: ArgonColors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: ArgonColors.black.withOpacity(0.2),
                    blurRadius: 4.0,
                    spreadRadius: 1.0,
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: ArgonColors.black,
                size: 17,
              ),
            ),
            SizedBox(height: 10.sp),
            Text(
              price,
              style: TextStyle(
                fontSize: 12,
                color: /*selected ? ArgonColors.white : */ ArgonColors.black,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: /*selected ? ArgonColors.white : */ ArgonColors.black,
              ),
            ),
            SizedBox(height: 20.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodButton(
      BuildContext context, String period, IconData icon, List<dynamic> slots) {
    /* if (selectedDate != DateTime.now()) {
      setState(() {
        selectedPeriod = "Morning";
      });
    }*/
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: /* slots.isNotEmpty && selectedPeriod == period
            ? ArgonColors.primary
            :*/
            slots.isNotEmpty ? Colors.lightBlue[50] : Colors.grey.shade300,
        padding: EdgeInsets.symmetric(vertical: 8.sp, horizontal: 16.sp),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: BorderSide(
            color: slots.isNotEmpty
                ? selectedPeriod == period
                    ? ArgonColors.primary // Border color when selected
                    : Colors.lightBlue.shade50
                : Colors.grey.shade300, // Default border color
            width: 2, // Thickness of the border
          ),
        ),
      ),
      onPressed: /*slots.isNotEmpty
          ? */
          () => selectPeriod(context, period, false, false) /*: null*/,
      child: _buildPeriodButtonContent(icon, period),
    );
  }

  Widget _buildSelectedPeriodButtonSingle(BuildContext context, String period) {
    IconData icon = period == morning
        ? Icons.sunny_snowing
        : period == afternoon
            ? Icons.sunny
            : Icons.mode_night;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.lightBlue[50],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: BorderSide(
            color: selectedPeriod == period
                ? ArgonColors.primary // Border color when selected
                : Colors.lightBlue.shade200, // Default border color
            width: 2, // Thickness of the border
          ),
        ),
      ),
      onPressed: () => selectPeriod(context, period, false, false),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.yellow,
            size: 17,
          ),
          const SizedBox(width: 5),
          Text(
            period,
            style: TextStyle(
              fontSize: 12,
              color: ArgonColors.black,
              //selectedPeriod == label ? ArgonColors.white : ArgonColors.black,
            ),
          ),
        ],
      ),
    );
  }

  /* Widget _buildSelectedPeriodButton(BuildContext context, String period) {
    IconData icon = period == "Morning"
        ? Icons.sunny_snowing
        : period == "Afternoon"
        ? Icons.sunny
        : Icons.mode_night;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:  Colors.lightBlue.shade200,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: BorderSide(
            color: (selectedPeriod == period)
                ? ArgonColors.primary // Border color when selected
                : Colors.lightBlue.shade200, // Default border color
            width: 2, // Thickness of the border
          ),
        ),
      ),
      onPressed: () => selectPeriod(context, period, false, false),
      child: _buildPeriodButtonContent(icon, period),
    );
  }


  */
  Widget base64ToImage(String base64String, var _width, var _height) {
    try {
      /*//var bytes = base64Decode(base64String);
    base64String = '';
    var bytes = base64Decode(base64String);*/
      // Only return Image.memory if base64String is not empty
      if (base64String.isNotEmpty) {
        return /* Image.memory(
        bytes,
        width: _width,
        height: _height,
        fit: BoxFit.cover,
      );*/
            Container(
          alignment: Alignment.centerLeft,
          width: _width,
          height: _height,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: MemoryImage(base64Decode(base64String)),
              fit: BoxFit.cover,
            ),
          ),
        );
      } else {
        // Return a default widget if base64String is empty
        return (selectedPatient != null &&
                selectedPatient?.gender != null &&
                selectedPatient!.gender!.isNotEmpty)
            ? Image.asset(
                fit: BoxFit.cover,
                width: _width,
                height: _height,
                (int.parse(selectedPatient?.age ?? '0') < 5)
                    ? 'assets/img/profile_children.png'
                    : ((selectedPatient?.gender == 'Female' ||
                            selectedPatient?.gender == 'F')
                        ? 'assets/img/female_icon.png'
                        : 'assets/img/male_icon.png'),
              )
            : Container() as Widget;
      }
    } catch (e) {
      print('error in view UPI QR Code : $e');
      // Return an empty Container as fallback widget
      return Container();
    }
  }
}
