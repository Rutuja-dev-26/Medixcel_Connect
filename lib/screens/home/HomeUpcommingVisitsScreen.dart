import 'dart:convert';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animated_button/flutter_animated_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Controller/clinic_controller.dart';
import 'package:outpatient_department/Model/Appointment/CancelAppointment.dart';
import 'package:outpatient_department/Model/clinic/select_clinic_response.dart';
import 'package:outpatient_department/screens/appointment/appointment_screen.dart';
import 'package:outpatient_department/screens/appointment/consultation_record_screen.dart';
import 'package:outpatient_department/screens/clinic/clinic_list.dart';
import 'package:outpatient_department/screens/patient/add_patient_screen.dart';
import 'package:outpatient_department/screens/patient/patientList_screen.dart';
import 'package:outpatient_department/widgets/drawer.dart';

import '../../Controller/AppointmentController.dart';
import '../../Controller/BillController.dart';
import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Bill/MakeBillPaymentResponse.dart';
import '../../Model/Bill/PrintBillResponse.dart';
import '../../Model/Login/VerifyOTPResponse.dart';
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
import '../appointment/consultation_photo.dart';
import '../appointment/consultation_view_manual.dart';
import '../consultation/consultation_manual.dart';
import '../consultationVMP/ConsultationMainScreen.dart';

class HomeUpcommingVisitsScreen extends StatefulWidget {
  const HomeUpcommingVisitsScreen({super.key});

  @override
  State<HomeUpcommingVisitsScreen> createState() => _HomeUpcommingVisitState();
}

class _HomeUpcommingVisitState extends State<HomeUpcommingVisitsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isAnimated = false;
  TextEditingController _searchController = TextEditingController();
  List<Appointments>? appointmentList = [];
  bool isUpcommingAppointmentListNotEmpty = false;
  AppointmentData? getAppointmentData;

  late Future<Response?>? sampleDataFuture;

  List<String> filterOptions = ['Teleconsult', 'Completed', 'Paid', 'Unpaid'];

  List<String> selectedFilters = [];

  TextEditingController paymentController = TextEditingController();
  String selectedPaymentMode = 'Cash'; // Default value
  double totalAmount = 0.00;
  double netAmount = 0.00;
  num pendingAmount = 0.00;
  num updatedPendingAmount = 0.0;

  String? userTypeId;

  List<String> paymentModes = [];

  bool searchFlag = false;
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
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
                  return Container(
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
                                      style: TextStyle(fontSize: 12),
                                      focusNode: focusNode,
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
                                )
                            ],
                          ),
                        ),
                        SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                _makeBillPayment(id);
                                //Navigator.of(context).pop();
                              },
                              child: Text(
                                localText.collect,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  //fontWeight: FontWeight.bold,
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
                  );
                },
              )),
        );
      },
    );
  }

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
        "payment_date": DateFormat("yyyy-MM-dd").format(DateTime
            .now()), //      "", //Pass current date or pass empty if not passed by user
        "payment_mode":
            paymentMode, // "2", // ID of payment mode, 1 for Cash, 2 for Card, 4 for UPI
        "payment_amount": paymentController.text ?? "0", //"1",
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
            _getUpcommingAppointments();

            Navigator.pop(context);
          }

          Utils.showToastMessage('${billPaymentResponse.sMessage}');
        } else {
          //  Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //  Utils.showToastMessage('Something went wrong!');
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
                        return CheckboxListTile(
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
                          activeColor: ArgonColors
                              .primary, // Color for the checkbox when selected
                          checkColor: ArgonColors
                              .white, // Color for the checkmark (inside the box)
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
                            /* setState(() {
                              selectedFilters=[];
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

  List<Appointments>? filteredList = [];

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

    }
    else{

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

      List<Appointments> filteredAppointments = appointmentList?.where((appointment) {
        return filters.every((filter) => filter(appointment));
      }).toList() ?? [];

      return filteredAppointments;
    }


  }
*/

  void applyFilters() async {
    setState(() {
      appointmentList = filteredList;
    });

    List<Appointments> filteredAppointments = await filterAppointments();

    setState(() {
      appointmentList = filteredAppointments;
    });
  }

  Future<void> _getUpcommingAppointments() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      //Utils.onLoading(context);
      var profileResponse = box.read(Constant.profileResponse);
      var staff_id = '';
      if (profileResponse != null && profileResponse != '') {
        ProfileResponse profileData =
            ProfileResponse.fromJson(json.decode(profileResponse));
        staff_id = profileData.sData?.sUserProfileDetails?.iStaffID ?? '';
      }

      Map<String, dynamic> data = {
        "staff_id": staff_id,
        "from_date": DateFormat('yyyy-MM-dd')
            .format(DateTime.now().add(Duration(days: 1))),
        "to_date": DateFormat('yyyy-MM-dd')
            .format(DateTime.now().add(Duration(days: 7))),
      };

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;
        //String token="eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpYXQiOjE3MzY0MTQ4OTIsImV4cCI6MTczNjY3NDA5MiwiaVN0YWZmSUQiOiIxMjM5MSIsImlDbGluaWNJRCI6MTA3fQ.PbjJ8EcUT5rmZ18gll_PxrrcT-O_B67AN5skQiz08jE";

        final response =
            await appointmentcontroller.getAppointments(data, token);

        if (response != null) {
          GetAppointments appointments =
              GetAppointments.fromJson(response.data);

          if (appointments.sCode == 200) {
            setState(() {
              appointmentList = [];
              filteredList = [];
              appointmentList = appointments!.sData!.appointments ?? [];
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
            });

            if (appointmentList!.length != 0) {
              setState(() {
                isUpcommingAppointmentListNotEmpty = true;
              });
            }
          } else {
            Utils.showToastMessage('${appointments.sMessage}');
          }
        } else {
          //  Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        // Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        //if(_isLoading){
        //Navigator.pop(context);
        //  }
        refreshNotifier.value = false; // Reset notifier
        if (filteredList!.isEmpty) {
          showNodata = true;
        } else {
          showNodata = false;
        }
        setState(() {
          showNodata;
        });
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  final box = GetStorage();
  void showCancelAppointmentDialog(BuildContext context, num appointmentId) {
    TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(
            localText.cancelAppointment,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintStyle: TextStyle(fontSize: 14.sp),
                  border: OutlineInputBorder(),
                  hintText: localText.enterYourReasonHere,
                ),
                style: TextStyle(fontSize: 14.sp),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(localText.cancel,
                  style: TextStyle(color: ArgonColors.primary)),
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
                  style: TextStyle(color: ArgonColors.white)),
            ),
          ],
        );
      },
    );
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

  bool isAppointmentListNotEmpty = false;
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
              appointmentList = [];
              filteredList = [];
              appointmentList = appointments!.sData!.appointments ?? [];
              filteredList = appointmentList;
            });

            if (appointmentList!.length != 0) {
              setState(() {
                isAppointmentListNotEmpty = true;
              });
            }
          } else {
            Utils.showToastMessage('${appointments.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        // Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool _isLoading = false;
  bool showNodata = false;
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
                    Text(
                      localText.appointmentActions,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // ListTile(
                    //   leading: Icon(Icons.upload_file, color: Colors.blue),
                    //   title: Text("Rx upload and save"),
                    //   onTap: () {
                    //     _showUploadOptions(context, updateState);
                    //   },
                    // ),
                    // Show selected images
                    // if (_selectedImages.isNotEmpty)
                    //   Column(
                    //     children: [
                    //       Wrap(
                    //         spacing: 10.0,
                    //         runSpacing: 10.0,
                    //         children: _selectedImages.map((image) {
                    //           return Container(
                    //             margin: EdgeInsets.symmetric(vertical: 10),
                    //             height: 45.sp,
                    //             width: 45.sp,
                    //             decoration: BoxDecoration(
                    //               borderRadius: BorderRadius.circular(8),
                    //               border: Border.all(color: Colors.grey),
                    //               image: DecorationImage(
                    //                 image: FileImage(image),
                    //                 fit: BoxFit.cover,
                    //               ),
                    //             ),
                    //             child: Stack(
                    //               children: [
                    //                 Positioned(
                    //                   left: 15,
                    //                   top: -16,
                    //                   child: IconButton(
                    //                     icon: Icon(
                    //                       Icons.cancel,
                    //                       color: Colors.red,
                    //                       size: 20,
                    //                     ),
                    //                     onPressed: () {
                    //                       updateState(() {
                    //                         _selectedImages.remove(
                    //                             image); // Remove the image from the list
                    //                       });
                    //                     },
                    //                   ),
                    //                 ),
                    //               ],
                    //             ),
                    //           );
                    //         }).toList(),
                    //       ),
                    //       ElevatedButton(
                    //         onPressed: () {
                    //           _uploadAndSaveAppointmentData(
                    //               context, updateState, appointmentId);
                    //         },
                    //         child: const Text(
                    //           "Upload",
                    //           style: TextStyle(
                    //               color: ArgonColors.white,
                    //               fontWeight: FontWeight.bold),
                    //         ),
                    //         style: ElevatedButton.styleFrom(
                    //           backgroundColor: ArgonColors.primary,
                    //           padding: EdgeInsets.symmetric(
                    //               horizontal: 20, vertical: 10),
                    //           shape: RoundedRectangleBorder(
                    //             borderRadius: BorderRadius.circular(8),
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.cancel, color: Colors.red),
                          title: Text(localText.cancel),
                          onTap: () {
                            showCancelAppointmentDialog(context, appointmentId);
                          },
                        ),
                        ListTile(
                          leading:
                              Icon(Icons.schedule, color: ArgonColors.blueApp),
                          title: Text(localText.reschedule),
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
                            /*  Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AppointmentScreen(
                                  appointments:
                                  appointment, // Pass your list of appointments here
                                ),
                              ),
                            );*/
                          },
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

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Stack(
      children: [
        Scaffold(
          /* key: _scaffoldKey,
          drawer: ArgonDrawer(currentPage: Constant.home),
          appBar: AppBar(
            backgroundColor: ArgonColors.primary,
            automaticallyImplyLeading: false,
            elevation: 2.0,
            title: Row(
              children: [
                SizedBox(width: 8.0),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Dr. Karan",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                    Text(
                      "Lifewave Clinic",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.normal,
                        fontSize: 12.0,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    _scaffoldKey.currentState?.openDrawer();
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
                  IconButton(
                    icon: Image.asset(
                      'assets/img/add_user.png',
                      height: 19.sp,
                      width: 19.sp,
                    ),
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AppointmentScreen()));
                    },
                  ),
                ])
              ],
            ),
          ),

          */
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
                /* if (Constant.searchFlag)
                  Container(
                    decoration: BoxDecoration(
                      color: ArgonColors.primary,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Container(
                                  height: 50.0,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(30.0),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 9.0,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: TextField(
                                      controller: _searchController,
                                      style: TextStyle(fontSize: 13),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: Colors.white,
                                        hintText:
                                        'Search Patient by Name, mobile, ABHA',
                                        suffixIcon: GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    PatientlistScreen(),
                                              ),
                                            );
                                          },
                                          child: Icon(
                                            Icons.search,
                                            color: ArgonColors.primary,
                                          ),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                          BorderRadius.circular(30.0),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.close,
                                  color: ArgonColors.white,
                                ),
                                onPressed: () {
                                  setState(() {
                                    Constant.searchFlag = false;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),*/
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
                          // Show loading indicator while fetching data
                          ? Center(
                              child: CircularProgressIndicator(),
                            )
                          : (appointmentList == null ||
                                  appointmentList!.isEmpty)
                              // If there are no appointments, show the "no visit today" message
                              ? Container(
                                  child: (showNodata)
                                      ? SingleChildScrollView(
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          child: SizedBox(
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .height *
                                                0.7,
                                            child: Center(
                                              child: NoDataWidget(
                                                image: Constant
                                                    .appointmentNoDataImage,
                                                title: "No appointments",
                                                subtitle:
                                                    "Plan for busy future!",
                                              ),
                                            ),
                                          ),
                                        ) /*NoDataWidget(
                                          image:
                                              Constant.appointmentNoDataImage,
                                          title: "No appointments",
                                          subtitle: "Plan for busy future!",
                                        )*/
                                      : Container(),
                                )
                              // If there are appointments, show the list
                              : ListView.builder(
                                  padding: const EdgeInsets.all(6.0),
                                  itemCount: appointmentList?.length!,
                                  itemBuilder: (context, index) {
                                    String? previousDate = '';

                                    if (index > 0) {
                                      final app = appointmentList![index - 1];
                                      previousDate = app.date!;
                                    }
                                    final appointment = appointmentList![index];

                                    appointment.age =
                                        ((appointment.age ?? 0).toInt().abs()) %
                                            1000;

                                    String tomorrowDate =
                                        DateFormat('yyyy-MM-dd').format(
                                            DateTime.now()
                                                .add(Duration(days: 1)));
                                    String appointmentDate = DateFormat(
                                            'yyyy-MM-dd')
                                        .format(
                                            DateTime.parse(appointment!.date!))
                                        .toString();

                                    // String appointmentDate = appointment.date!;
                                    String displayDate = appointmentDate;

                                    if (appointmentDate == tomorrowDate) {
                                      displayDate = 'Tomorrow';
                                      if (index != 0) {
                                        previousDate = 'Tomorrow';
                                      }
                                    }

                                    Color appointmentColor;
                                    Border appointmentBorder;
                                    BoxShadow boxShadow;
                                    bool showTick = false;
                                    /*
                        if (index >= appointments.length - 3) {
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
                        } else if (index == 3) {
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
                        }
                        else */
                                    {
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

                                    IconData? typeIcon;
                                    Color typeIconColor = Color(0xFF333333);
                                    if (appointment.teleconsultationTypeId ==
                                        1) {
                                      typeIcon = Icons.videocam;
                                    }

                                    return Column(
                                      children: [
                                        if (displayDate != previousDate)
                                          Row(
                                            children: [
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10.0,
                                                        horizontal: 5.0),
                                                child: Text(
                                                  displayDate,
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
                                          /*{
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

                                                if (getAppointmentData !=
                                                        null &&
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
                                                        builder: (context) =>
                                                            ConsultationManualPage(
                                                          appointment:
                                                              appointment,
                                                          getAppointmentData:
                                                              getAppointmentData,
                                                        ),
                                                      ));
                                                }
                                              } else {
                                                Utils.navigateToConsultation(
                                                    context, appointment);
                                              }
                                            }
                                            /* if (userTypeId != "5") {
                                      Utils.navigateToConsultation(context, appointment);
                                    }*/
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
                                                      CrossAxisAlignment
                                                          .center, // ✅ Centers children vertically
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
                                                          fontSize: 22
                                                              .sp, // ✅ Increased size for emphasis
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
                                                                    if (appointment.name !=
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
                                                                              fontSize: 12,
                                                                              fontWeight: FontWeight.w600,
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
                                                                                .gender!.isNotEmpty) ||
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
                                                                          color:
                                                                              Colors.grey[600],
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
                                                                          if (getAppointmentData !=
                                                                              null) {
                                                                            await _fetchGetAppointmentData(appointment.appointmentId.toString());
                                                                            */ /*showDialog(
                                                                          context: context,
                                                                          builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!,),
                                                                        );*/ /*
                                                                            Navigator.push(
                                                                              context,
                                                                              MaterialPageRoute(
                                                                                builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!),
                                                                              ),
                                                                            );
                                                                          } else {
                                                                            Utils.showToastMessage("No tele-consult details available");
                                                                          }
                                                                        },
                                                                        child:*/
                                                                      Icon(
                                                                        Icons
                                                                            .videocam,
                                                                        color: const Color(
                                                                            0xFF333333),
                                                                        size: 12
                                                                            .sp,
                                                                      ),
                                                                    //)
                                                                  ],
                                                                ),
                                                              ),
                                                              /*Visibility(
                                                                visible: appointment
                                                                        .isServiceCompleted ==
                                                                    1,
                                                                child: Icon(
                                                                  Icons.check,
                                                                  color:
                                                                      ArgonColors
                                                                          .green,
                                                                  size: 15.sp,
                                                                ),
                                                              )*/
                                                            ],
                                                          ),

                                                          SizedBox(
                                                              height: 8.0.sp),

                                                          // 💼 SERVICE (left) + 💰 PENDING (right)
                                                          Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              // Left: service name & type
                                                              Expanded(
                                                                flex: 2,
                                                                child: Text(
                                                                  '${appointment.service ?? ''}${(appointment.serviceType != null && appointment.serviceType!.isNotEmpty) ? ' (${appointment.serviceType})' : ''}',
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize:
                                                                        11,
                                                                    color: Colors
                                                                            .grey[
                                                                        700],
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                  ),
                                                                ),
                                                              ),

                                                              /*// Right: Pending amount (if any)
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
                                                                  child:
                                                                      Padding(
                                                                    padding: EdgeInsets.only(
                                                                        left:
                                                                            8.0,
                                                                        top: 2),
                                                                    child: Text(
                                                                      'Rs ${appointment.pendingAmount!} Pending',
                                                                      style:
                                                                          TextStyle(
                                                                        fontSize:
                                                                            10.sp,
                                                                        color: const Color(
                                                                            0xFFF5A623),
                                                                        fontWeight:
                                                                            FontWeight.w600,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),*/
                                                            ],
                                                          ),

                                                          SizedBox(
                                                              height: 4.0.sp),
                                                        ],
                                                      ),
                                                    ),
                                                    Column(
                                                      children: [
                                                        (appointment.isServiceCompleted ==
                                                                1)
                                                            ? Padding(
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        left: 5,
                                                                        right:
                                                                            5,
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
                                                            : SizedBox(
                                                                height: 0),

                                                        SizedBox(height: 0),

                                                        (appointment.isServiceCompleted ==
                                                                1)
                                                            ? GestureDetector(
                                                                onTap:
                                                                    () async {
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
                                                                          left:
                                                                              5,
                                                                          right:
                                                                              5,
                                                                          top:
                                                                              5,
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
                                                            : SizedBox(
                                                                height: 0),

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
                                                                  Navigator
                                                                      .push(
                                                                    context,
                                                                    MaterialPageRoute(
                                                                        builder: (context) =>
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
                                                                }
                                                              } else {
                                                                Utils.navigateToConsultation(
                                                                    context,
                                                                    appointment);
                                                              }
                                                            }
                                                            /* if (userTypeId != "5") {
                                      Utils.navigateToConsultation(context, appointment);
                                    }*/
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
                                                                        appointment.pendingAmount ??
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
                                                                          left:
                                                                              5,
                                                                          right:
                                                                              5,
                                                                          top:
                                                                              5,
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
                                                                    padding: EdgeInsets.only(
                                                                        left: 5,
                                                                        right:
                                                                            5,
                                                                        top: 5,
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
                                                                            FontWeight.w600,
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

                                            /*Column(
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width:100,
                                            child: Column(
                                              children: [
                                                if (appointment.pendingAmount != '' && appointment.pendingAmount != 0 )
                                                  GestureDetector(

                                                    onTap: () {

                                                      setState(() {
                                                        pendingAmount=appointment!.pendingAmount ?? 0.0;
                                                        paymentController.text=pendingAmount.toString();
                                                      });

                                                      showAcceptPaymentDialog(context,(appointment.billId ?? 0).toString());
                                                    },
                                                    child: Padding(
                                                      padding: EdgeInsets.only(top:5, bottom: 5),
                                                      child: Text(
                                                        'Rs ${appointment.pendingAmount!} Pending',
                                                        style: TextStyle(
                                                          fontSize: 12.sp,
                                                          color:
                                                          Color(0xFFF5A623),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                SizedBox(height: 6.0.sp),
                                                if(appointment?.time!=null&& appointment!.time!.isNotEmpty)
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
                                                    if(appointment?.name!=null&& appointment!.name!.isNotEmpty)
                                                      Flexible(
                                                        child: InkWell(
                                                          child: Text(
                                                            appointment
                                                                .name ??
                                                                '',
                                                            style: TextStyle(
                                                              fontSize: 12.sp,
                                                              fontWeight:
                                                              FontWeight
                                                                  .w600,
                                                            ),
                                                            overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                            maxLines:2, // Ensures single-line display
                                                            softWrap:
                                                            false, // Prevents wrapping
                                                          ),
                                                        ),
                                                      ),
                                                    SizedBox(width: 5.0.sp),
                                                    Text(
                                                      '(${(appointment?.gender!=null&& appointment!.gender!.isNotEmpty)?'${appointment?.gender?.substring(0, 1)}': ''}${((appointment?.gender!=null&& appointment!.gender!.isNotEmpty)&&((appointment?.age!=null&& appointment!.age.toString()!='' &&appointment.age.toString()!='0')))?'/':''}${(appointment?.age!=null&& appointment!.age.toString()!='' &&appointment.age.toString()!='0')? appointment?.age : ''}${appointment?.ageType == 'Years' ? '' : appointment?.ageType ?? ''})',
                                                      */ /* appointment.gender ?? '', */ /*                                                     style: TextStyle(
                                                      fontSize: 10.sp,
                                                      color: Colors
                                                          .grey[600],
                                                    ),
                                                    ),
                                                    */ /* Text(
                                                      '/${appointment.age!} ${appointment.ageType == 'Years' ? '' : appointment.ageType}',
                                                      style: TextStyle(
                                                        fontSize: 8,
                                                        color: Colors
                                                            .grey[600],
                                                      ),
                                                    ),*/ /*
                                                    SizedBox(width: 5.0),
                                                    if (typeIcon != null)
                                                      Icon(
                                                        typeIcon,
                                                        color:
                                                        typeIconColor,
                                                        size: 12.sp,
                                                      ),
                                                  ],
                                                ),
                                                SizedBox(height: 10.0.sp),
                                                if(appointment?.service!=null&& appointment!.service!.isNotEmpty)
                                                  Text(
                                                    appointment.service! +
                                                        '(' +
                                                        appointment
                                                            .serviceType! +
                                                        ')',
                                                    style: TextStyle(
                                                      fontSize: 11.sp,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: 8.0),
                                          Visibility(
                                            visible: appointment
                                                .isServiceCompleted ==
                                                1,
                                            child: Icon(
                                              Icons.check,
                                              color: ArgonColors.green,
                                              size: 15.sp,
                                            ),
                                          )
                                          */ /*if (showTick)
                                            Icon(
                                              Icons.check,
                                              color: ArgonColors.green,
                                              size: 15.sp,
                                            )*/ /*,
                                        ],
                                      ),
                                    ],
                                  ),*/
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )),
                ),
              ],
            ),
          ),
        ),
        isUpcommingAppointmentListNotEmpty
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
      ],
    );
  }

  VerifyOtpResponse? verifyOtpResponse;
  @override
  void initState() {
    super.initState();
    Constant.searchFlag = false;
    userTypeId = box.read(Constant.userTypeId);

    setState(() {
      if (userTypeId != "5") {
        paymentModes = ['Cash', 'Card', 'UPI'];
      } else {
        paymentModes = ['Cash', 'UPI'];
      }
    });

    // Listen to refreshNotifier and update UI when it changes
    refreshNotifier.addListener(() {
      if (refreshNotifier.value) {
        setState(() {
          _getUpcommingAppointments(); // Refresh data
        });
        // refreshNotifier.value = false; // Reset notifier
      } else {}
    });
    _getUpcommingAppointments();

    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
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

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    super.dispose();
  }
}
