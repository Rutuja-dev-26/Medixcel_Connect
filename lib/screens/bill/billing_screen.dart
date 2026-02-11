import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Model/Bill/BillListResponse.dart';
import '../../Controller/BillController.dart';
import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Bill/MakeBillPaymentResponse.dart';
import '../../Model/Bill/PrintBillResponse.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/PDFViewerUsingToken.dart';
import '../../widgets/PdfViewer.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/qr_code.dart';
import '../../widgets/searchbar.dart';
import 'ViewBillingDetails.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final Map<String, bool> _expandedDates = {};
  AppointmentData? getAppointmentData;
  List<Bills>? appointmentList = [];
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

  /*
  List<Appointments>? appointmentList = [
    Appointments(
      scheduleId: 1,
      appointmentId: 101,
      date: "2025-01-14",
      time: "09:00 AM",
      name: "Krishiv Jadhav",
      gender: "Male",
      ageString: "35",
      ageType: "Years",
      age: 35,
      mobile: "1234567890",
      serviceType: "Consultation",
      service: "Dental Checkup",
      status: 1,
      doctorAlias: "Dr. Adams",
      billId: 201,
      teleconsultationTypeId: 1,
      pendingAmount: 50,
      isServiceCompleted: 0,
      consultationId: 301,
    ),
    Appointments(
      scheduleId: 2,
      appointmentId: 102,
      date: "2025-01-14",
      time: "09:00 AM",
      name: "Pratham Borse",
      gender: "Male",
      ageString: "35",
      ageType: "Years",
      age: 35,
      mobile: "1234567890",
      serviceType: "Consultation",
      service: "Dental Checkup",
      status: 1,
      doctorAlias: "Dr. Adams",
      billId: 201,
      teleconsultationTypeId: 1,
      pendingAmount: 50,
      isServiceCompleted: 1,
      consultationId: 301,
    ),
    Appointments(
      scheduleId: 3,
      appointmentId: 103,
      date: "2025-01-15",
      time: "10:30 AM",
      name: "Rashi Modi",
      gender: "Female",
      ageString: "28",
      ageType: "Years",
      age: 28,
      mobile: "1234567891",
      serviceType: "Therapy",
      service: "Physical Therapy",
      status: 1,
      doctorAlias: "Dr. Taylor",
      billId: 202,
      teleconsultationTypeId: 2,
      pendingAmount: 1000,
      isServiceCompleted: 1,
      consultationId: 302,
    ),
    Appointments(
      scheduleId: 4,
      appointmentId: 104,
      date: "2025-01-16",
      time: "11:00 AM",
      name: "Kavya More",
      gender: "Female",
      ageString: "42",
      ageType: "Years",
      age: 42,
      mobile: "1234567892",
      serviceType: "Consultation",
      service: "General Checkup",
      status: 2,
      doctorAlias: "Dr. Smith",
      billId: 203,
      teleconsultationTypeId: 3,
      pendingAmount: 100,
      isServiceCompleted: 0,
      consultationId: 303,
    ),
    Appointments(
      scheduleId: 5,
      appointmentId: 105,
      date: "2025-01-17",
      time: "02:00 PM",
      name: "Arya Shinde",
      gender: "Male",
      ageString: "50",
      ageType: "Years",
      age: 50,
      mobile: "1234567893",
      serviceType: "Surgery",
      service: "Minor Surgery",
      status: 1,
      doctorAlias: "Dr. Lopez",
      billId: 204,
      teleconsultationTypeId: 4,
      pendingAmount: 200,
      isServiceCompleted: 0,
      consultationId: 304,
    ),
  ];

   */

  List<Bills>? filteredAppointments = [];

  List<String> selectedFilters = [];
  bool isPaidSelected = false;
  bool isUnpaidSelected = false;
  bool isPartiallyPaidSelected = false;
  bool isDateSelected = false;

  DateTime? startDate;
  DateTime? endDate;
  final box = GetStorage();
  String? userTypeId;

  List<String> paymentModes = [];
  String selectedPaymentMode = 'Cash';
  num pendingAmount = 0;
  TextEditingController paymentController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  bool showNodata = false;

  @override
  void initState() {
    super.initState();

    userTypeId = box.read(Constant.userTypeId);

    setState(() {
      if (userTypeId != "5") {
        paymentModes = ['Cash', 'Card', 'UPI'];
      } else {
        paymentModes = ['Cash', 'UPI'];
      }
    });

    _getAllBills(DateFormat("yyyy-MM-dd").format(DateTime.now()),
        DateFormat("yyyy-MM-dd").format(DateTime.now().add(Duration(days: 7))));

    setState(() {
      //filteredAppointments = appointmentList;

      filteredPatientData = Constant.samplePatientData;
      _searchPatientController.addListener(_filterAppointments);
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

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    super.dispose();
  }

  Future<void> _getAllBills(String sDate, String eDate) async {
    if (await Utils.isConnected()) {
     // bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "patient_id": "",
        "bill_status": "", //  1 For paid, 0 for unpaid,
        "service_id":
            "", // Pass Service ID , Refer getAvailableServices API in Appointments
        "bill_no":
            "", // Pass Bill ID, Added View all bill nos API for getting list of bills
        "from_date": sDate,
        // "2025-01-20", // Format should be yyyy-mm-dd For eg: 2025-01-20 for both fields
        "to_date": eDate,
        //"2025-01-27" // Note:Pass empty strings in all parameters if not required to pass
      };

      BillController controller = BillController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await controller.getAllBills(data, token);

        if (response != null) {
          BillListResponse listResponse =
              BillListResponse.fromJson(response.data);

          if (listResponse.sCode == 200) {
            setState(() {
              appointmentList = [];
              filteredAppointments = [];

              appointmentList = listResponse.sData!.bills!;

              for (var patient in appointmentList!) {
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

              filteredAppointments = appointmentList;
            });

            Map<String, bool> filterMap = {
              "Paid": isPaidSelected,
              "Unpaid": isUnpaidSelected,
              "Partially Paid": isPartiallyPaidSelected,
              "Date": isDateSelected,
            };

            applyFilters(filterMap);
          } else {
            Utils.showToastMessage('${listResponse.sMessage}');
          }
        } else {
          // Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        // Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
      //  if (_isLoading) {
          Navigator.pop(context);
      //  }
        if (filteredAppointments!.isEmpty) {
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
            _getAllBills(
                startDate != null
                    ? DateFormat("yyyy-MM-dd").format(startDate!)
                    : DateFormat("yyyy-MM-dd").format(DateTime.now()),
                endDate != null
                    ? DateFormat("yyyy-MM-dd").format(endDate!)
                    : DateFormat("yyyy-MM-dd")
                        .format(DateTime.now().add(Duration(days: 7))));

            Navigator.pop(context);
          }

          Utils.showToastMessage('${billPaymentResponse.sMessage}');
        } else {
          //  Utils.showToastMessage('Something went wrong!');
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

  /*
  void loadAppointments() {
    DateTime now = DateTime.now();
    DateTime lastMonth = DateTime(now.year, now.month - 1, 1);

    appointmentList = appointmentList!.where((appointment) {
      DateTime appointmentDate = DateTime.parse(appointment.date!);
      return appointmentDate.isAfter(lastMonth) &&
          appointmentDate.isBefore(now.add(Duration(days: 1)));
    }).toList();
  }

 */

  void showFilterPopup() {
    /*  setState(() {
      isDateSelected = false;
      selectedFilters.remove("Date");
    });

   */

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        "Select Filters",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 0.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Paid", style: TextStyle(fontSize: 12)),
                            Checkbox(
                              value: isPaidSelected,
                              onChanged: (bool? value) {
                                setState(() {
                                  isPaidSelected = value!;
                                  if (value) {
                                    selectedFilters.add("Paid");
                                  } else {
                                    selectedFilters.remove("Paid");
                                  }
                                });
                              },
                              activeColor: ArgonColors.primary,
                              checkColor: ArgonColors.white,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 0.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Unpaid", style: TextStyle(fontSize: 12)),
                            Checkbox(
                              value: isUnpaidSelected,
                              onChanged: (bool? value) {
                                setState(() {
                                  isUnpaidSelected = value!;
                                  if (value) {
                                    selectedFilters.add("Unpaid");
                                  } else {
                                    selectedFilters.remove("Unpaid");
                                  }
                                });
                              },
                              activeColor: ArgonColors.primary,
                              checkColor: ArgonColors.white,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 0.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Partially Paid",
                                style: TextStyle(fontSize: 12)),
                            Checkbox(
                              value: isPartiallyPaidSelected,
                              onChanged: (bool? value) {
                                setState(() {
                                  isPartiallyPaidSelected = value!;
                                  if (value) {
                                    selectedFilters.add("Partially Paid");
                                  } else {
                                    selectedFilters.remove("Partially Paid");
                                  }
                                });
                              },
                              activeColor: ArgonColors.primary,
                              checkColor: ArgonColors.white,
                            ),
                          ],
                        ),
                      ),
                      /*
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0, right: 12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Select Date", style: TextStyle(fontSize: 14)),
                            /* GestureDetector(
                              onTap: () async {
                                Navigator.of(context).pop();
                                DateTimeRange? picked = await showDateRangePicker(
                                  context: context,
                                  firstDate: DateTime.now().subtract(Duration(days: 30)),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  setState(() {
                                    startDate = picked.start;
                                    endDate = picked.end;
                                  });
                                }
                              },
                              child: Icon(Icons.calendar_today, color: ArgonColors.primary),
                            ),
                            */
                            GestureDetector(
                              onTap: () async {
                                setState(() {
                                  isDateSelected = true!;

                                  selectedFilters.add("Date");
                                });
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return Dialog(
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16.0),
                                      ),
                                      child: StatefulBuilder(
                                        builder: (BuildContext context,
                                            StateSetter setState) {
                                          return Padding(
                                            padding: const EdgeInsets.all(16.0),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  "Select Date Range",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(height: 10),
                                                if (startDate != null &&
                                                    endDate != null)
                                                  Text(
                                                    "${DateFormat('yyyy-MM-dd').format(startDate!)} to ${DateFormat('yyyy-MM-dd').format(endDate!)}",
                                                    style:
                                                        TextStyle(fontSize: 14),
                                                  )
                                                else if (startDate != null ||
                                                    endDate != null)
                                                  Text(
                                                    "${DateFormat('yyyy-MM-dd').format(startDate ?? endDate!)}",
                                                    style:
                                                        TextStyle(fontSize: 14),
                                                  ),
                                                SizedBox(height: 10),
                                                CalendarDatePicker(
                                                  initialDate: startDate ??
                                                      DateTime.now(),
                                                  firstDate: DateTime.now()
                                                      .subtract(
                                                          Duration(days: 30)),
                                                  lastDate: DateTime.now(),
                                                  onDateChanged:
                                                      (DateTime date) {
                                                    setState(() {
                                                      if (startDate == null) {
                                                        startDate = date;
                                                      } else if (endDate ==
                                                              null &&
                                                          date.isAfter(
                                                              startDate!)) {
                                                        endDate = date;
                                                      } else if (endDate ==
                                                              null &&
                                                          date.isBefore(
                                                              startDate!)) {
                                                        endDate = startDate;
                                                        startDate = date;
                                                      } else {
                                                        startDate = date;
                                                        endDate = null;
                                                      }
                                                    });
                                                  },
                                                ),
                                                SizedBox(height: 10),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: Text(
                                                    "Save",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        ArgonColors.primary,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Icon(
                                Icons.calendar_today,
                                color: ArgonColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),

                       */
                    ],
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();

                        Map<String, bool> filterMap = {
                          "Paid": isPaidSelected,
                          "Unpaid": isUnpaidSelected,
                          "Partially Paid": isPartiallyPaidSelected,
                          "Date": isDateSelected,
                        };

                        applyFilters(filterMap);
                      },
                      child: Text(
                        'Apply',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void applyFilters(Map<String, bool> filterMap) {
    try {
      List<String> selectedStatuses = [];

      if (filterMap["Paid"] == true) selectedStatuses.add("Paid");
      if (filterMap["Unpaid"] == true) selectedStatuses.add("Unpaid");
      if (filterMap["Partially Paid"] == true)
        selectedStatuses.add("Partially Paid");

      // If nothing selected -> show all
      if (selectedStatuses.isEmpty) {
        setState(() {
          filteredAppointments = appointmentList;
          showNodata = false;
        });
        return;
      }

      setState(() {
        filteredAppointments = appointmentList!.where((appointment) {
          bool isUnpaid = appointment.status == "Unpaid" &&
              appointment.netAmount == appointment.pendingAmount;

          bool isPartiallyPaid = appointment.status == "Unpaid" &&
              appointment.netAmount != appointment.pendingAmount;

          if (selectedStatuses.contains("Unpaid") && isUnpaid) {
            return true;
          }

          if (selectedStatuses.contains("Partially Paid") && isPartiallyPaid) {
            return true;
          }

          if (selectedStatuses.contains("Paid") &&
              "Paid" == appointment.status) {
            return true;
          }
          // ✅ Normal filter
          return false;
        }).toList();
        /*filteredAppointments = appointmentList!
          .where((appointment) => selectedStatuses.contains(appointment.status))
          .toList();*/

        showNodata = filteredAppointments!.isEmpty;
      });
    } catch (e) {
      print(e);
    }
  }

  /* void applyFilters(Map<String, bool> filterMap) {
    setState(() {
      filteredAppointments = appointmentList;
    });

    if (filterMap["Paid"] == true) {
      filteredAppointments = filteredAppointments!
          .where((appointment) => appointment.status == "Paid")
          .toList();
    }
    if (filterMap["Unpaid"] == true) {
      filteredAppointments = filteredAppointments!
          .where((appointment) => appointment.status == "Unpaid")
          .toList();
    }
    if (filterMap["Partially Paid"] == true) {
      filteredAppointments = filteredAppointments!
          .where((appointment) => appointment.status == "Partially Paid")
          .toList();
    }

    */ /*
    if (filterMap["Date"] == true) {
      if (startDate != null && endDate != null) {
        filteredAppointments = filteredAppointments!.where((appointment) {
          DateTime appointmentDate =
              DateFormat("yyyy-MM-dd").parse(appointment.billDate!);
          return appointmentDate
                  .isAfter(startDate!.subtract(Duration(days: 1))) &&
              appointmentDate.isBefore(endDate!.add(Duration(days: 1)));
        }).toList();
      } else if (startDate != null) {
        filteredAppointments = filteredAppointments!.where((appointment) {
          DateTime appointmentDate =
              DateFormat("yyyy-MM-dd").parse(appointment.billDate!);
          return appointmentDate.isAtSameMomentAs(startDate!);
        }).toList();
      } else if (endDate != null) {
        filteredAppointments = filteredAppointments!.where((appointment) {
          DateTime appointmentDate =
              DateFormat("yyyy-MM-dd").parse(appointment.billDate!);
          return appointmentDate.isAtSameMomentAs(endDate!);
        }).toList();
      }
    }

     */ /*

    if (filterMap["Paid"] == false &&
            filterMap["Unpaid"] == false &&
            filterMap["Partially Paid"] == false
        //  && filterMap["Date"] == false
        ) {
      setState(() {
        filteredAppointments = appointmentList;
      });
    }

    if (filteredAppointments!.isEmpty) {
      showNodata = true;
    } else {
      showNodata = false;
    }

    setState(() {
      filteredAppointments = filteredAppointments;
      showNodata;
    });
  }
*/
  void showPaymentDialog(BuildContext context, String id) {
    final localText = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ArgonColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  localText.pendingPayment,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ArgonColors.black,
                  ),
                ),
                SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      localText.youHavePendingAmount+' ',
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Rs. ${pendingAmount.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                /*Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('You have a pending amount ',
                        style: TextStyle(fontSize: 14.sp)),
                    SizedBox(height: 10),
                    Text('Rs. ${pendingAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.bold)),
                  ],
                ),*/
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        showAcceptPaymentDialog(context, id);
                      },
                      child: Text(
                        localText.continueW,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
    );
  }

  void showAcceptPaymentDialog(BuildContext context, String id) {
    num updatedPendingAmount = pendingAmount;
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
                        Text(
                          localText.acceptPayment,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ArgonColors.black,
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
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
                                              style:
                                                  TextStyle(fontSize: 12)),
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
                                Navigator.of(context).pop();
                              },
                              child: Text(
                                localText.collect,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: false,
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
      backgroundColor: ArgonColors.white,
      drawer: ArgonDrawer(currentPage: Constant.billing),
      body: Stack(
        children: [
          Column(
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
              // SizedBox(height: 20),
              Expanded(
                child: Container(
                  /* decoration: BoxDecoration(
                    color: ArgonColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40.0),
                      topRight: Radius.circular(40.0),
                    ),
                  ),*/
                  child: Padding(
                    padding: EdgeInsets.only(left: 5, right: 5),
                    child: SingleChildScrollView(
                      child: (showNodata)
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(height: 170),
                                  Container(
                                    //width: 250,
                                    child: Image.asset('assets/img/${Constant.appointmentNoDataImage}'),
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    localText.youHaveNoBillingDetails,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: ArgonColors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                ],
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(6.0),
                              itemCount: filteredAppointments!.length,
                              itemBuilder: (context, index) {
                                final appointment =
                                    filteredAppointments![index];

                                String appointmentDate = appointment.billDate!;
                                String displayDate = appointmentDate;

                                String yesterdayDate = DateFormat('yyyy-MM-dd')
                                    .format(DateTime.now()
                                        .subtract(Duration(days: 1)));

                                if (appointmentDate == yesterdayDate) {
                                  displayDate = localText.yesterday;
                                }

                                String todayDate = DateFormat('yyyy-MM-dd')
                                    .format(DateTime.now());

                                if (appointmentDate == todayDate) {
                                  displayDate = localText.today;
                                }

                                /*pendingAmount = appointment.pendingAmount ?? 0;
                          paymentController.text=pendingAmount.toString();*/
                                _expandedDates.putIfAbsent(
                                    appointmentDate, () => true);

                                return Column(
                                  children: [
                                    if (index == 0 ||
                                        filteredAppointments![index - 1]
                                                .billDate !=
                                            appointment.billDate)
                                      Row(
                                        children: [
                                          Text(
                                            displayDate,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: ArgonColors.blueApp,
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              _expandedDates[appointmentDate]!
                                                  ? Icons.keyboard_arrow_down
                                                  : Icons.keyboard_arrow_up,
                                              color: ArgonColors.blueApp,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _expandedDates[
                                                        appointmentDate] =
                                                    !_expandedDates[
                                                        appointmentDate]!;
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    if (_expandedDates[appointmentDate]!)
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  BillingDetailScreen(
                                                billNo:
                                                    appointment.billId ?? "",
                                                bills: appointment!,
                                              ),
                                            ),
                                          ).then((shouldRefresh) {
                                            _getAllBills(
                                                startDate != null
                                                    ? DateFormat("yyyy-MM-dd")
                                                        .format(startDate!)
                                                    : DateFormat("yyyy-MM-dd")
                                                        .format(DateTime.now()),
                                                endDate != null
                                                    ? DateFormat("yyyy-MM-dd")
                                                        .format(endDate!)
                                                    : DateFormat("yyyy-MM-dd")
                                                        .format(DateTime.now()
                                                            .add(Duration(
                                                                days: 7))));
                                          });
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 5.0, vertical: 3.0),
                                          padding: const EdgeInsets.all(10.0),
                                          decoration: BoxDecoration(
                                            color: Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(15.0),
                                            border: Border.all(
                                              color: Colors.transparent,
                                              width: 1.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.1),
                                                blurRadius: 8.0,
                                                offset: Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        if (appointment
                                                                    ?.patientName !=
                                                                null &&
                                                            appointment!
                                                                .patientName!
                                                                .isNotEmpty)
                                                          Flexible(
                                                            child: Text(
                                                              appointment
                                                                      .patientName ??
                                                                  "",
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines:
                                                                  1, // Ensures single-line display
                                                              softWrap: false,
                                                              style: TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                            ),
                                                          ),
                                                        SizedBox(width: 5.0),
                                                        if ((appointment.patientGender !=
                                                                    null &&
                                                                appointment
                                                                    .patientGender!
                                                                    .isNotEmpty) ||
                                                            (appointment.patientAge !=
                                                                    null &&
                                                                appointment
                                                                        .patientAge
                                                                        .toString() !=
                                                                    '0 Day(s)'))
                                                          Text(
                                                            '(${(appointment.patientGender != null && appointment.patientGender!.isNotEmpty) ? '${appointment.patientGender!.substring(0, 1)}' : ''}${((appointment.patientGender != null && appointment.patientGender!.isNotEmpty) && ((appointment.patientAge != null && appointment.patientAge.toString() != '' && appointment.patientAge.toString() != '0 Day(s)'))) ? '/' : ''}${(appointment.patientAge != null && appointment.patientAge.toString() != '' && appointment.patientAge.toString() != '0 Day(s)') ? appointment.patientAge : ''})',
                                                            /*appointment
                                                        .patientGender ??
                                                        "",*/
                                                            style: TextStyle(
                                                              fontSize: 10,
                                                              color: Colors
                                                                  .grey[600],
                                                            ),
                                                          ),
                                                        /*Text(
                                                    "/${appointment.patientAge ?? ""}",
                                                    style: TextStyle(
                                                      fontSize: 8,
                                                      color: Colors
                                                          .grey[600],
                                                    ),
                                                  ),*/
                                                        if (appointment
                                                                .teleconsultationTypeId ==
                                                            1)
                                                          SizedBox(width: 5.0),
                                                        if (appointment
                                                                .teleconsultationTypeId ==
                                                            1)
                                                          Icon(
                                                            Icons.videocam,
                                                            color: Color(
                                                                0xFF333333),
                                                            size: 12,
                                                          ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 10.0),
                                                    if (appointment?.services !=
                                                            null &&
                                                        appointment!.services!
                                                            .isNotEmpty)
                                                      Text(
                                                        appointment.services!,
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(width: 5.0),
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  (appointment.status == "Paid")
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
                                                                ArgonColors.green,
                                                            size: 16.sp,
                                                          ),
                                                      )
                                                      : SizedBox(
                                                          height: 0,
                                                        ),
                                                  SizedBox(
                                                    height: 0,
                                                  ),
                                                  (appointment.status == "Paid")?
                                                  GestureDetector(
                                                    onTap: () async {
                                                      showShareOptions(
                                                          context, appointment);
                                                    },
                                                    child: Padding(
                                                      padding:  EdgeInsets
                                                          .only(
                                                          left: 5,
                                                          right: 5,
                                                          top: 5,
                                                          bottom:
                                                          5),
                                                      child: Icon(
                                                        Icons.share,
                                                        color:
                                                            ArgonColors.primary,
                                                        size: 16.sp,
                                                      ),
                                                    ),
                                                  ):SizedBox(height: 0,),
                                                  SizedBox(
                                                    height: 0,
                                                  ),

                                                  InkWell(
                                                    onTap: () {
                                                      if (appointment.status ==
                                                          "Unpaid") {
                                                        pendingAmount = int
                                                            .parse(appointment
                                                                    .pendingAmount ??
                                                                "0");
                                                        paymentController.text =
                                                            pendingAmount
                                                                .toString();
                                                        showPaymentDialog(
                                                            context,
                                                            appointment
                                                                    .billId ??
                                                                "");
                                                      }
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
                                                      //width: 70,
                                                      child: Text(
                                                        appointment.status ==
                                                                "Paid"
                                                            ? 'Rs ${appointment.netAmount}'
                                                            : 'Rs ${appointment.pendingAmount}',
                                                        style: TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: appointment
                                                                        .status ==
                                                                    "Paid"
                                                                ? ArgonColors
                                                                    .greentick
                                                                : ArgonColors
                                                                    .orangeApp),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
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
                ),
              ),
            ],
          ),
          appointmentList != null && appointmentList!.isNotEmpty
              ? Positioned(
                  top: searchFlag ? 90 : 10,
                  right: 10,
                  child: IconButton(
                    icon: Icon(
                      Icons.filter_alt_outlined,
                      size: 30,
                      color: selectedFilters.isEmpty
                          ? ArgonColors.primary
                          : ArgonColors.green,
                    ),
                    onPressed: showFilterPopup,
                  ),
                )
              : SizedBox.shrink(),
          Positioned(
            top: searchFlag ? 100 : 20,
            right: appointmentList != null && appointmentList!.isNotEmpty
                ? 60
                : 10,
            child: GestureDetector(
              onTap: () async {
                setState(() {
                  isDateSelected = false;
                  /*startDate = null;
                  endDate = null;*/
                });
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return Dialog(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: StatefulBuilder(
                        builder: (BuildContext context, StateSetter setStateB) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  localText.selectDateRange,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 10),
                                if (startDate != null && endDate != null)
                                  Text(
                                    "${DateFormat('yyyy-MM-dd').format(startDate!)} to ${DateFormat('yyyy-MM-dd').format(endDate!)}",
                                    style: TextStyle(fontSize: 16),
                                  )
                                else if (startDate != null || endDate != null)
                                  Text(
                                    "${DateFormat('yyyy-MM-dd').format(startDate ?? endDate!)}",
                                    style: TextStyle(fontSize: 16),
                                  ),
                                SizedBox(height: 10),

                                /// ✅ Replaced CalendarDatePicker with TableCalendar for range selection
                                TableCalendar(
                                  focusedDay: startDate ?? DateTime.now(),
                                  firstDay: DateTime.now()
                                      .subtract(Duration(days: 30)),
                                  lastDay: DateTime(2100),
                                  rangeStartDay: startDate,
                                  rangeEndDay: endDate,
                                  enabledDayPredicate: (day) {
                                    // Disable future dates
                                    return !day.isAfter(DateTime.now());
                                  },
                                  calendarFormat: CalendarFormat.month,
                                  rangeSelectionMode:
                                      RangeSelectionMode.toggledOn,
                                  selectedDayPredicate: (day) =>
                                      isSameDay(day, startDate) ||
                                      isSameDay(day, endDate),
                                  onDaySelected: (selectedDay, focusedDay) {
                                    setStateB(() {
                                      if (startDate != null &&
                                          endDate == null &&
                                          selectedDay.isAfter(startDate!)) {
                                        endDate = selectedDay;
                                      } else if (startDate != null &&
                                          endDate == null &&
                                          selectedDay.isBefore(startDate!)) {
                                        endDate = startDate;
                                        startDate = selectedDay;
                                      } else {
                                        startDate = selectedDay;
                                        endDate = null;
                                      }
                                    });
                                  },
                                  onRangeSelected: (start, end, focusedDay) {
                                    setStateB(() {
                                      startDate = start;
                                      endDate = end;
                                    });
                                  },
                                  headerStyle: HeaderStyle(
                                    formatButtonVisible: false,
                                    titleCentered: true,
                                  ),
                                  calendarStyle: CalendarStyle(
                                    // ✅ Current date (today)
                                    todayDecoration: BoxDecoration(
                                      color: Colors
                                          .white, // ← change this to any color you want
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: ArgonColors.primary,
                                          width: 1.5),
                                    ),
                                    todayTextStyle: TextStyle(
                                      color: Colors
                                          .black, // ← text color for today's date
                                      // fontWeight: FontWeight.bold,
                                    ),
                                    rangeStartDecoration: BoxDecoration(
                                      color: ArgonColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    rangeEndDecoration: BoxDecoration(
                                      color: ArgonColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    rangeHighlightColor:
                                        ArgonColors.primary.withOpacity(0.2),
                                    selectedDecoration: BoxDecoration(
                                      color: ArgonColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    selectedTextStyle:
                                        TextStyle(color: Colors.white),
                                  ),
                                ),

                                SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();

                                    setState(() {
                                      if (startDate == null &&
                                          endDate == null) {
                                        isDateSelected = false;
                                      } else {
                                        isDateSelected = true;
                                      }
                                    });

                                    _getAllBills(
                                      startDate != null
                                          ? DateFormat("yyyy-MM-dd")
                                              .format(startDate!)
                                          : DateFormat("yyyy-MM-dd")
                                              .format(DateTime.now()),
                                      endDate != null
                                          ? DateFormat("yyyy-MM-dd")
                                              .format(endDate!)
                                          : DateFormat("yyyy-MM-dd").format(
                                              DateTime.now()
                                                  .add(Duration(days: 7))),
                                    );
                                  },
                                  child: Text(
                                    localText.save,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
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
                          );
                        },
                      ),
                    );
                  },
                );
              },
              child: Icon(
                Icons.calendar_today,
                color: isDateSelected ? ArgonColors.green : ArgonColors.primary,
              ),
            ),
          )

          /* Positioned(
            top: searchFlag ? 100 : 20,
            right:
            appointmentList != null && appointmentList!.isNotEmpty ? 60 : 10,
            child: GestureDetector(
              onTap: () async {
                setState(() {
                  isDateSelected = false;
                  startDate = null;
                  endDate = null;
                });
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return Dialog(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: StatefulBuilder(
                        builder: (BuildContext context, StateSetter setStateB) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  localText.selectDateRange,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18.sp,
                                  ),
                                ),
                                SizedBox(height: 10),
                                if (startDate != null && endDate != null)
                                  Text(
                                    "${DateFormat('yyyy-MM-dd').format(startDate!)} to ${DateFormat('yyyy-MM-dd').format(endDate!)}",
                                    style: TextStyle(fontSize: 16.sp),
                                  )
                                else if (startDate != null || endDate != null)
                                  Text(
                                    "${DateFormat('yyyy-MM-dd').format(startDate ?? endDate!)}",
                                    style: TextStyle(fontSize: 16.sp),
                                  ),
                                SizedBox(height: 10),
                                CalendarDatePicker(
                                  initialDate: startDate ?? DateTime.now(),
                                  firstDate: DateTime.now()
                                      .subtract(Duration(days: 30)),
                                  lastDate: DateTime(2100), //DateTime.now(),
                                  onDateChanged: (DateTime date) {
                                    setStateB(() {
                                      if (startDate == null) {
                                        startDate = date;
                                      } else if (endDate == null &&
                                          date.isAfter(startDate!)) {
                                        endDate = date;
                                      } else if (endDate == null &&
                                          date.isBefore(startDate!)) {
                                        endDate = startDate;
                                        startDate = date;
                                      } else {
                                        startDate = date;
                                        endDate = null;
                                      }
                                    });
                                  },
                                ),
                                SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();

                                    setState(() {
                                      if (startDate == null &&
                                          endDate == null) {
                                        isDateSelected = false;
                                        // selectedFilters.add("Date");
                                      } else {
                                        isDateSelected = true;
                                        // selectedFilters.add("Date");
                                      }
                                    });


                                    _getAllBills(
                                        startDate != null
                                            ? DateFormat("yyyy-MM-dd").format(startDate!)
                                            :  DateFormat("yyyy-MM-dd").format(DateTime.now()),
                                        endDate != null
                                            ? DateFormat("yyyy-MM-dd").format(endDate!)
                                            : DateFormat("yyyy-MM-dd").format(DateTime.now().add(Duration(days: 7)))
                                    );

                                  },
                                  child: Text(
                                    localText.save,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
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
                          );
                        },
                      ),
                    );
                  },
                );
              },
              child: Icon(
                Icons.calendar_today,
                color: isDateSelected ? ArgonColors.green : ArgonColors.primary,
              ),
            ),
          )*/
        ],
      ),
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
            String? billContent = billingDetailsResponse.sData?.billContent ?? "";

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

  void showShareOptions(BuildContext context, Bills appointment) {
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

                        String token=appointment.reportToken??'';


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
                        String billId=appointment.billId.toString();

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
}
