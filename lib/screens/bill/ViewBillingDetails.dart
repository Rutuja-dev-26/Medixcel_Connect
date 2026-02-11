import 'dart:convert';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Model/Bill/ViewBillingDetailsResponse.dart';

import '../../Controller/BillController.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Bill/BillListResponse.dart';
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

class BillingDetailScreen extends StatefulWidget {
  final String billNo;
  final Bills bills;

  const BillingDetailScreen(
      {super.key, required this.billNo, required this.bills});

  @override
  State<BillingDetailScreen> createState() => _BillingDetailScreenState();
}

class _BillingDetailScreenState extends State<BillingDetailScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  final box = GetStorage();
  BillData? billData;
  List<String> paymentModes = [];
  String selectedPaymentMode = 'Cash';
  num pendingAmount = 0;
  TextEditingController paymentController = TextEditingController();
  bool searchFlag = false;
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  @override
  void initState() {
    super.initState();
    final box = GetStorage();
    String? userTypeId = box.read(Constant.userTypeId);

    setState(() {
      if (userTypeId != "5") {
        paymentModes = ['Cash', 'Card', 'UPI'];
      } else {
        paymentModes = ['Cash', 'UPI'];
      }
    });
    _getBillDetails();
  }

  Future<void> _getBillDetails() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      BillController controller = BillController();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response =
            await controller.viewBillDetails(token, widget.billNo ?? "0");

        if (response != null) {
          ViewBillingDetailsResponse billingDetailsResponse =
              ViewBillingDetailsResponse.fromJson(response.data);
          print("bill responce:$response");
          if (billingDetailsResponse.sCode == 200) {
            setState(() {
              billData = billingDetailsResponse.sData?.billData!;
              if (billData?.patientDetails?.sPatientName != null) {
                billData?.patientDetails?.sPatientName = billData
                    ?.patientDetails?.sPatientName!
                    .split(' ')
                    .map((word) => word.isNotEmpty
                        ? word[0].toUpperCase() + word.substring(1)
                        : '')
                    .join(' ');
              }
            });
          } else {
            Utils.showToastMessage('${billingDetailsResponse.sMessage}');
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

  Future<void> _getBillPrint(String billNo) async {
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                padding: const EdgeInsets.all(11.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // LEFT SIDE TEXT
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: Text(
                            localText.details,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ),
            
                        Spacer(), // PUSH COLUMN TO THE RIGHT
            
                        // RIGHT SIDE COLUMN
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          // Align text inside column to right
                          children: [
                            Row(
                              children: [
                                Text(
                                  localText.visitNumber,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  " #${billData?.scheduleDetails?.iScheduleNo?.toString() ?? "N/A"}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              billData?.billDetails?.sBillNo ?? "N/A",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            )
                          ],
                        ),
                      ],
                    ),
            
                    // Dynamic Bill Details Rows
            
                    _buildDetailItem(
                      "${localText.patient} : ",
                      billData?.patientDetails?.sPatientName ?? "N/A"
            
                    ),
                    SizedBox(height: 2),
                    _buildDetailItem(
                        "${localText.amount} : ",
                      "₹${billData?.billDetails?.fPendingAmount ?? "0"}"
                    ),
                    SizedBox(height: 2),
                    /*_buildDetailItem(),
                    SizedBox(height: 8,),*/
                    _buildDetailItem(
                      localText.billDate,
                      billData?.billDetails?.dBillDate ?? "N/A",
                    ),
                    SizedBox(height: 2),
                    _buildDetailItem(
                      "${localText.visitDateTime} : ",
                      "${billData?.scheduleDetails?.iVisitDate ?? "N/A"} "
                          "${billData?.scheduleDetails?.iVisitTime != null ? DateFormat.jm().format(DateFormat("HH:mm").parse(billData!.scheduleDetails!.iVisitTime!)) : "N/A"}",
                    ),
                    SizedBox(height: 10),
            
            
                    /*_buildDetailRow(
                      localText.visitDate,
                      billData?.scheduleDetails?.iVisitDate ?? "N/A",
                      localText.pendingAmount,
                      "₹${billData?.billDetails?.fPendingAmount ?? "0"}",
                    ),*/
                    /*_buildDetailRow(
                      localText.visitTime,
                      billData?.scheduleDetails?.iVisitTime != null
                          ? DateFormat.jm().format(DateFormat("HH:mm")
                              .parse(billData!.scheduleDetails!.iVisitTime!))
                          : "N/A",
                      "",
                      "",
                    ),*/
            
                    Divider(thickness: 1, color: Colors.grey.shade300),
                    SizedBox(height: 10),
            
                    // Bill Items Section
                    /*Text(
                      localText.billItemsTitle,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: ArgonColors.blueApp,
                      ),
                    ),
                    SizedBox(height: 12),*/
            
                    /*Text(
                      localText.items,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),*/
            
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // LEFT SIDE — ITEMS TEXT
                        Text(
                          localText.items,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
            
                        Row(
                          children: [
                            // SHARE ICON
                            GestureDetector(
                              onTap: () async {
                                showShareOptions(context, '');
                              },
                              child: Icon(
                                Icons.share,
                                color: ArgonColors.primary,
                                size: 16,
                              ),
                            ),
                            SizedBox(width: 10),
                            // COLLECT BUTTON
                            if (widget.bills.status == "Unpaid")
                            GestureDetector(
                              onTap: () {
                                if (widget.bills.status == "Unpaid") {
                                  pendingAmount =
                                      int.parse(widget.bills.pendingAmount ?? "0");
                                  paymentController.text = pendingAmount.toString();
                                  showPaymentDialog(
                                      context, widget.bills.billId ?? "");
                                }
                              },
                              child: Container(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                /*decoration: BoxDecoration(
                                color: ArgonColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),*/
                                child: Text(
                                  localText.collect,
                                  style: TextStyle(
                                    color: ArgonColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    decorationColor:
                                        ArgonColors.primary, // 👈 UNDERLINE ADDED
                                    decorationThickness: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            
                    Divider(thickness: 2, color: ArgonColors.blueApp),
                    SizedBox(height: 10),
            
                    // Bill Items Mapping with Null Safety
                    billData?.billDetails?.aBillItems != null
                        ? Column(
                            children: billData!.billDetails!.aBillItems!
                                .asMap()
                                .entries
                                .map((entry) {
                              int index = entry.key;
                              var item = entry.value;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 0.0, horizontal: 16.0),
                                // padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${item.sItemName ?? ""}" +
                                            (billData?.billDetails?.iDoctorName !=
                                                        null &&
                                                    billData!.billDetails!
                                                        .iDoctorName!.isNotEmpty
                                                ? "\n with ${billData!.billDetails!.iDoctorName}"
                                                : ""),
                                        //localText.inClinic,
                                        /* "${index + 1}. ${item.sItemName ?? ""}" +
                                            (billData?.billDetails?.iDoctorName !=
                                                        null &&
                                                    billData!.billDetails!
                                                        .iDoctorName!.isNotEmpty
                                                ? "\n with ${billData!.billDetails!.iDoctorName}"
                                                : "") +
                                            " on ${billData?.scheduleDetails?.iVisitDate ?? "N/A"} at " +
                                            (billData?.scheduleDetails?.iVisitTime !=
                                                    null
                                                ? DateFormat.jm().format(
                                                    DateFormat("HH:mm").parse(
                                                        billData!.scheduleDetails!
                                                            .iVisitTime!))
                                                : "N/A") +
                                            localText.inClinic,*/
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.black,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    SizedBox(width: 8), // optional padding
                                    Text(
                                      "₹${item.fRate ?? "0"}",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          )
                        : Container(),
            
                    SizedBox(height: 10),
            
                    // Billing Summary
                    _buildBillingDetailItem(localText.totalLabel,
                        "₹${billData?.billDetails?.fGrandAmount ?? "0"}"),
                    _buildBillingDetailItem(localText.discountLabel,
                        "₹${billData?.billDetails?.fDiscount ?? "0"}"),
                    _buildBillingDetailItem(localText.taxesLabel,
                        "₹${billData?.billDetails?.fTax ?? "0"}"),
                    Divider(thickness: 1, color: Colors.grey.shade300),
                    _buildBillingDetailItem(localText.netAmountLabel,
                        "₹${billData?.billDetails?.fNetAmount ?? "0"}"),
                    Divider(thickness: 1, color: Colors.grey.shade300),
                    _buildBillingDetailItem(localText.paidAmountLabel,
                        "₹${billData?.billDetails?.fPaidAmount ?? "0"}"),
                    _buildBillingDetailItem(localText.pendingAmount,
                        "₹${billData?.billDetails?.fPendingAmount ?? "0"}"),
            
                    if (billData?.billDetails?.aBillPayments != null &&
                        billData!.billDetails!.aBillPayments!.isNotEmpty) ...[
                      Divider(thickness: 1, color: Colors.grey.shade300),
                      SizedBox(height: 10),
                      Text(
                        "Payments",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ArgonColors.muted,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            // Header Row
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      "SNo",
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      "Date",
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      "Detail",
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(thickness: 2, color: ArgonColors.blueApp),
            
                            // Payment Details
                            ...billData!.billDetails!.aBillPayments!
                                .asMap()
                                .entries
                                .map((entry) {
                              int index = entry.key;
                              var payment = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        "${index + 1}",
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.black),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        "${payment.dPaymentDate ?? ''}",
                                        // Handle null date
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.black),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        "Paid ₹${payment.fAmount ?? '0.00'} by ${payment.sPaymentmode ?? ''}",
                                        // Handle null values
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.black),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to create two items in one row
  Widget _buildDetailRow(
      String title1, String value1, String title2, String value2) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(child: _buildDetailItem(title1, value1)),
          SizedBox(width: 10), // Space between the two items
          Expanded(child: _buildDetailItem(title2, value2)),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title + ' ',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),

        // This allows the value text to wrap on next line
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
            maxLines: 10,
            overflow: TextOverflow.visible, // allow wrapping
            softWrap: true,
          ),
        ),
      ],
    );
  }

  // Helper method to create a single billing detail item
 /* Widget _buildDetailItem(String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title + ' ',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }*/


  // Helper method to create a billing breakdown item
  Widget _buildBillingDetailItem(String title, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 12),
          ),
          Text(
            amount,
            style: TextStyle(fontSize: 12, color: ArgonColors.blueApp),
          ),
        ],
      ),
    );
  }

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
            padding: EdgeInsets.all(12),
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
                SizedBox(height: 10),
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
                SizedBox(height: 10),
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
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return SingleChildScrollView(
                  child: Container(
                    padding: EdgeInsets.all(12),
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
                        SizedBox(height: 10),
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
                        SizedBox(height: 20),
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
            Navigator.pop(context); // close dialog

            Navigator.pop(context, true); // return `true` to previous screen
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

  void showShareOptions(BuildContext context, String appointmentId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: EdgeInsets.all(0),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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

                        String token=widget.bills.reportToken??'';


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
                  SizedBox(width: 10),
                  Expanded(
                    child: _animatedShareTileBottom(
                      title: "Bill",
                      icon: Icons.receipt_long_outlined,
                      gradientColors: [Colors.orange, Colors.deepOrangeAccent],
                      onTap: () async {
                        Navigator.pop(context);
                        String billId=widget.bills.billId.toString();

                        if (billId.isNotEmpty) {
                          _getBillPrint(billId);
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
