import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animated_button/flutter_animated_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:home_widget/home_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Controller/AppointmentController.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointments.dart';
import 'package:outpatient_department/Model/Appointment/UploadAttachment.dart';
import 'package:outpatient_department/Model/clinic/ClinicDetailsResponse.dart';
import 'package:outpatient_department/Model/clinic/select_clinic_response.dart';
import 'package:outpatient_department/screens/appointment/appointment_screen.dart';
import 'package:outpatient_department/screens/appointment/consultation_record_screen.dart';
import 'package:outpatient_department/screens/appointment/consultation_view_manual.dart';
import 'package:outpatient_department/screens/clinic/clinic_list.dart';
import 'package:outpatient_department/screens/patient/add_patient_screen.dart';
import 'package:outpatient_department/screens/patient/patientList_screen.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import '../../Controller/BillController.dart';
import '../../Controller/clinic_controller.dart';
import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Controller/profile_controller.dart';
import '../../Controller/search_patient_controller.dart';
import '../../Model/Appointment/CancelAppointment.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Bill/MakeBillPaymentResponse.dart';
import '../../Model/Bill/PrintBillResponse.dart';
import '../../Model/Bill/ViewBillingDetailsResponse.dart';
import '../../Model/Login/VerifyOTPResponse.dart';
import '../../Model/patient/search_patient.dart';
import '../../Model/profile/profile_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/refresh_notifier.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/NoDataWidget.dart';
import '../../widgets/PDFViewerUsingToken.dart';
import '../../widgets/PdfViewer.dart';
import '../../widgets/TeleConsultPopup.dart';
import '../../widgets/qr_code.dart';
import '../../widgets/searchbar.dart';
import '../abha/abha_screen.dart';
import '../account_screen.dart';
import '../appointment/appoinment_details_screen.dart';
import '../appointment/consultation_photo.dart';
import '../appointment/doctor_note_analyser.dart';
import '../appointment/view_consultation.dart';
import '../chat_bot/chat_bot_screen.dart';
import '../consultation/consultation_manual.dart';
import '../consultationVMP/ConsultationMainScreen.dart';
import '../notification/notifications.dart';
import 'dart:io' as io;
import 'package:path/path.dart' as path;

class HomeTodayVisitScreen extends StatefulWidget {
  const HomeTodayVisitScreen({super.key});

  @override
  State<HomeTodayVisitScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeTodayVisitScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isAnimated = false;
  List<String> filterOptions = ['Teleconsult', 'Completed', 'Paid', 'Unpaid'];
  AppointmentData? getAppointmentData;

  // File? _selectedImage;
  List<File> _selectedImages = [];
  bool isAppointmentListNotEmpty = false;

  List<Appointments>? appointmentList = [];
  List<Appointments>? filteredList = [];

  late Future<Response?>? sampleDataFuture;

  final box = GetStorage();

  List<String> selectedFilters = [];

  TextEditingController paymentController = TextEditingController();
  String selectedPaymentMode = 'Cash'; // Default value
  double totalAmount = 0.00;
  num pendingAmount = 0.00;
  num updatedPendingAmount = 0.0;

  List<String> paymentModes = [];
  String? userTypeId;

  Appointments? selected;
  final TextEditingController menuController = TextEditingController();

  bool searchFlag = false;
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool iABDMEnabled = false;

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

  void _showMultiSelectPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter dialogSetState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title Section
                    Center(
                      child: Text(
                        "Select Filters",
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    // Filter Options Section
                    Column(
                      children: filterOptions.map((option) {
                        final isSelected = selectedFilters.contains(option);
                        return SizedBox(
                          //height: 50,
                          child: CheckboxListTile(
                            contentPadding:
                                EdgeInsets.zero, // Removes extra space
                            dense: true,
                            title: Text(
                              option,
                              style: TextStyle(fontSize: 12),
                            ),
                            value: isSelected,
                            onChanged: (bool? value) {
                              dialogSetState(() {
                                if (value == true &&
                                    !selectedFilters.contains(option)) {
                                  selectedFilters.add(option);
                                } else if (value == false &&
                                    selectedFilters.contains(option)) {
                                  selectedFilters.remove(option);
                                }
                              });
                            },
                            activeColor: ArgonColors.primary,
                            // Color for the checkbox when selected
                            checkColor: ArgonColors
                                .white, // Color for the checkmark (inside the box)
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            /*setState(() {
                              selectedFilters = [];
                            });*/
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ArgonColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                                color: ArgonColors.primary, fontSize: 12),
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        ElevatedButton(
                          onPressed: () {
                            applyFilters();
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ArgonColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Apply',
                            style: TextStyle(
                                color: ArgonColors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _getRefreshToken() async {
    if (await Utils.isConnected()) {
      setState(() {
        _isLoading = true;
      });
      // bool _isLoading = true;
      // Utils.onLoading(context);

      ClinicController clinicController = ClinicController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await clinicController.getRefreshToken(token ?? '');

        if (response != null) {
          SelectClinicResponse selectClinicResponse =
              SelectClinicResponse.fromJson(response.data);

          if (selectClinicResponse.sCode == 200) {
            //Navigator.pop(context);
            // _isLoading = false;
            String clinicResponse = jsonEncode(response.data);
            box.write(Constant.clinicTokenResponse, clinicResponse);
          } else {}
        } else {
          print(response);
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print(e);
      } finally {
        /*if (!mounted) return; // exit if the widget is gone
        if (_isLoading) {
          Navigator.pop(context);
        }*/
        getProfile();
      }
    } else {
      setState(() {
        _isLoading = false;
      });
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> getProfile() async {
    box.write(Constant.profileResponse, '');
    if (await Utils.isConnected()) {
      setState(() {
        _isLoading = true;
      });
      // bool _isLoading = true;
      //Utils.onLoading(context);
      ProfileController profileController = ProfileController();
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      try {
        final response = await profileController
            .getProfileDetails(selectClinicResponse?.sData?.sAuthToken);
        if (response != null) {
          ProfileResponse? profileResponse =
              ProfileResponse.fromJson(response.data);
          if (profileResponse?.sCode == 200) {
            //Navigator.pop(context);
            // _isLoading = false;
            setState(() {
              profileResponse;
              String loginResponse = jsonEncode(response.data);
              box.write(Constant.profileResponse, loginResponse);
            });
          } else {}
        } else {}
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print(e);
      } finally {
        _getAppointments();
      }
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  final _widgetChannel = MethodChannel('com.medixcelconnect/widget');

  Future<void> _getAppointments() async {
    if (await Utils.isConnected()) {
      setState(() {
        _isLoading = true;
      });

      var profileResponse = box.read(Constant.profileResponse);
      var staff_id = '';
      if (profileResponse != null && profileResponse != '') {
        ProfileResponse profileData =
            ProfileResponse.fromJson(json.decode(profileResponse));
        staff_id = profileData.sData?.sUserProfileDetails?.iStaffID ?? '';
      }
      print(
          "staff_id $staff_id  ${DateFormat('yyyy-MM-dd').format(DateTime.now())}");

      Map<String, dynamic> data = {
        "staff_id": staff_id,
        "from_date": DateFormat('yyyy-MM-dd').format(DateTime.now()),
        "to_date": DateFormat('yyyy-MM-dd').format(DateTime.now()),
      };

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();

      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response =
            await appointmentcontroller.getAppointments(data, token);

        if (response != null) {
          GetAppointments appointments =
              GetAppointments.fromJson(response.data);

          if (appointments.sCode == 200) {
            setState(() {
              appointmentList = appointments.sData!.appointments ?? [];
              for (var patient in appointmentList!) {
                if (patient.name != null && patient.name!.isNotEmpty) {
                  patient.name = patient.name!
                      .split(' ')
                      .map((word) => word.isNotEmpty
                          ? word[0].toUpperCase() + word.substring(1)
                          : '')
                      .join(' ');
                }
              }
              filteredList = appointmentList;
              isAppointmentListNotEmpty = appointmentList!.isNotEmpty;
            });

            // Save doctor and clinic
            await HomeWidget.saveWidgetData<String>(
                'doctor_name', Constant.doctorname);
            await HomeWidget.saveWidgetData<String>(
                'clinic_name', Constant.clinicName);
            await HomeWidget.saveWidgetData<int>(
                'appointment_count', appointmentList!.length);

            // Save each appointment
            for (int i = 0; i < appointmentList!.length; i++) {
              var appt = appointmentList?[i];

              String name = appt?.name ?? 'Unknown';
              String age = appt?.age?.toString() ?? '';
              String gender = appt?.gender ?? '';
              String serviceType = appt?.serviceType ?? '';
              String service = appt?.service ?? '';
              String time = appt?.time ?? '';
              String date = appt?.date ?? '';
              num isCompleted = appt?.isServiceCompleted ?? 0;
              num teleType = appt?.teleconsultationTypeId ?? 0;
              String pendingAmount = appt?.pendingAmount?.toString() ?? '';
              if (time.isNotEmpty) {
                try {
                  DateTime parsed = DateFormat("hh:mm a").parse(time);
                  time = DateFormat("HH:mm").format(parsed);
                } catch (e) {
                  // fallback if already in HH:mm
                }
              }
              await HomeWidget.saveWidgetData<String>(
                'appointment${i + 1}_tele',
                teleType.toString(),
              );
              await HomeWidget.saveWidgetData<String>(
                  'appointment${i + 1}_pendingAmount', pendingAmount);
              await HomeWidget.saveWidgetData<String>(
                  'appointment${i + 1}_time', time);
              await HomeWidget.saveWidgetData<String>(
                  'appointment${i + 1}_date', date);

              await HomeWidget.saveWidgetData<String>(
                'appointment${i + 1}_name',
                '$name (${gender.isNotEmpty ? gender[0] : ''}/$age)',
              );
              await HomeWidget.saveWidgetData<String>(
                'appointment${i + 1}_info',
                '$service ($serviceType)',
              );

              await HomeWidget.saveWidgetData<String>(
                'appointment${i + 1}_status',
                isCompleted == 1 ? 'done' : 'pending',
              );
            }

            // Update the widget
            await HomeWidget.updateWidget(androidName: 'MyWidgetProvider');
            try {
              await _widgetChannel.invokeMethod('refreshWidgetList');
            } on PlatformException catch (e) {
              print('Failed to refresh widget list: ${e.message}');
            }
          } else {
            Utils.showToastMessage('${appointments.sMessage}');
          }
        } else {
          print(response);
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print(e);
      } finally {
        setState(() {
          refreshNotifier.value = false; // Reset notifier
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoading = false;
      });
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _makeBillPayment(String? id) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      String paymentMode = "0";
      if (selectedPaymentMode == "Cash") {
        paymentMode = "1";
      } else if (selectedPaymentMode == "Card") {
        paymentMode = "2";
      } else if (selectedPaymentMode == "UPI") {
        paymentMode = "4";
      }

      Map<String, dynamic> data = {
        "payment_date": DateFormat("yyyy-MM-dd").format(DateTime.now()), //
        "payment_mode": paymentMode, //
        "payment_amount": paymentController.text ?? "0",
        "payment_note": ""
      };

      BillController controller = BillController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await controller.addBillPayment(data, token, id ?? "");

        if (response != null) {
          MakeBillPaymentResponse billPaymentResponse =
              MakeBillPaymentResponse.fromJson(response.data);

          if (billPaymentResponse.sCode == 200) {
            _getAppointments();

            Navigator.pop(context);
          }

          Utils.showToastMessage('${billPaymentResponse.sMessage}');
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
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

  void showAcceptPaymentDialog(BuildContext context, String? id) {
    updatedPendingAmount = pendingAmount;
    final localText = AppLocalizations.of(context)!;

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
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return SingleChildScrollView(
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ArgonColors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(localText.acceptPayment,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: ArgonColors.black)),
                          SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          localText.paymentMode,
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          localText.amount,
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
                                          hintStyle: TextStyle(fontSize: 12),
                                          hintText: localText.enterPayment,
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          localText.pendingAmount,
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
                                            style: TextStyle(fontSize: 12)),
                                      ),
                                    ),
                                  ],
                                ),
                                /*if(selectedPaymentMode == "UPI")
                                  SizedBox(height: 20),*/

                                if (selectedPaymentMode == "UPI" &&
                                    Constant.qrCode != '')
                                  Padding(
                                    padding: EdgeInsets.only(top: 20),
                                    child: Center(
                                      child: generateQrCodeWidget(
                                        amount: double.tryParse(
                                                paymentController.text
                                                    .toString()) ??
                                            0.0,
                                      ),
                                    ), /*Center(
                                      child: Utils.base64ToImage(Constant.qrCode),
                                    ),*/
                                  )
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  _makeBillPayment(id);
                                  // Navigator.of(context).pop();
                                },
                                child: Text(
                                  localText.collect,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    //  fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ArgonColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              )),
        );
      },
    );
  }

  Future<List<Appointments>> filterAppointments() async {
    if (selectedFilters.isEmpty) {
      return List.from(appointmentList ?? []);
    } else {
      // Prepare flags based on selected filters
      bool filterTeleconsult = selectedFilters.contains('Teleconsult');
      bool filterCompleted = selectedFilters.contains('Completed');
      bool filterPaid = selectedFilters.contains('Paid');
      bool filterUnpaid = selectedFilters.contains('Unpaid');

      List<Appointments> filteredAppointments =
          (appointmentList ?? []).where((appointment) {
        bool matches = true;

        // Apply Teleconsult condition
        if (filterTeleconsult) {
          matches = matches && (appointment.teleconsultationTypeId == 1);
        }

        // Apply Completed condition
        if (filterCompleted) {
          matches = matches && (appointment.isServiceCompleted == 1);
        }

        // Apply Paid / Unpaid condition
        if (filterPaid && filterUnpaid) {
          // both selected → no filter needed (show all)
        } else if (filterPaid) {
          matches = matches && (appointment.pendingAmount == 0);
        } else if (filterUnpaid) {
          matches = matches && (appointment.pendingAmount != 0);
        }

        return matches;
      }).toList();

      return filteredAppointments;
    }
  }

/*
  Future<List<Appointments>> filterAppointments() async {
    if (selectedFilters.isEmpty) {
      return List.from(appointmentList ?? []);
    } else {
      final filters = <bool Function(Appointments)>[];

      if (selectedFilters.contains('Teleconsult')) {
        filters.add((appointment) => appointment.teleconsultationTypeId == 1);
      }
      if (selectedFilters.contains('Completed')) {
        filters.add((appointment) => appointment.isServiceCompleted == 1);
      }
      if (selectedFilters.contains('Paid')) {
        filters.add((appointment) => appointment.pendingAmount == 0);
      }
      if (selectedFilters.contains('Unpaid')) {
        filters.add((appointment) => appointment.pendingAmount != 0);
      }

      List<Appointments> filteredAppointments =
          appointmentList?.where((appointment) {
            return filters.every((filter) => filter(appointment));
          }).toList() ??
              [];

      return filteredAppointments;
    }
  }*/

  void applyFilters() async {
    setState(() {
      appointmentList = filteredList;
    });

    List<Appointments> filteredAppointments = await filterAppointments();

    setState(() {
      appointmentList = filteredAppointments;
    });
  }

  Future<void> _uploadAndSaveAppointmentData(
      BuildContext context, StateSetter setState, num appointmentId) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;

      Utils.onLoading(context);
      String img64 = '';
      List<Map<String, dynamic>> attachments = [];

      for (var image in _selectedImages) {
        String fileName = path.basename(image.path);

        final bytes = io.File(image.path).readAsBytesSync();
        img64 = base64Encode(bytes);

        Map<String, dynamic> attachmentData = {
          "name": "Attachment report for consultation",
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

          if (attachment.sCode == 200) {
            setState(() {
              _selectedImages.clear();
            });
            Navigator.pop(context);
          }
          Utils.showToastMessage('${attachment.sMessage}');
        } else {
          // Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        // Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        //if(_isLoading){
        Navigator.pop(context);
        //  }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _cancelAppointments(num appointmentId, String reason) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "appointment_id": appointmentId,
        "cancellation_reason": reason
      };

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response =
            await appointmentcontroller.cancelAppointment(data, token);

        if (response != null) {
          CancelAppointment appointment =
              CancelAppointment.fromJson(response.data);
          print('Cancel Appointment $appointment');

          Utils.showToastMessage('${appointment.sMessage}');
          if (appointment.sCode == 200) {
            Navigator.pop(context);
            _getAppointments();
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
        Navigator.pop(context);
        //  }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final double availableHeight = MediaQuery.of(context).size.height;
    return Stack(
      children: [
        Scaffold(
          resizeToAvoidBottomInset: true,
          body: Padding(
            padding: const EdgeInsets.all(0.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (Constant.searchFlag)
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
                        Constant.searchFlag = value!;
                      });
                    },
                  ),
                //SizedBox(height: 10.sp),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      /*borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40.0),
                        topRight: Radius.circular(40.0),
                      ),*/
                    ),
                    child: _isLoading
                        // If data is loading, show the buffering indicator
                        ? Center(
                            child: CircularProgressIndicator(),
                          )
                        : ((appointmentList == null ||
                                    appointmentList!.isEmpty) &&
                                !_isLoading)
                            // If no appointments, show "no visit today" message
                            ? SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.7,
                                  child: Center(
                                    child: NoDataWidget(
                                      image: Constant.appointmentNoDataImage,
                                      title: "No appointments today",
                                      subtitle: "Plan for busy future!",
                                    ),
                                  ),
                                ),
                              )

                            /*NoDataWidget(
                                image: Constant.appointmentNoDataImage,
                                title: "No appointments today",
                                subtitle: "Plan for busy future!",
                              )*/
                            // If there are appointments, show the list
                            : ListView.builder(
                                padding: const EdgeInsets.all(6.0),
                                itemCount: appointmentList!.length,
                                itemBuilder: (context, index) {
                                  final appointment = appointmentList![index];
                                  Color appointmentColor;
                                  Border appointmentBorder;
                                  BoxShadow boxShadow;
                                  bool showTick = false;

                                  appointment.age =
                                      ((appointment.age ?? 0).toInt().abs()) %
                                          1000;

                                  DateTime currentTime = DateTime.now();
                                  DateTime todayAtCurrentTime = DateTime(
                                    currentTime.year,
                                    currentTime.month,
                                    currentTime.day,
                                    currentTime.hour,
                                    currentTime.minute,
                                  );

                                  DateTime next15Minutes = todayAtCurrentTime
                                      .add(Duration(minutes: 15));

                                  String appointmentTimeString =
                                      appointment.time!;
                                  DateTime appointmentTime = DateFormat('HH:mm')
                                      .parse(appointmentTimeString);

                                  DateTime appointmentDate =
                                      DateFormat('yyyy-MM-dd')
                                          .parse(appointment.date!);

                                  appointmentTime = DateTime(
                                    appointmentDate.year,
                                    appointmentDate.month,
                                    appointmentDate.day,
                                    appointmentTime.hour,
                                    appointmentTime.minute,
                                  );

                                  if (appointment.isServiceCompleted == 1) {
                                    appointmentColor = Colors.grey[200]!;
                                    appointmentBorder = Border.all(
                                      color: Colors.grey[100]!,
                                      width: 1.5,
                                    );
                                    showTick = true;
                                    boxShadow = BoxShadow(
                                      color: Colors.grey.withOpacity(0.1),
                                      blurRadius: 8.0,
                                      offset: Offset(0, 3),
                                    );
                                  } else if ((appointmentTime.isAtSameMomentAs(
                                              todayAtCurrentTime) ||
                                          appointmentTime
                                              .isAfter(todayAtCurrentTime)) &&
                                      (appointmentTime.isAtSameMomentAs(
                                              next15Minutes) ||
                                          appointmentTime
                                              .isBefore(next15Minutes))) {
                                    appointmentColor = Colors.transparent;
                                    appointmentBorder = Border.all(
                                      color: Colors.grey[500]!,
                                      width: 1.5,
                                    );
                                    showTick = false;
                                    boxShadow = BoxShadow(
                                      color: Colors.grey.withOpacity(0.1),
                                      blurRadius: 8.0,
                                      offset: Offset(0, 3),
                                    );
                                  } else {
                                    appointmentColor = Colors.transparent;
                                    appointmentBorder = Border.all(
                                      color: Colors.transparent,
                                      width: 1.5,
                                    );
                                    showTick = false;
                                    boxShadow = BoxShadow(
                                      color: Colors.grey.withOpacity(0.1),
                                      blurRadius: 8.0,
                                      offset: Offset(0, 3),
                                    );
                                  }

                                  return Column(
                                    children: [
                                      if (index == 0)
                                        Row(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10.0,
                                                      horizontal: 5.0),
                                              child: Text(
                                                "Today",
                                                style: TextStyle(
                                                  fontSize: 14.0.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: ArgonColors.blueApp,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      GestureDetector(
                                        onLongPress: () {
                                          _selectedImages.clear();
                                          _showAppointmentOptions(
                                              context, appointment);
                                        },
                                        onTap: () async {
                                          setState(() {
                                            getAppointmentData = null;
                                          });

                                          if (userTypeId != "5") {
                                            if (appointment
                                                    .isServiceCompleted ==
                                                1) {
                                              await _fetchGetAppointmentData(
                                                  appointment.appointmentId
                                                      .toString());

                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        ConsultationMainScreen(
                                                            appointment:
                                                                appointment,
                                                            appointmentData:
                                                                getAppointmentData)),
                                              );
                                            } else {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        ConsultationMainScreen(
                                                            appointment:
                                                                appointment,
                                                            appointmentData:
                                                                getAppointmentData)),
                                              );
                                            }
                                          }
                                        },
                                        /* {
                                          if (userTypeId != "5") {
                                            if (appointment
                                                    .isServiceCompleted ==
                                                1) {
                                              setState(() {
                                                getAppointmentData = null;
                                              });

                                              await _fetchGetAppointmentData(
                                                  appointment.appointmentId
                                                      .toString());

                                              if (getAppointmentData != null &&
                                                  getAppointmentData
                                                          ?.consultationType ==
                                                      "Data added through uploading attachments") {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          ConsultationPhotoScreen(
                                                            appointment:
                                                                appointment,
                                                            getAppointmentData:
                                                                getAppointmentData,
                                                          )),
                                                );
                                              } else {
                                                */ /*Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ManualViewConsultationScreen(
                                                  appointment:
                                                  appointment,
                                                ),
                                          ));*/ /*

                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          ConsultationManualPage(
                                                        appointment:
                                                            appointment,
                                                        getAppointmentData:
                                                            getAppointmentData,
                                                      ),
                                                    ));
                                                */ /* Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ConsultationManualPage(
                                                  appointment:
                                                  appointment,
                                                ),
                                          ));*/ /*
                                              }
                                            } else {
                                              Utils.navigateToConsultation(
                                                  context, appointment);
                                            }
                                          }
                                        },*/
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 5.0, vertical: 3.0),
                                          padding: const EdgeInsets.all(10.0),
                                          decoration: BoxDecoration(
                                            color: appointmentColor,
                                            borderRadius:
                                                BorderRadius.circular(15.0),
                                            border: appointmentBorder,
                                            boxShadow: [boxShadow],
                                          ),
                                          child: Column(
                                            children: [
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                // ✅ Centers children vertically
                                                children: [
                                                  SizedBox(width: 5.0.sp),

/*
                                              Center(
                                                child: Transform.scale(
                                                  scaleY: 1.5, // ⬅️ increase this to stretch vertically (1.0 = normal)
                                                  child: Text(
                                                    appointment.time ?? '',
                                                    style: TextStyle(
                                                      fontSize: 22.sp,
                                                      fontWeight: FontWeight.w500,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                ),
                                              ),
*/

                                                  Center(
                                                    child: Text(
                                                      appointment.time ?? '',
                                                      style: TextStyle(
                                                        fontSize: 22.sp,
                                                        // ✅ Increased size for emphasis
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Colors.black87,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 10.0.sp),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        // Patient name, gender, age, videocam
                                                        Row(
                                                          children: [
                                                            Expanded(
                                                              child: Row(
                                                                children: [
                                                                  if (appointment
                                                                              .name !=
                                                                          null &&
                                                                      appointment
                                                                          .name!
                                                                          .isNotEmpty)
                                                                    Flexible(
                                                                      child:
                                                                          InkWell(
                                                                        child:
                                                                            Text(
                                                                          appointment.name ??
                                                                              '',
                                                                          style:
                                                                              TextStyle(
                                                                            fontSize:
                                                                                12,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                          ),
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          maxLines:
                                                                              2,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  SizedBox(
                                                                      width: 5.0
                                                                          .sp),
                                                                  if ((appointment.gender !=
                                                                              null &&
                                                                          appointment
                                                                              .gender!
                                                                              .isNotEmpty) ||
                                                                      (appointment.age !=
                                                                              null &&
                                                                          appointment.age.toString() !=
                                                                              "0"))
                                                                    Text(
                                                                      '(${(appointment.gender != null && appointment.gender!.isNotEmpty) ? '${appointment.gender!.substring(0, 1)}' : ''}${((appointment.gender != null && appointment.gender!.isNotEmpty) && ((appointment.age != null && appointment.age.toString() != '' && appointment.age.toString() != '0'))) ? '/' : ''}${(appointment.age != null && appointment.age.toString() != '' && appointment.age.toString() != '0') ? appointment.age : ''}${appointment.ageType == 'Years' ? '' : appointment.ageType ?? ''})',
                                                                      style:
                                                                          TextStyle(
                                                                        fontSize:
                                                                            10,
                                                                        color: Colors
                                                                            .grey[600],
                                                                      ),
                                                                    ),
                                                                  SizedBox(
                                                                      width:
                                                                          5.0),
                                                                  if (appointment
                                                                          .teleconsultationTypeId ==
                                                                      1)
                                                                    /* GestureDetector(
                                                                      onTap:
                                                                          () async {
                                                                        setState(
                                                                            () {
                                                                          getAppointmentData =
                                                                              null;
                                                                        });

                                                                        await _fetchGetAppointmentData(appointment
                                                                            .appointmentId
                                                                            .toString());
                                                                        if (getAppointmentData !=
                                                                            null) {
                                                                          */ /*showDialog(
                                                                          context: context,
                                                                          builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!,),
                                                                        );*/ /*
                                                                          Navigator
                                                                              .push(
                                                                            context,
                                                                            MaterialPageRoute(
                                                                              builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!),
                                                                            ),
                                                                          );
                                                                        } else {
                                                                          Utils.showToastMessage(
                                                                              "No tele-consult details available");
                                                                        }
                                                                      },
                                                                      child:*/
                                                                    Icon(
                                                                      Icons
                                                                          .videocam,
                                                                      color: const Color(
                                                                          0xFF333333),
                                                                      size:
                                                                          12.sp,
                                                                    ),
                                                                  // ),
                                                                ],
                                                              ),
                                                            ),

                                                            // ✅ Tick icon fixed at end of Row
                                                            /*if (showTick)
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .only(
                                                                        left:
                                                                            4.0),
                                                                child: Icon(
                                                                  Icons.check,
                                                                  color:
                                                                      ArgonColors
                                                                          .green,
                                                                  size: 16.sp,
                                                                ),
                                                              ),*/
                                                          ],
                                                        ),

                                                        SizedBox(
                                                            height: 15.0.sp),

                                                        // 💼 SERVICE (left) + 💰 PENDING (right)
                                                        // 💼 SERVICE (left) + SHARE + PENDING + TICK (right column)
                                                        Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            // LEFT → SERVICE NAME
                                                            Expanded(
                                                              child: Text(
                                                                '${appointment.service ?? ''}${(appointment.serviceType != null && appointment.serviceType!.isNotEmpty) ? ' (${appointment.serviceType})' : ''}',
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 11,
                                                                  color: Colors
                                                                          .grey[
                                                                      700],
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ),

                                                            // RIGHT → SHARE + PENDING + TICK (VERTICAL COLUMN)

                                                            /*  Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .end,
                                                              children: [
                                                                // 🔗 SHARE ICON (TOP)
                                                                if (showTick)
                                                                  GestureDetector(
                                                                    onTap:
                                                                        () async {
                                                                      if (appointment.pendingAmount !=
                                                                              '' &&
                                                                          appointment.pendingAmount !=
                                                                              0) {
                                                                        showRightShareOptions(
                                                                            context,
                                                                            appointment.appointmentId!.toString());
                                                                      } else {
                                                                        showShareOptions(
                                                                            context,
                                                                            appointment.appointmentId!.toString());
                                                                     }
                                                                    },
                                                                    child: Icon(
                                                                      Icons
                                                                          .share,
                                                                      color: ArgonColors
                                                                          .primary,
                                                                      size:
                                                                          16.sp,
                                                                    ),
                                                                  ),

                                                                SizedBox(
                                                                    height: 15),

                                                                // 💰 PENDING AMOUNT (CENTER)
                                                                if (appointment
                                                                            .pendingAmount !=
                                                                        '' &&
                                                                    appointment
                                                                            .pendingAmount !=
                                                                        0)
                                                                  GestureDetector(
                                                                    onTap: () {
                                                                      setState(
                                                                          () {
                                                                        pendingAmount =
                                                                            appointment.pendingAmount ??
                                                                                0.0;
                                                                        paymentController.text =
                                                                            pendingAmount.toString();
                                                                      });

                                                                      showAcceptPaymentDialog(
                                                                          context,
                                                                          (appointment.billId ?? 0)
                                                                              .toString());
                                                                    },
                                                                    child: Text(
                                                                      '₹ ${appointment.pendingAmount!}',
                                                                      style:
                                                                          TextStyle(
                                                                        fontSize:
                                                                            10.sp,
                                                                        color: Color(
                                                                            0xFFF5A623),
                                                                        fontWeight:
                                                                            FontWeight.w600,
                                                                      ),
                                                                    ),
                                                                  ),
                                                              ],
                                                            ),*/
                                                          ],
                                                        ),

                                                        /*if (showTick)
                                                          Align(
                                                            alignment: Alignment.centerRight,
                                                            child: Padding(
                                                              padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  left:
                                                                  4.0),
                                                              child: Icon(
                                                                Icons.check,
                                                                color:
                                                                ArgonColors
                                                                    .green,
                                                                size: 16.sp,
                                                              ),
                                                            ),
                                                          ),*/

                                                        SizedBox(
                                                            height: 4.0.sp),
                                                      ],
                                                    ),
                                                  ),
                                                  Column(
                                                    children: [
                                                      (showTick)
                                                          ? Padding(
                                                              padding: EdgeInsets
                                                                  .only(
                                                                      left: 5,
                                                                      right: 5,
                                                                      top: 5,
                                                                      bottom:
                                                                          5),
                                                              child: Icon(
                                                                Icons.check,
                                                                color:
                                                                    ArgonColors
                                                                        .green,
                                                                size: 16.sp,
                                                              ),
                                                            )
                                                          : SizedBox(height: 0),

                                                      SizedBox(height: 0),

                                                      (showTick)
                                                          ? GestureDetector(
                                                              onTap: () async {
                                                                /*if (appointment
                                                                            .pendingAmount !=
                                                                        '' &&
                                                                    appointment
                                                                            .pendingAmount !=
                                                                        0) {
                                                                  showRightShareOptions(
                                                                      context,
                                                                      appointment
                                                                          .appointmentId!
                                                                          .toString());
                                                                } else {
*/
                                                                showShareOptions(
                                                                    context,
                                                                    appointment);

                                                                // }
                                                              },
                                                              child: Padding(
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        left: 5,
                                                                        right:
                                                                            5,
                                                                        top: 5,
                                                                        bottom:
                                                                            5),
                                                                child: Icon(
                                                                  Icons.share,
                                                                  color: ArgonColors
                                                                      .primary,
                                                                  size: 18.sp,
                                                                ),
                                                              ),
                                                            )
                                                          : SizedBox(height: 0),

                                                      GestureDetector(
                                                        onTap: () async {
                                                          if (userTypeId !=
                                                              "5") {
                                                            if (appointment
                                                                    .isServiceCompleted ==
                                                                1) {
                                                              setState(() {
                                                                getAppointmentData =
                                                                    null;
                                                              });

                                                              await _fetchGetAppointmentData(
                                                                  appointment
                                                                      .appointmentId
                                                                      .toString());

                                                              if (getAppointmentData !=
                                                                      null &&
                                                                  getAppointmentData
                                                                          ?.consultationType ==
                                                                      "Data added through uploading attachments") {
                                                                Navigator.push(
                                                                  context,
                                                                  MaterialPageRoute(
                                                                      builder:
                                                                          (context) =>
                                                                              ConsultationPhotoScreen(
                                                                                appointment: appointment,
                                                                                getAppointmentData: getAppointmentData,
                                                                              )),
                                                                );
                                                              } else {
                                                                /*Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ManualViewConsultationScreen(
                                                  appointment:
                                                  appointment,
                                                ),
                                          ));*/

                                                                Navigator.push(
                                                                    context,
                                                                    MaterialPageRoute(
                                                                      builder:
                                                                          (context) =>
                                                                              ConsultationManualPage(
                                                                        appointment:
                                                                            appointment,
                                                                        getAppointmentData:
                                                                            getAppointmentData,
                                                                      ),
                                                                    ));
                                                                /* Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ConsultationManualPage(
                                                  appointment:
                                                  appointment,
                                                ),
                                          ));*/
                                                              }
                                                            } else {
                                                              Utils.navigateToConsultation(
                                                                  context,
                                                                  appointment);
                                                            }
                                                          }
                                                        },
                                                        /*{
                                                          setState(() {
                                                            getAppointmentData =
                                                                null;
                                                          });

                                                          if (userTypeId != "5") {
                                                            if (appointment.isServiceCompleted == 1) {

                                                              await _fetchGetAppointmentData(appointment.appointmentId.toString());

                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                    builder: (context) => ConsultationMainScreen(
                                                                        appointment:
                                                                            appointment,
                                                                        appointmentData:
                                                                            getAppointmentData)),
                                                              );
                                                            } else {
                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                    builder: (context) => ConsultationMainScreen(
                                                                        appointment:
                                                                            appointment,
                                                                        appointmentData:
                                                                            getAppointmentData)),
                                                              );
                                                            }
                                                          }
                                                        },*/
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  left: 5,
                                                                  right: 5,
                                                                  top: 5,
                                                                  bottom: 5),
                                                          child: Icon(
                                                            Icons.forward,
                                                            color: ArgonColors
                                                                .black,
                                                            size: 16.sp,
                                                          ),
                                                        ),
                                                      ),

                                                      SizedBox(height: 0),

                                                      // 💰 PENDING AMOUNT (CENTER)
                                                      (appointment.pendingAmount !=
                                                                  '' &&
                                                              appointment
                                                                      .pendingAmount !=
                                                                  0)
                                                          ? GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  pendingAmount =
                                                                      appointment
                                                                              .pendingAmount ??
                                                                          0.0;
                                                                  paymentController
                                                                          .text =
                                                                      pendingAmount
                                                                          .toString();
                                                                });

                                                                showAcceptPaymentDialog(
                                                                    context,
                                                                    (appointment.billId ??
                                                                            0)
                                                                        .toString());
                                                              },
                                                              child: Padding(
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        left: 5,
                                                                        right:
                                                                            5,
                                                                        top: 5,
                                                                        bottom:
                                                                            5),
                                                                child: Text(
                                                                  '₹ ${appointment.pendingAmount!}',
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize:
                                                                        10.sp,
                                                                    color: ArgonColors
                                                                        .orangeApp,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                                ),
                                                              ),
                                                            )
                                                          : (appointment.net_amount !=
                                                                      '' &&
                                                                  appointment
                                                                          .net_amount !=
                                                                      0)
                                                              ? Padding(
                                                                  padding: EdgeInsets
                                                                      .only(
                                                                          left:
                                                                              5,
                                                                          right:
                                                                              5,
                                                                          top:
                                                                              5,
                                                                          bottom:
                                                                              5),
                                                                  child: Text(
                                                                    '₹ ${appointment.net_amount!}',
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          10.sp,
                                                                      color: ArgonColors
                                                                          .green,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                  ),
                                                                )
                                                              : SizedBox(
                                                                  height: 0),
                                                    ],
                                                  ),
                                                  SizedBox(width: 6.0.sp),
                                                ],
                                              )

                                              /*Row(
                                  children: [
                                    Container(
                                      width: 100,
                                      child: Column(
                                        children: [
                                          if (appointment
                                              .pendingAmount !=
                                              '' &&
                                              appointment
                                                  .pendingAmount !=
                                                  0)
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  pendingAmount =
                                                      appointment!
                                                          .pendingAmount ??
                                                          0.0;
                                                  paymentController
                                                      .text =
                                                      pendingAmount
                                                          .toString();
                                                });

                                                showAcceptPaymentDialog(
                                                    context,
                                                    (appointment.billId ??
                                                        0)
                                                        .toString());
                                              },
                                              child: Padding(
                                                padding:
                                                EdgeInsets.only(
                                                    top: 5,
                                                    bottom: 5),
                                                child: Text(
                                                  'Rs ${appointment.pendingAmount!} Pending',
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    color: Color(
                                                        0xFFF5A623),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          SizedBox(height: 6.0.sp),
                                          if (appointment?.time !=
                                              null &&
                                              appointment!
                                                  .time!.isNotEmpty)
                                            Text(
                                              appointment.time!,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight:
                                                FontWeight.w600,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 5.0.sp),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              if (appointment?.name !=
                                                  null &&
                                                  appointment!.name!
                                                      .isNotEmpty)
                                                Flexible(
                                                  child: InkWell(
                                                    child: Text(
                                                      appointment
                                                          .name ??
                                                          '',
                                                      style:
                                                      TextStyle(
                                                        fontSize:
                                                        12.sp,
                                                        fontWeight:
                                                        FontWeight
                                                            .w600,
                                                      ),
                                                      overflow:
                                                      TextOverflow
                                                          .ellipsis,
                                                      maxLines:
                                                      2, // Ensures single-line display
                                                      softWrap:
                                                      false, // Prevents wrapping
                                                    ),
                                                  ),
                                                ),
                                              SizedBox(width: 5.0.sp),
                                              Text(
                                                '(${(appointment?.gender != null && appointment!.gender!.isNotEmpty) ? '${appointment?.gender?.substring(0, 1)}' : ''}${((appointment?.gender != null && appointment!.gender!.isNotEmpty) && ((appointment?.age != null && appointment!.age.toString() != '' && appointment.age.toString() != '0'))) ? '/' : ''}${(appointment?.age != null && appointment!.age.toString() != '' && appointment.age.toString() != '0') ? appointment?.age : ''}${appointment?.ageType == 'Years' ? '' : appointment?.ageType ?? ''})',
                                                */ /*appointment.gender ?? '',*/ /*
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors
                                                      .grey[600],
                                                ),
                                              ),
                                              SizedBox(width: 5.0),
                                              if (appointment
                                                  .teleconsultationTypeId ==
                                                  1)
                                                Icon(
                                                  Icons.videocam,
                                                  color: Color(
                                                      0xFF333333),
                                                  size: 12.sp,
                                                ),
                                              SizedBox(width: 10.sp),
                                            ],
                                          ),
                                          SizedBox(height: 10.0.sp),
                                          if (appointment?.service !=
                                              null &&
                                              appointment!.service!
                                                  .isNotEmpty)
                                            Text(
                                              appointment.service! +
                                                  '(' +
                                                  appointment
                                                      .serviceType! +
                                                  ')',
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                color:
                                                Colors.grey[600],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 8.0),
                                    if (showTick)
                                      Icon(
                                        Icons.check,
                                        color: ArgonColors.green,
                                        size: 15.sp,
                                      ),
                                  ],
                                ),*/
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                  ),
                ),
              ],
            ),
          ),
        ),
        isAppointmentListNotEmpty
            ? Positioned(
                top: Constant.searchFlag ? 90 : 10,
                right: 5,
                child: IconButton(
                  icon: Icon(
                    Icons.filter_alt_outlined,
                    size: 30,
                    color: selectedFilters.isEmpty
                        ? ArgonColors.primary
                        : ArgonColors.green,
                  ),
                  onPressed: _showMultiSelectPopup,
                ),
              )
            : SizedBox.shrink(),
        /*Positioned(
          bottom: 30,
          right: 30,
          child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatBotScreen()),
              );
            },
            backgroundColor: ArgonColors.primary,
            child: Image.asset(
              'assets/img/robot.png',
              height: 30,
              width: 30,
              color: Colors.white,
            ),
          ),
        ),*/
      ],
    );
  }

  VerifyOtpResponse? verifyOtpResponse;

  //List<Appointments> filteredAppointments = [];
  Patients? selectedAppointment;
  List<Patients> _patientsList = [];
  bool _isLoading = false;
  String? token;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _getProfile();
    userTypeId = box.read(Constant.userTypeId);

    setState(() {
      if (userTypeId != "5") {
        paymentModes = ['Cash', 'Card', 'UPI'];
      } else {
        paymentModes = ['Cash', 'UPI'];
      }
    });

    //_getClinicDetails();
    Constant.searchFlag = false;
    _getRefreshToken();
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);

    // Listen to refreshNotifier and update UI when it changes
    refreshNotifier.addListener(() {
      if (refreshNotifier.value) {
        setState(() {
          _getAppointments(); // Refresh data
        });
        // refreshNotifier.value = false; // Reset notifier
      }
    });
  }

  Future<void> _getProfile() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      //Utils.onLoading(context);
      ProfileController profileController = ProfileController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));

        final response = await profileController
            .getProfileDetails(selectClinicResponse?.sData?.sAuthToken);
        if (response != null) {
          ProfileResponse profileResponse =
              ProfileResponse.fromJson(response.data);
          if (profileResponse?.sCode == 200) {
            //Utils.showToastMessage('${profileResponse.sMessage}');
            // Navigator.pop(context);
            _isLoading = false;
            setState(() {
              iABDMEnabled =
                  profileResponse.sData?.sClinicDetails?.iABDMEnabled ?? false;
            });
          } else {
            print('${profileResponse?.sMessage}');
          }
        } else {
          print(response);
        }
      } catch (e) {
        print(e);
      } finally {
        /* if (!mounted) return; // exit if the widget is gone
        if (_isLoading) {
          Navigator.pop(context);
        }*/
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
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

  void _fetchToken() {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    if (clinicResponse != null) {
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      token = selectClinicResponse.sData!.sAuthToken!;
      _searchPatient(_searchPatientController.text);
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

  /*void _filterAppointments() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _patientsList = sampleAppointments
          .where((appointment) =>
      appointment.name!.toLowerCase().contains(query) ||
          appointment.mobile!.contains(query) ||
          appointment.serviceType!.toLowerCase().contains(query))
          .toList();
    });
  }*/

  void _showAppointmentOptions(BuildContext context, Appointments appointment) {
    num appointmentId = appointment.appointmentId ?? 0;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter updateState) {
            final localText = AppLocalizations.of(context)!;
            return ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              child: Container(
                color: Colors.white,
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(localText.appointmentActions,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: ArgonColors.black)),
                    ListTile(
                      leading:
                          Icon(Icons.upload_file, color: ArgonColors.blueApp),
                      title: Text(localText.rxUploadAndSave,
                          style: TextStyle(fontSize: 12)),
                      onTap: () {
                        _showUploadOptions(context, updateState);
                      },
                    ),
                    // Show selected images
                    if (_selectedImages.isNotEmpty)
                      Column(
                        children: [
                          Wrap(
                            spacing: 10.0,
                            runSpacing: 10.0,
                            children: _selectedImages.map((image) {
                              return Container(
                                margin: EdgeInsets.symmetric(vertical: 10),
                                height: 45.sp,
                                width: 45.sp,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey),
                                  image: DecorationImage(
                                    image: FileImage(image),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: 15,
                                      top: -16,
                                      child: IconButton(
                                        icon: Icon(
                                          Icons.cancel,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          updateState(() {
                                            _selectedImages.remove(
                                                image); // Remove the image from the list
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              _uploadAndSaveAppointmentData(
                                  context, updateState, appointmentId);
                            },
                            child: Text(
                              localText.upload,
                              style: TextStyle(
                                fontSize: 12,
                                color: ArgonColors
                                    .white, /* fontWeight: FontWeight.bold*/
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    Column(
                      children: [
                        if (appointment.isServiceCompleted != 1)
                          ListTile(
                            leading: Icon(Icons.cancel, color: Colors.red),
                            title: Text(localText.cancel,
                                style: TextStyle(fontSize: 12)),
                            onTap: () {
                              showCancelAppointmentDialog(
                                  context, appointmentId);
                            },
                          ),
                        if (appointment.isServiceCompleted != 1)
                          ListTile(
                            leading: Icon(Icons.schedule,
                                color: ArgonColors.blueApp),
                            title: Text(localText.reschedule,
                                style: TextStyle(fontSize: 12)),
                            onTap: () async {
                              final result = await Navigator.of(context)
                                  .push<int>(MaterialPageRoute(
                                      builder: (context) => AppointmentScreen(
                                            appointments:
                                                appointment, // Pass your list of appointments here
                                          )));
                              print('MyHomePage openLogin result: $result');
                              if (result == 1) {
                                _getAppointments();
                              }

                              // _showRescheduleDialog(context);
                              /*Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AppointmentScreen(
                                  appointments:
                                  appointment, // Pass your list of appointments here
                                ),
                              ),
                            )*/
                              ;
                            },
                          ),
                        if (appointment.isServiceCompleted == 1 && iABDMEnabled)
                          ListTile(
                            leading: Image.asset(
                              'assets/img/abha_logo.jpg',
                              height: 30,
                              width: 30,
                            ),
                            title: Text(localText.linkWithAbha,
                                style: TextStyle(fontSize: 12)),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => ABHAScreen()),
                              );
                            },
                          ),
                        if (appointment.isServiceCompleted == 1)
                          ListTile(
                            leading: Image.asset(
                              'assets/img/photo_consultation2.png',
                              height: 30,
                              width: 30,
                            ),
                            title: Text(localText.viewRx,
                                style: TextStyle(fontSize: 12)),
                            onTap: () {},
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    /*
    void openLogin(BuildContext context) async {
      final result = await Navigator.of(context).push<int>(MaterialPageRoute(
          builder: (context) => AppointmentScreen(
           appointments: null,
          )));
      print('MyHomePage openLogin result: $result');
      if (result == 1) {
        appointmentList = null;
        _getAppointments();
      }
    }

     */
  }

  void showCancelAppointmentDialog(BuildContext context, num appointmentId) {
    TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(localText.cancelAppointment,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: ArgonColors.black)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintStyle: TextStyle(fontSize: 12),
                  border: OutlineInputBorder(),
                  hintText: localText.enterYourReasonHere,
                ),
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(localText.cancel,
                  style: TextStyle(color: ArgonColors.primary, fontSize: 15)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ArgonColors.primary,
              ),
              onPressed: () {
                String reason = reasonController.text;
                if (reason.isNotEmpty) {
                  _cancelAppointments(appointmentId, reason);

                  Navigator.pop(context);
                } else {
                  Utils.showToastMessage('Please provide a reason.');
                }
              },
              child: Text(localText.ok,
                  style: TextStyle(color: ArgonColors.white, fontSize: 15)),
            ),
          ],
        );
      },
    );
  }

  void _showUploadOptions(BuildContext context, StateSetter setState) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(localText.uploadRx,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: ArgonColors.black)),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                ListTile(
                  leading: Icon(Icons.camera_alt, color: ArgonColors.blueApp),
                  title:
                      Text(localText.useCamera, style: TextStyle(fontSize: 12)),
                  onTap: () async {
                    Navigator.pop(context);
                    final picker = ImagePicker();
                    final pickedImage =
                        await picker.pickImage(source: ImageSource.camera);
                    if (pickedImage != null) {
                      setState(() {
                        _selectedImages.add(File(pickedImage.path));
                      });
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_library, color: ArgonColors.green),
                  title: Text(localText.chooseFromGallery,
                      style: TextStyle(fontSize: 12)),
                  onTap: () async {
                    Navigator.pop(context);
                    final picker = ImagePicker();
                    final pickedImages = await picker.pickMultiImage();
                    if (pickedImages != null) {
                      setState(() {
                        _selectedImages.addAll(pickedImages
                            .map((pickedImage) => File(pickedImage.path))
                            .toList());
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                localText.cancel,
                style: TextStyle(color: ArgonColors.blueApp, fontSize: 15),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _getBillDetails(String billNo) async {
    if (await Utils.isConnected()) {
      // Show loader ONCE
      Utils.onLoading(context);
      bool _isLoading = true;

      BillController controller = BillController();

      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));

        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await controller.billPrints(token, billNo ?? "0");

        if (response != null) {
          PrintBillResponse billingDetailsResponse =
              PrintBillResponse.fromJson(response.data);

          if (billingDetailsResponse.sCode == 200) {
            String? billContent =
                billingDetailsResponse.sData?.billContent ?? "";

            if (billContent.isNotEmpty) {
              // Close loader BEFORE navigation
              _isLoading = false;

              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PdfViewerPage(
                    base64Data: billContent,
                    title: "Document Viewer",
                  ),
                ),
              );
              return; // <-- PREVENT running finally-pop again
            } else {
              Utils.showToastMessage("Report not available");
            }
          } else {
            Utils.showToastMessage('${billingDetailsResponse.sMessage}');
          }
        } else {
          // Utils.showToastMessage("Unexpected response");
        }
      } catch (e) {
        print(e);
        //Utils.showToastMessage("Something went wrong");
      } finally {
        // Close loader ONLY IF still visible
        if (_isLoading) {
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  void showShareOptions(BuildContext context, Appointments appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: EdgeInsets.all(0),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
              bottomLeft: Radius.circular(0),
              bottomRight: Radius.circular(0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // handle bar
              Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              SizedBox(height: 12),

              // title
              Text(
                "Share",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),

              SizedBox(height: 20),

              // ⭐⭐ HORIZONTAL TILES ⭐⭐
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: _animatedShareTileBottom(
                      title: "Rx",
                      assetIcon: "assets/img/photo_consultation2.png",
                      gradientColors: [Colors.blue, Colors.lightBlueAccent],
                      onTap: () async {
                        Navigator.pop(context);

                        String token =
                            appointment.consultation_report_token ?? "";

                        if (token.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => Pdfviewerusingtoken(
                                token: token,
                                title: "Document Viewer",
                              ),
                            ),
                          );
                        } else {
                          Utils.showToastMessage("Report not available");
                        }
                      },
                      compact: true,
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: _animatedShareTileBottom(
                      title: "Bill",
                      icon: Icons.receipt_long_outlined,
                      gradientColors: [Colors.orange, Colors.deepOrangeAccent],
                      onTap: () async {
                        Navigator.pop(context);
                        String billId = appointment.billId.toString();

                        if (billId.isNotEmpty) {
                          _getBillDetails(billId);
                        } else {
                          Utils.showToastMessage("Report not available");
                        }
                      },
                      compact: true,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  /// Vertical tile → Icon on top, text below
  Widget _animatedShareTileBottom({
    required String title,
    IconData? icon,
    String? assetIcon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
    bool compact = true,
  }) {
    final double iconSize = compact ? 20 : 26;
    final double circleSize = compact ? 34 : 56;
    final double fontSize = compact ? 12.5 : 14;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.9, end: 1.0),
      duration: Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12.withOpacity(0.06),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // circular icon
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: assetIcon != null
                      ? Image.asset(
                          assetIcon,
                          width: iconSize,
                          height: iconSize,
                          color: Colors.white,
                        )
                      : Icon(
                          icon,
                          size: iconSize,
                          color: Colors.white,
                        ),
                ),
              ),

              SizedBox(height: 8),

              // text below
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showRightShareOptions(BuildContext context, String appointmentId) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black26,
      barrierLabel: '',
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: 0.40, // Smaller dialog width
            child: Material(
              color: Colors.white,
              elevation: 10,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                bottomLeft: Radius.circular(24),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Text(
                      "Share",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),

                    SizedBox(height: 18),

                    // Rx tile
                    _animatedShareTile(
                      title: "Rx",
                      assetIcon: "assets/img/photo_consultation2.png",
                      gradientColors: [Colors.blue, Colors.lightBlueAccent],
                      onTap: () async {
                        Navigator.pop(context);
                        setState(() {
                          getAppointmentData = null;
                        });

                        /* await _fetchGetAppointmentData(appointmentId);

                        String? base64String =
                            getAppointmentData?.iServiceReportBase64;*/
                        String? base64String = Constant.reportase64_dummy;
                        if (base64String != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PdfViewerPage(
                                base64Data: base64String,
                                title: "Document Viewer",
                              ),
                            ),
                          );
                        } else {
                          Utils.showToastMessage("Report not available");
                        }
                      },
                    ),

                    SizedBox(height: 14),

                    // Bill tile
                    _animatedShareTile(
                      title: "Bill",
                      icon: Icons.receipt_long_outlined,
                      gradientColors: [Colors.orange, Colors.deepOrangeAccent],
                      onTap: () async {
                        Navigator.pop(context);
                        setState(() {
                          getAppointmentData = null;
                        });

                        /* await _fetchGetAppointmentData(appointmentId);

                        String? base64String =
                            getAppointmentData?.iServiceReportBase64;*/
                        String? base64String = Constant.reportase64_dummy;

                        if (base64String != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PdfViewerPage(
                                base64Data: base64String,
                                title: "Document Viewer",
                              ),
                            ),
                          );
                        } else {
                          Utils.showToastMessage("Report not available");
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(
            begin: Offset(0.35, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: anim,
            curve: Curves.easeOutCubic,
          )),
          child: FadeTransition(opacity: anim, child: child),
        );
      },
      transitionDuration: Duration(milliseconds: 230),
    );
  }

  /// Compact animated tile
  Widget _animatedShareTile({
    required String title,
    IconData? icon,
    String? assetIcon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0.94, end: 1.0),
      duration: Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              // Small icon circle
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: assetIcon != null
                      ? Image.asset(
                          assetIcon,
                          width: 18,
                          height: 18,
                          color: Colors.white,
                        )
                      : Icon(
                          icon,
                          size: 18,
                          color: Colors.white,
                        ),
                ),
              ),

              SizedBox(width: 12),

              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// ⭐ Reusable Modern Material Tile
  Widget _modernTile(BuildContext context,
      {required Widget icon,
      required String title,
      required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      /* child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),*/
      child: Row(
        children: [
          icon,
          SizedBox(width: 14),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      //),
    );
  }

  void _showRescheduleDialog(BuildContext context) async {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (date != null) {
      selectedDate = date;
    }

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (time != null) {
      selectedTime = time;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Rescheduled Appointment',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: ArgonColors.black)),
          content: Text(
              'Your appointment has been rescheduled to: ${selectedDate.toLocal().toString().split(' ')[0]} at ${selectedTime.format(context)}',
              style: TextStyle(fontSize: 12)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('OK', style: TextStyle(fontSize: 15)),
            ),
          ],
        );
      },
    );
  }
}
