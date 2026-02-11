

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Model/Abha/Auth/abha_generate_token.dart';
import 'package:outpatient_department/Model/Abha/Auth/abha_generate_token_status.dart';
import 'package:outpatient_department/Model/Abha/Create/aadhaar/create_aadhaar_response.dart';
import 'package:outpatient_department/Model/Abha/Create/mobile/abha_suggestion_model.dart';
import 'package:outpatient_department/constants/Theme.dart';

import '../../Controller/AbhaController.dart';
import '../../Controller/PatientController.dart';
import '../../Model/Abha/Auth/abha_auth_initiate.dart';
import '../../Model/Abha/Create/Exisiting/health_card_resposne.dart';
import '../../Model/Abha/Create/Exisiting/profile_existing.dart';
import '../../Model/Abha/Create/Exisiting/send_otp_existing.dart';
import '../../Model/Abha/Create/Exisiting/verify_otp_existing.dart';
import '../../Model/Abha/Create/aadhaar/aadhaar_send_otp.dart';
import '../../Model/Abha/Create/aadhaar/verify_otp_aadhaar.dart';
import '../../Model/Abha/Create/get_districts.dart';
import '../../Model/Abha/Create/get_states.dart';
import '../../Model/Abha/Create/mobile/mobile_create_address_response.dart';
import '../../Model/Abha/Create/mobile/mobile_link_abha_address.dart';
import '../../Model/Abha/Create/mobile/verify_otp_mobile.dart';
import '../../Model/Abha/Create/search_availability_response.dart';
import '../../Model/Abha/fetch_modes_response.dart';
import '../../Model/Abha/link_abha_profile_response.dart';
import '../../Model/Abha/send_otp_response.dart';
import '../../Model/Abha/verify_otp_response.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../Model/patient/AddPatientResponse.dart';
import '../../Model/patient/search_patient.dart';
import '../../constants/Constant.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';
import '../appointment/appointment_screen.dart';

class ABHAScreen extends StatefulWidget {
  const ABHAScreen({super.key});
  @override
  State<ABHAScreen> createState() => _ABHAScreenState();
}

class _ABHAScreenState extends State<ABHAScreen> {
  TextEditingController abhaIdController = new TextEditingController();
  TextEditingController mobileController = new TextEditingController();
  TextEditingController otpController = new TextEditingController();
  TextEditingController aadhaarController = new TextEditingController();

  bool verifyAbhaFlag = false;
  bool searchFlag = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(child: createVerifyAbha(context),);
  }

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  var abhaIdEnd = '@sbx';

  var _base64HealthcardID = '';

  String clinicToken = '';
  @override
  void initState() {

    var box = GetStorage();
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse = SelectClinicResponse.fromJson(json.decode(clinicResponse));
    clinicToken = selectClinicResponse.sData!.sAuthToken!;

    abhaIdController.addListener(_filterAbhaId);

    listABHAID.add(ABHAID('rohit@inde', true));
    listABHAID.add(ABHAID('aagg@www', true));
    listABHAID.add(ABHAID('qqq@ooo', false));
    listABHAID.add(ABHAID('vvv@popo', false));
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);

    _getStates();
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

  void _filterAbhaId() {

    if(abhaIdController.text.isNotEmpty){
      verifyAbhaFlag = true;
    }
    else {
      verifyAbhaFlag = false;
    }
    setState(() {
      verifyAbhaFlag;
    });
  }

  Widget _buildRow(String label, Widget widget, double height) {
    return Row(
      children: [
        Container(
          height: height,
          width: 120.w, // Fixed width for the label
          child: Align(
            alignment: Alignment
                .centerLeft, // Align label to the left and center vertically
            child: Text(label, style: TextStyle(fontSize: 12.sp)),
          ),
        ),
        SizedBox(width: 10.sp),
        Expanded(
          child: Container(
            height: height,
            child: widget,
          ),
        ),
      ],
    );
  }

  void _showStateSelectionPopup(StateSetter setStatea) {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 140, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: 300, // Set width for the popup
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      style: TextStyle(fontSize: 11.sp),
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(fontSize: 11.sp),
                        labelText: 'Search State',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {}); // Trigger rebuild on search
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                        height: 200, // Set a height for the list
                        child: getStates?.sData!=null
                            ?ListView(
                          children: getStates.sData!
                              .where((val) => val.stateName!
                              .toLowerCase()
                              .contains(_searchController.text.toLowerCase()))
                              .map((val) {
                            return ListTile(
                              title: Text(
                                '${val.stateName}',
                                style: TextStyle(fontSize: 11.sp),
                              ),
                              onTap: () {
                                setStatea(() {
                                  selectedState = val;
                                  patientStateController.text = selectedState.stateName??'';
                                  _getDistricts();// Update selected doctor
                                });
                                Navigator.pop(context); // Close the popup
                                // Call setState in the parent widget to update UI
                                this.setState(() {});
                              },
                            );
                          }).toList(),
                        )
                            :Center(
                            child: Text('No record found')

                        )
                    ),
                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context); // Close the popup
                        },
                        child: Text(
                          'Close',
                          style: TextStyle(color: ArgonColors.blueApp, fontSize: 11.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showDistrictSelectionPopup(StateSetter setStatea) {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 140, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: 300, // Set width for the popup
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      style: TextStyle(fontSize: 11.sp),
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(fontSize: 11.sp),
                        labelText: 'Search State',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {}); // Trigger rebuild on search
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                        height: 200, // Set a height for the list
                        child: getDistricts?.sData!=null
                            ?ListView(
                          children: getDistricts.sData!
                              .where((val) => val.name!
                              .toLowerCase()
                              .contains(_searchController.text.toLowerCase()))
                              .map((val) {
                            return ListTile(
                              title: Text(
                                '${val.name}',
                                style: TextStyle(fontSize: 11.sp),
                              ),
                              onTap: () {
                                setStatea(() {
                                  selectedDistrict = val;
                                  patientDistrictController.text = selectedDistrict.name??'';
                                });
                                Navigator.pop(context); // Close the popup
                                // Call setState in the parent widget to update UI
                                this.setState(() {});
                              },
                            );
                          }).toList(),
                        )
                            :Center(
                            child: Text('No record found')

                        )
                    ),
                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context); // Close the popup
                        },
                        child: Text(
                          'Close',
                          style: TextStyle(color: ArgonColors.blueApp, fontSize: 11.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget createVerifyAbha(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      drawerEnableOpenDragGesture: false,
      backgroundColor: ArgonColors.white,
      drawer: ArgonDrawer(currentPage: ''),
      appBar: CustomAppBar(
        doctorName: Constant.doctorname,
        clinicName: Constant.clinicName,
        scaffoldKey: _scaffoldKey,
        isABDMEnabled: isABDMEnabled,
        onRefresh: (bool value){
          setState(() {
            searchFlag = !searchFlag;
          });
        },
      ),
      body: Padding(
        padding: EdgeInsets.all(10),
        child: Column(children: [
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
              onCloseButtonClick:  (bool? value) {
                setState(() {
                  searchFlag = value!;
                });
              },
            ),
          SizedBox(height: 20,),
          Container(
            width: 240.w,
            //color: Colors.red,
            alignment: Alignment.center,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                localText.healthIdAbhaAddress,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(height: 15,),
          Padding(
            padding: EdgeInsets.all(0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                Container(
                  width: 250.w,
                  child: Row(
                    children: [
                      Container(
                        child: Container(
                          alignment: Alignment.center,
                          width: 180.w,
                          height: 35.h,
                          child:
                          TextFormField(
                            //readOnly: verifyAbhaFlag==true?true:false,
                            controller: abhaIdController,
                            style: TextStyle(
                              fontSize: 11,
                            ),
                            //keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: localText.healthId,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(5),
                                      bottomLeft: Radius.circular(5)),
                                  borderSide: BorderSide(color: ArgonColors.primary)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(5),
                                      bottomLeft: Radius.circular(5)),
                                  borderSide: BorderSide(color: ArgonColors.primary)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(5),
                                    bottomLeft: Radius.circular(5)),
                                borderSide: BorderSide(color: ArgonColors.primary),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                //vertical: 14.sp,
                                horizontal: 16.sp,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter Health ID';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      Container(
                        child: Container(
                          // color: Colors.grey[100],
                          alignment: Alignment.center,
                          width: 70.w,
                          height: 35.h,
                          child:
                          TextFormField(

                            //readOnly: verifyAbhaFlag==true?true:false,
                            // controller: abhaIdController,
                            readOnly: true,
                            style: TextStyle(
                              fontSize: 11,
                            ),
                            //keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              fillColor: Colors.grey[150],
                              hintText: abhaIdEnd,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(5),
                                      bottomRight: Radius.circular(5)),
                                  borderSide: BorderSide(color: Colors.grey)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(5),
                                      bottomRight: Radius.circular(5)),
                                  borderSide: BorderSide(color: Colors.grey)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(5),
                                    bottomRight: Radius.circular(5)),
                                borderSide: BorderSide(color: Colors.grey),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                //vertical: 14.sp,
                                horizontal: 16.sp,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter Health ID';
                              }
                              return null;
                            },
                          ),
                        ),
                      )
                    ],),
                )
                ,
                /*Container(
                alignment: Alignment.center,
                width: 80.w,
                height: 30.h,
                child: TextFormField(
                  readOnly: true,
                  // controller: usernameController,
                  style: TextStyle(fontSize: 11, color: ArgonColors.white),
                  keyboardType: TextInputType.number,
                  //initialValue: abhaIdEnd,
                  decoration: InputDecoration(
                    fillColor: verifyAbhaFlag?ArgonColors.primary:Colors.grey,
                    filled: true,
                    hintStyle:TextStyle(fontSize: 12, color: ArgonColors.white, fontWeight: FontWeight.bold,) ,
                    hintText: 'Verify' ,
                    border: OutlineInputBorder(

                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(5),
                            bottomRight: Radius.circular(5)),
                        borderSide: BorderSide(color: verifyAbhaFlag?ArgonColors.primary:Colors.grey)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(5),
                            bottomRight: Radius.circular(5)),
                        borderSide: BorderSide(color: verifyAbhaFlag?ArgonColors.primary:Colors.grey)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                          topRight: Radius.circular(5),
                          bottomRight: Radius.circular(5)),
                      borderSide: BorderSide(color: verifyAbhaFlag?ArgonColors.primary:Colors.grey),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.sp,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter ABHA ID';
                    }
                    return null;
                  },
                ),
              ),*/
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () {
                      if(abhaIdController.text.isNotEmpty){
                        _fetch_modes();
                      }
                      else {
                        Utils.showToastMessage('Please enter Health ID');
                      }
                    },
                    child: Container(
                      width: 250.w,
                      height: 35.h,
                      //padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: ArgonColors.primary,
                        borderRadius: BorderRadius.circular(5.0),
                        border: Border.all(
                            color: ArgonColors.primary, width: 1.w),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          localText.verify,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () {
                      refresh();
                      showUserDialog();
                    },
                    child: Container(
                      width: 250.w,
                      height: 35.h,
                      //padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: ArgonColors.orangeApp,
                        borderRadius: BorderRadius.circular(5.0),
                        border: Border.all(
                            color: ArgonColors.orangeApp, width: 1.w),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          localText.createAbha,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],),
      ),);
  }

  String dropdownvalue = '';
  // List of items in our dropdown menu
  var items = [
    'Mobile',
    'Aadhaar',
  ];
  List<ABHAID> listABHAID = [];
  List<AvailableAbhaNumbers> availableAbhaNumbers = [];
  int availableAbhaNumbersSelectedIndex = -1;

  var checkedValue = false;
  var checkedIAgreeValue_1 = false;
  var checkedIAgreeValue_2 = false;
  var checkedIAgreeValue_3 = false;
  var checkedIAgreeValue_4 = false;
  var checkedIAgreeValue_5 = false;
  var checkedIAgreeValue_6 = false;
  /*var igree1 =
      'I intend to create Ayushman Bharat Health Account Number (“ABHA number”) and Ayushman Bharat Health Account address (“ABHA Address”) using a document other than Aadhaar. (Click here to proceed further)';
  var igree2 =
      'I consent to the usage of my ABHA address and ABHA number for linking my legacy (past) government health records and those which will be generated during this encounter.';
  var igree3 =
      'I authorize the sharing of all my health records with healthcare provider(s) for the purpose of providing healthcare services to me during this encounter.';
  var igree4 =
      'I consent to the anonymization and subsequent use of my government health records for public health purposes.';
  var igree5 =
      'I, confirm that I have duly informed and explained the beneficiary of the contents of consent for the aforementioned purposes.';
  var igree6 =
      'I have been explained about the consent as stated above and hereby provide my consent for the aforementioned purposes.';
*/

  bool checkavailableAbha = true;
  bool availableAbha = false;
  bool linkExistAbha = false;
  bool healthCardShow = false;
  bool sendOtpAbha = false;
  bool createViaAbha = false;
  bool termCondFlag = false;
  bool showLinkAbhaIdList = false;

  var _selectedAbhaIDValue;

  void refresh() {
    dropdownvalue = '';
    mobileController.text ='';
    checkavailableAbha = true;
    availableAbha = false;
    linkExistAbha = false;
    sendOtpAbha = false;
    createViaAbha = false;
    termCondFlag = false;
    showLinkAbhaIdList = false;
    healthCardShow = false;
    _selectedAbhaIDValue = '';
    checkedValue = false;
    checkedIAgreeValue_2 = false;
    checkedIAgreeValue_3 = false;
    checkedIAgreeValue_1 = false;
    checkedIAgreeValue_4 = false;
    checkedIAgreeValue_5 = false;
    checkedIAgreeValue_6 = false;
    otpController.text='';

    firstNameController.text='';
    firstMiddleController.text='';
    lastNameController.text='';
    mobileCreateController.text='';
    patientEmailController.text='';
    dobController.text='';
    patientStateController.text='';
    patientDistrictController.text='';
    patientPinCodeController.text='';
    patientAddressController.text='';
    txtABHAIDMobileController.text='';
    createMobileAadhharView = true;
  }



  @override
  Widget createAbhaAddress(BuildContext context, StateSetter setStateDialog) {
    final localText = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(15),
      child: Column(children: [

        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            localText.mobileNumber,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(height: 5,),
        TextFormField(
          //readOnly: verifyAbhaFlag==true?true:false,
          controller: mobileController,
          style: TextStyle(
            fontSize: 11,
          ),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: localText.mobileNumber,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5)),
                borderSide: BorderSide(color: Colors.grey)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5)),
                borderSide: BorderSide(color: Colors.grey)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(5)),
              borderSide: BorderSide(color: Colors.grey),
            ),
            contentPadding: EdgeInsets.symmetric(
              //vertical: 14.sp,
              horizontal: 16.sp,
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter mobile number';
            }
            return null;
          },
        ),

        //SizedBox(height: 20,),
        if(checkavailableAbha)
          Padding(
            padding: EdgeInsets.only(top:20),
            child: Align(
              alignment: Alignment.center,
              child: InkWell(
                onTap: () {

                  if(mobileController.text.isNotEmpty){
                    _searchAvailability(mobileController.text, setStateDialog);
                  }
                  else {
                    Utils.showToastMessage('Please enter mobile number');
                  }


                },
                child: Container(
                  width: 240.w,
                  height: 30.h,
                  //padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: ArgonColors.orangeApp,
                    borderRadius: BorderRadius.circular(5.0),
                    border: Border.all(
                        color: ArgonColors.orangeApp, width: 1.w),
                  ),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      localText.checkAvailableAbhaAddress,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),



        if(availableAbha)
          Column(children: [
            //SizedBox(height: 20,),
            Container(
              /*padding: EdgeInsets.all(15),

            //width: 240.w,
            //height: 50.h,
            //padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.0),
              border: Border.all(color: Colors.blue, width: 1.w),
            ),*/
              child: ListView.builder(
                // primary: false,
                  shrinkWrap: true,
                  itemCount: availableAbhaNumbers.length ?? 0,
                  itemBuilder: (BuildContext context, int index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: (){

                          setStateDialog(() {
                            availableAbhaNumbersSelectedIndex = index;
                          });

                        },
                        child: Container(
                          padding: EdgeInsets.all(15),
                          //width: 240.w,
                          //height: 50.h,
                          //padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(color: (availableAbhaNumbersSelectedIndex == index)?ArgonColors.blueApp:Colors.grey, width: (availableAbhaNumbersSelectedIndex == index)?1.5.w:1.w),
                          ),
                          child: Column(children: [
                            Row(children: [
                              Expanded(flex:1,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    localText.abhaNumber,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                      //fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),),
                              Text(
                                ':  ',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                  //fontWeight: FontWeight.bold,
                                ),
                              ),
                              Expanded(flex:2,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    availableAbhaNumbers[index].aBHANumber??'',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                      //fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),)
                            ],),
                            Row(children: [
                              Expanded(flex:1,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    localText.name,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                      //fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),),
                              Text(
                                ':  ',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                  //fontWeight: FontWeight.bold,
                                ),
                              ),
                              Expanded(flex:2,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    availableAbhaNumbers[index].name??'',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                      //fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),)
                            ],),
                            Row(children: [
                              Expanded(flex:1,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                      //fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),),
                              Text(
                                '   ',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                  //fontWeight: FontWeight.bold,
                                ),
                              ),
                              Expanded(flex:2,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    availableAbhaNumbers[index].gender!=null?
                                    '(${availableAbhaNumbers[index].gender??''})':'',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                      //fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),)
                            ],),
                          ],),
                        ),
                      ),
                    );
                  }),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () {
                        dropdownvalue='';
                        _sendOTPLinkExisting(setStateDialog);
                      },
                      child: Container(
                        width: 100.w,
                        height: 30.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: ArgonColors.orangeApp,
                          borderRadius: BorderRadius.circular(5.0),
                          border: Border.all(
                              color: ArgonColors.orangeApp, width: 1.w),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            localText.linkExisting,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10,),
                  Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () {
                        setStateDialog(() {
                          dropdownvalue = 'Mobile';
                          linkExistAbha =false;
                          availableAbha =false;
                          createViaAbha =true;
                          termCondFlag =true;
                        });

                      },
                      child: Container(
                        width: 100.w,
                        height: 30.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: ArgonColors.orangeApp,
                          borderRadius: BorderRadius.circular(5.0),
                          border: Border.all(
                              color: ArgonColors.orangeApp, width: 1.w),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            localText.createNew,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],),
            ),
          ],),

        if(createViaAbha)
          Column(children: [
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                localText.createVia,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.0),
                  border: Border.all(
                      color: ArgonColors.blueApp,
                      style: BorderStyle.solid,
                      width: 0.50),
                ),
                child: DropdownButton(
                  isExpanded: true,
                  isDense: true,
                  // Initial Value
                  value: dropdownvalue,
                  underline: SizedBox(),
                  // Down Arrow Icon
                  icon: const Icon(Icons.keyboard_arrow_down),

                  // Array list of items
                  items: items.map((String items) {
                    return DropdownMenuItem(
                      value: items,
                      child: Text(
                        items,
                        style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 11.sp),
                      ),
                    );
                  }).toList(),
                  // After selecting the desired option,it will
                  // change button value to selected value
                  onChanged: (String? newValue) {

                    setStateDialog(() {
                      dropdownvalue = newValue!;
                    });
                  },
                ),
              ),
            ),
            SizedBox(height: 25,)
          ],),

        if(createViaAbha&& dropdownvalue == 'Aadhaar')
          Column(children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                localText.aadhaarNumber,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 10,),
            TextFormField(
              //readOnly: verifyAbhaFlag==true?true:false,
              controller: aadhaarController,
              style: TextStyle(
                fontSize: 11,
              ),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: localText.aadhaarNumber,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                    borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                    borderSide: BorderSide(color: Colors.grey)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                contentPadding: EdgeInsets.symmetric(
                  //vertical: 14.sp,
                  horizontal: 16.sp,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter aadhaar number';
                }
                return null;
              },
            ),
            SizedBox(height: 15,),
          ],),

        Visibility(
          visible: termCondFlag,
          child: Column(
            children: [
              Container(
                //width: 240.w,
                height: 50.h,
                //padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: ArgonColors.blueApp, width: 1.w),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '    ${localText.iHerebyDeclareThat}:',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Padding(
                padding: EdgeInsets.only(left: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    //const SizedBox(width: 10),
                    Checkbox(
                      // tristate: true, // Example with tristate
                      value: checkedValue,
                      onChanged: (bool? newValue) {
                        setStateDialog(() {
                          checkedValue = newValue!;
                          checkedIAgreeValue_1 = newValue;
                          checkedIAgreeValue_2 = newValue;
                          checkedIAgreeValue_3 = newValue;
                          checkedIAgreeValue_4 = newValue;
                          checkedIAgreeValue_5 = newValue;
                          checkedIAgreeValue_6 = newValue;
                          sendOtpAbha = true;
                        });
                      },
                    ),
                    // const SizedBox(width: 10),
                     Text(
                      localText.agreeAll,
                      style: TextStyle(
                          fontSize: 11.0, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                //width: 240.w,
                //height: 50.h,
                //padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: ArgonColors.blueApp, width: 1.w),
                ),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //  const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_1,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_1 = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              localText.igree1,
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //  const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_2,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_2 = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              localText.igree2,
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //  const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_3,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_3 = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              localText.igree3,
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //  const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_4,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_4 = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              localText.igree4,
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //  const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_5,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_5 = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              localText.igree5,
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //  const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_6,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_6 = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              localText.igree6,
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),



        if(sendOtpAbha)
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () {
                if(dropdownvalue == 'Aadhaar'){
                  if(aadhaarController.text.isNotEmpty)
                  {
                    _aadhaarOTPABHA(sendOTP, setStateDialog);
                  }
                  else {
                    Utils.showToastMessage('Please enter aadhaar number');
                  }

                }
                else {
                  _aadhaarOTPABHA(sendOTP, setStateDialog);
                }



              },
              child: Padding(
                padding: EdgeInsets.only(top: 20),
                child: Container(
                  width: 100.w,
                  height: 30.h,
                  //padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: ArgonColors.orangeApp,
                    borderRadius: BorderRadius.circular(5.0),
                    border: Border.all(
                        color: ArgonColors.orangeApp, width: 1.w),
                  ),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      localText.sendOtp,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if(linkExistAbha)
          Column(children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                localText.enterOtp,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 5,),
            TextFormField(
              //readOnly: verifyAbhaFlag==true?true:false,
              controller: otpController,
              style: TextStyle(
                fontSize: 11,
              ),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: localText.enterOtp,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                    borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                    borderSide: BorderSide(color: Colors.grey)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                contentPadding: EdgeInsets.symmetric(
                  //vertical: 14.sp,
                  horizontal: 16.sp,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter OTP';
                }
                return null;
              },
            ),
            Padding(
              padding: EdgeInsets.only(top: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () {

                        if(dropdownvalue == 'Aadhaar'){
                          if(otpController.text.isNotEmpty)
                          {
                            _aadhaarOTPABHA(verifyOTP, setStateDialog);
                          }
                          else {
                            Utils.showToastMessage('Please enter OTP');
                          }

                        }
                        else if(dropdownvalue == 'Mobile'){
                          if(otpController.text.isNotEmpty)
                          {
                            _aadhaarOTPABHA(verifyOTP, setStateDialog);
                          }
                          else {
                            Utils.showToastMessage('Please enter OTP');
                          }

                        }
                        else {
                          if(otpController.text.isNotEmpty){
                            _verifyOTPLinkExisting(setStateDialog, otpController.text);
                          }
                          else {
                            Utils.showToastMessage('Please enter OTP');
                          }
                        }

                      },
                      child: Container(
                        width: 100.w,
                        height: 30.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: ArgonColors.orangeApp,
                          borderRadius: BorderRadius.circular(5.0),
                          border: Border.all(
                              color: ArgonColors.orangeApp, width: 1.w),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            localText.verifyOtp,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10,),
                  Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () {

                        if(dropdownvalue == 'Aadhaar'){
                          if(aadhaarController.text.isNotEmpty)
                          {
                            _aadhaarOTPABHA(sendOTP, setStateDialog);
                          }
                          else {
                            Utils.showToastMessage('Please enter aadhaar number');
                          }

                        }
                        else {
                          _aadhaarOTPABHA(sendOTP, setStateDialog);
                        }

                      },
                      child: Container(
                        width: 100.w,
                        height: 30.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: ArgonColors.orangeApp,
                          borderRadius: BorderRadius.circular(5.0),
                          border: Border.all(
                              color: ArgonColors.orangeApp, width: 1.w),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            localText.resendOtp,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],),
            ),
          ],),


        Visibility(
            visible: (showLinkAbhaIdList),
            child: Column(
              children: [
                if(listABHAID.length > 0)
                ListView.builder(
                    primary: false,
                    shrinkWrap: true,
                    itemCount: listABHAID.length ?? 0,
                    itemBuilder: (BuildContext context, int index) {
                      return RadioListTile(
                        dense: true,
                        title: Text(listABHAID[index].abhaId ?? '',
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                        // Display the title for option 1
                        // subtitle: Text('Subtitle for Option 1'), // Display a subtitle for option 1
                        value: listABHAID[index].abhaId ?? '',
                        // Assign a value of 1 to this option
                        groupValue: _selectedAbhaIDValue,
                        // Use _selectedValue to track the selected option
                        onChanged: (value) {
                          setStateDialog(() {
                            _selectedAbhaIDValue = value!; // Update _selectedValue when option 1 is selected
                          });
                        },
                      );
                    }),
                if(listABHAID.length > 0)
                SizedBox(
                  height: 10,
                ),
                Container(
                  child: Row(
                    children: [
                      if(listABHAID.length > 0)
                      Align(
                        alignment: Alignment.center,
                        child: InkWell(
                          onTap: () {
                            if (dropdownvalue == 'Aadhaar') {
                              _healthCardLinkExisting(setStateDialog, verifyOtpAadhaar?.sData?.tokens?.token??'');
                              _profileLinkExisting(setStateDialog, verifyOtpAadhaar?.sData?.tokens?.token??'');
                            }
                            else {
                              if(_selectedAbhaIDValue!=null){
                                _mobileCreateLinkExisitingABHA(setStateDialog);
                              }

                            }

                          },
                          child: Container(
                            padding: const EdgeInsets.only(left: 10.0, right: 10),
                            //width: 100.w,
                            height: 30.h,
                            //padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: ArgonColors.orangeApp,
                              borderRadius: BorderRadius.circular(5.0),
                              border: Border.all(
                                  color: ArgonColors.orangeApp, width: 1.w),
                            ),
                            child: Align(
                              alignment: Alignment.center,
                              child: Text(
                                localText.useExisting,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if(listABHAID.length > 0)
                      SizedBox(width: 10,),
                      Align(
                        alignment: Alignment.center,
                        child: InkWell(
                          onTap: () {
                            mobileCreateController.text= mobileController.text;
                            crateNewABHADialog(setStateDialog);
                          },
                          child: Container(
                            padding: const EdgeInsets.only(left: 10.0, right: 10),
                            // width: 100.w,
                            height: 30.h,
                            //padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: ArgonColors.orangeApp,
                              borderRadius: BorderRadius.circular(5.0),
                              border: Border.all(
                                  color: ArgonColors.orangeApp, width: 1.w),
                            ),
                            child: Align(
                              alignment: Alignment.center,
                              child: Text(
                                localText.createNew,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            )),

        if(healthCardShow)
          _showHealthCard(),


        /*SizedBox(
          height: 20,
        ),
        Text(
          '$dropdownvalue${' No.'}',
          style: TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
              fontSize: 11.sp),
          textAlign: TextAlign.center,
        ),*/
      ],),
    );
  }

  void showUserDialog() {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.white /*.withOpacity(0.6)*/,
      // Background color
      barrierDismissible: false,
      barrierLabel: 'Dialog',
      transitionDuration: Duration(milliseconds: 400),
      pageBuilder: (context, se, ___) {
        return WillPopScope(
          onWillPop: () async {
            Navigator.pop(context);
            Navigator.pop(context);
            return true;
          },
          child: StatefulBuilder(// You need this, notice the parameters below:
              builder: (BuildContext context, StateSetter setStateDialog) {
                final localText = AppLocalizations.of(context)!;
                return Scaffold(
                  backgroundColor: Colors.white,
                  body: Container(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 50,),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Text(localText.createAbhaAddress,
                                    style:
                                    TextStyle(color: Colors.black, fontSize: 18)),
                                Spacer(),
                                InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.pop(context);
                                      refresh();
                                    },
                                    child: Icon(Icons.close))
                              ],
                            ),
                          ),
                          createAbhaAddress(context, setStateDialog),
                          /*Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: SizedBox(
                              width: 125.w,
                              height: 40.h,
                              child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () {
                                    //_validateTableOne();
                                  },
                                  child: Text(
                                    'Submit',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  )),
                            ),
                          ),*/
                        ],
                      )

                      ,
                    ),
                  ),
                );
              }),
        );
      },
    );
  }

  var _base64 = 'iVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAIAAADTED8xAAADMElEQVR4nOzVwQnAIBQFQYXff81RUkQCOyDj1YOPnbXWPmeTRef+/3O/OyBjzh3CD95BfqICMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMO0TAAD//2Anhf4QtqobAAAAAElFTkSuQmCC';

  void crateNewABHADialog(StateSetter setStateDialog) {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.white /*.withOpacity(0.6)*/,
      // Background color
      barrierDismissible: false,
      barrierLabel: 'Dialog',
      transitionDuration: Duration(milliseconds: 400),
      pageBuilder: (context, se, ___) {
        return StatefulBuilder(// You need this, notice the parameters below:
            builder: (BuildContext context, StateSetter setDialogState) {
              final localText = AppLocalizations.of(context)!;
              return Scaffold(
                backgroundColor: Colors.white,
                body: Container(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 30,),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Text(localText.createAbha,
                                  style:
                                  TextStyle(color: Colors.black, fontSize: 18)),
                              Spacer(),
                              InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: Icon(Icons.close))
                            ],
                          ),
                        ),
                        _buildTableOne(setDialogState),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: SizedBox(
                            width: 150.w,
                            height: 40.h,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: InkWell(
                                onTap: () {
                                  if (dropdownvalue == 'Aadhaar') {
                                    if(txtABHAIDMobileController.text.isNotEmpty){
                                      _aadhaarCreateABHA(setStateDialog);
                                    }
                                    else {
                                      Utils.showToastMessage('Please enter AHBAID');
                                    }
                                  }
                                  else {

                                    if(createMobileAadhharView){
                                      _submitDetailsMobile(setDialogState);

                                    }
                                    else {
                                      if(txtABHAIDMobileController.text.isNotEmpty){
                                        _mobileCreateABHA(setStateDialog);
                                      }
                                      else {
                                        Utils.showToastMessage('Please enter AHBAID');
                                      }

                                    }
                                  }

                                },
                                child: Container(
                                  width: 150.w,
                                  height: 30.h,
                                  //padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    color: ArgonColors.orangeApp,
                                    borderRadius: BorderRadius.circular(5.0),
                                    border: Border.all(
                                        color: ArgonColors.orangeApp, width: 1.w),
                                  ),
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: Text(
                                      (createMobileAadhharView)?
                                      localText.submit:localText.createAbhaAddress,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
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
            });
      },
    );
  }

  TextEditingController firstNameController = TextEditingController();
  TextEditingController firstMiddleController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController mobileCreateController = TextEditingController();
  TextEditingController patientEmailController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController patientStateController = TextEditingController();
  TextEditingController patientDistrictController = TextEditingController();
  TextEditingController patientPinCodeController = TextEditingController();
  TextEditingController patientAddressController = TextEditingController();
  TextEditingController txtABHAIDMobileController = TextEditingController();

  String? gender_dropdownvalue;

  var genderItems = [
    'Male',
    'Female',
    'Other',
  ];


  bool createMobileAadhharView = true;
  //Create new abha address view
  Widget _buildTableOne(StateSetter setDialogState) {
    final localText = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          //For mobile
          if (dropdownvalue == 'Mobile'&& createMobileAadhharView)
            Table(
              border: TableBorder.all(color: Colors.grey, width: 1),
              children: [
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('${localText.firstName}*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: firstNameController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: localText.enterFirstName,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(localText.middleName,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: firstMiddleController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: localText.enterMiddleName,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('${localText.lastName}*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: lastNameController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: localText.enterLastName,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        localText.gender,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(left: 8),
                      height: 40.h,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 15.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5.0),
                        ),
                        child: DropdownButton(
                          isDense: true,
                          hint: Text(
                            "Select an option",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.normal,
                              fontSize: 10.sp,
                            ),
                          ),
                          value: gender_dropdownvalue,
                          icon: const Icon(Icons.keyboard_arrow_down),
                          underline: Container(),
                          // Removes the default underline
                          items: genderItems.map((String items) {
                            return DropdownMenuItem(
                              value: items,
                              child: Text(
                                items,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setDialogState(() {
                              gender_dropdownvalue = newValue!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Text(
                            '${localText.dateOfBirth}*',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 11.sp),
                          ),
                          SizedBox(width: 30.sp),
                          GestureDetector(
                            onTap: () {
                              _selectDate(setDialogState);
                            },
                            child: Icon(Icons.calendar_today, size: 20.sp),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        _selectDate(setDialogState);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          dobController.text.isEmpty
                              ? 'dd/mm/yyyy'
                              : dobController.text,
                          style: TextStyle(fontSize: 11.sp),
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(localText.state,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      readOnly: true,
                      onTap:(){
                        _showStateSelectionPopup(setDialogState);
                      },
                      controller: patientStateController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Select State',
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),

                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(localText.district,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      readOnly: true,
                      onTap:(){
                        if(selectedState!=null){
                          _showDistrictSelectionPopup(setDialogState);
                        }else{
                          Utils.showToastMessage('Select State');
                        }

                      },
                      controller: patientDistrictController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Select District',
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),

                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('${localText.emailId}*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: patientEmailController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: localText.enterEmailId,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('${localText.mobileNumber}*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: mobileCreateController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: localText.enterMobileNo,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('${localText.pinCode}*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: patientPinCodeController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: localText.enterPincode,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('${localText.address}*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: patientAddressController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: localText.address,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ],
            ),


          //For aadhar
          if(!createMobileAadhharView)
            Row(
              children: [
                Expanded(
                  child: Container(
                    width: 100.w,
                    height: 50.h,
                    child: TextFormField(
                      onTap: () {
                        //suggestion(setState);
                        //createAbhaMobileSuggestion();
                      },
                      controller: txtABHAIDMobileController,
                      style: TextStyle(fontSize: 11),
                      // keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: localText.abhaId,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: Colors.blue)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue)),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 14.sp,
                          horizontal: 16.sp,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter AHBAID';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
                Container(
                  width: 80.w,
                  height: 50.h,
                  child: TextFormField(
                    readOnly: true,
                    // controller: usernameController,
                    style: TextStyle(fontSize: 11),
                    keyboardType: TextInputType.number,
                    initialValue: abhaIdEnd,
                    decoration: InputDecoration(
                      hintText: abhaIdEnd,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: Colors.blue)),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue)),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 14.sp,
                        horizontal: 16.sp,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter OTP';
                      }
                      return null;
                    },
                  ),
                ),
                /*ElevatedButton(
                  onPressed: () {
                    */ /*if (dropdownvalue == 'Aadhaar') {
                      createAbhaAadhaarSuggestion(setState);
                    } else {*/ /*
                      suggestion(setState);
                   // }
                  },
                  child: Text('suggestion'))*/
              ],
            ),
          if (listMobileAbhaSuggestion != null &&
              listMobileAbhaSuggestion.length != 0)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(bottom: 5, top: 10),
                child: Text(
                  '${localText.suggestedAbhaAddress} :',
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (listMobileAbhaSuggestion != null &&
              listMobileAbhaSuggestion.length != 0)
            Wrap(
              children: List<Widget>.generate(
                listMobileAbhaSuggestion.length,
                    (int idx) {
                  return Padding(
                    padding: EdgeInsets.only(right: 3, left: 2),
                    child: ChoiceChip(
                        disabledColor: Colors.grey,
                        selectedColor: Colors.blue[100],
                        backgroundColor: Colors.white,
                        shadowColor: Colors.grey,
                        pressElevation: 5.0,
                        elevation: 1.0,
                        label: Text(
                          listMobileAbhaSuggestion[idx],
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: _valueSelectedSuggestId == idx,
                        onSelected: (bool selected) {
                          setState(() {
                            _valueSelectedSuggestId = (selected ? idx : null)!;
                            txtABHAIDMobileController.text = listMobileAbhaSuggestion[idx];
                          });
                        }),
                  );
                },
              ).toList(),
            ),
        ],
      ),
    );
  }

  SearchAvailabilityResponse? searchAvailabilityResponse;
  //Availale
  Future<void> _searchAvailability(var mobileNo, StateSetter setStateDialog) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "mobile" : mobileNo??''
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.searchAvailability(data, clinicToken);

        if (response != null) {
          searchAvailabilityResponse = SearchAvailabilityResponse.fromJson(response.data);

          if (searchAvailabilityResponse?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);


            setStateDialog(() {
              availableAbhaNumbers = searchAvailabilityResponse?.sData?.availableAbhaNumbers??[];
              //available_abha_numbers
              availableAbha=true;
              checkavailableAbha=false;
            });
            Utils.showToastMessage('${searchAvailabilityResponse?.sMessage}');
          }
          else {
            setStateDialog(() {
              checkavailableAbha= false;
              dropdownvalue = 'Mobile';
              linkExistAbha =false;
              availableAbha =false;
              createViaAbha =true;
              termCondFlag =true;
            });
          }


        } else {
          //Utils.showToastMessage('Something went wrong!');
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

  SendOtpExisting? sendOtpExisting;
  Future<void> _sendOTPLinkExisting(StateSetter setStateDialog) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      num? loginId = 1;

      if(availableAbhaNumbersSelectedIndex != -1 && availableAbhaNumbers!=null)
        {
          loginId = availableAbhaNumbers[availableAbhaNumbersSelectedIndex]!.index;
        }


      Map<String, dynamic> data = {
        "loginId" : loginId,
        "txnId" : searchAvailabilityResponse?.sData?.txnId??'',
        "loginHint" : "index"
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.sendOTPLinkExisting(data, clinicToken);

        if (response != null) {
          sendOtpExisting = SendOtpExisting.fromJson(response.data);

          if (sendOtpExisting?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
            setStateDialog(() {
              linkExistAbha=true;
              availableAbha = false;
            });
          }

          Utils.showToastMessage('${sendOtpExisting?.sMessage}');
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

  VerifyOtpExisting? verifyOtpExisting;
  Future<void> _verifyOTPLinkExisting(StateSetter setStateDialog, var otpCode) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "otp" : otpCode,
        "txnId" : sendOtpExisting?.sData?.txnId??""
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.verifyOTPLinkExisting(data, clinicToken);

        if (response != null) {
          verifyOtpExisting = VerifyOtpExisting.fromJson(response.data);

          if (verifyOtpExisting?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
            setStateDialog(() {
              linkExistAbha = false;
            });
            _healthCardLinkExisting(setStateDialog, verifyOtpExisting?.sData?.token??'');
            _profileLinkExisting(setStateDialog, verifyOtpExisting?.sData?.token??'');
          }

          Utils.showToastMessage('${verifyOtpExisting?.sMessage}');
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

  HealthCardResposne? healthCardResposne;
  Future<void> _healthCardLinkExisting(StateSetter setStateDialog, var token) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "x-token" : token
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.healthCardLinkExisting(data, clinicToken);

        if (response != null) {
          HealthCardResposne healthCardResposne = HealthCardResposne.fromJson(response.data);

          if (healthCardResposne.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
            setStateDialog(() {
              healthCardShow = true;
              showLinkAbhaIdList = false;
              _base64HealthcardID = healthCardResposne?.sData?.content??'';
            });
            // _viewImage(healthCardResposne.sData?.content??'', verifyOtpExisting?.sData?.token??'');
          }

          Utils.showToastMessage('${healthCardResposne.sMessage}');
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

  Future<void> _profileLinkExisting(StateSetter setStateDialog, var token) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "x-token" : token
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.profileLinkExisting(data, clinicToken);

        if (response != null) {
          ProfileExisting profileExisting = ProfileExisting.fromJson(response.data);

          if (profileExisting.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
          }

          Utils.showToastMessage('${profileExisting.sMessage}');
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


  Widget _showHealthCard() {
    final localText = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /* Align(
            alignment: Alignment.centerRight,
            child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  refresh();
                },
                child: Padding(
                    padding: EdgeInsets.all(10), child: Icon(Icons.close))),
          ),*/
          Container(
            height: 250,
            width: 250 /*MediaQuery.of(context).size.width * 0.8*/,
            // Set dialog width
            child: ClipRect(
              child: Image.memory(
                base64Decode(_base64HealthcardID??''),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(
            height: 20,
          ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  // width: 125.w,
                  height: 40.h,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.orangeApp,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        try {
                          await Utils.requestMediaPermissions(); // Ensure permission is granted.

                          String timestamp = DateTime.now()
                              .millisecondsSinceEpoch
                              .toString();
                          await Utils.saveImageToDownloads(
                              _base64HealthcardID, 'ABHACard_$timestamp.png');
                        } catch (e) {
                          print('Error: $e');
                        }
                      },
                      child: Text(
                        localText.download,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      )),
                ),
              ),
              SizedBox(
                width: 10,
              ),
              /*Expanded(
                      flex: 1,
                      child: SizedBox(
                        // width: 125.w,
                        height: 40.h,
                        child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                             // _abhaProfile(_token);
                            },
                            child: Text(
                              'Add New Patient',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            )),
                      ))*/
            ],
          )
        ],
      ),
    );
  }

  void _viewImage(String _base64, String _token) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => Dialog(
        child:
        Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      refresh();
                    },
                    child: Padding(
                        padding: EdgeInsets.all(10), child: Icon(Icons.close))),
              ),
              Container(
                height: 250,
                width: 250 /*MediaQuery.of(context).size.width * 0.8*/,
                // Set dialog width
                child: ClipRect(
                  child: Image.memory(
                    base64Decode(_base64),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      // width: 125.w,
                      height: 40.h,
                      child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ArgonColors.orangeApp,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            /* try {
                              await _requestMediaPermissions(); // Ensure permission is granted.

                              String timestamp = DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString();
                              await Utils.saveImageToDownloads(
                                  _base64, 'ABHACard_$timestamp.png');
                            } catch (e) {
                              print('Error: $e');
                            }*/
                          },
                          child: Text(
                            'Download',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          )),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  /*Expanded(
                      flex: 1,
                      child: SizedBox(
                        // width: 125.w,
                        height: 40.h,
                        child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                             // _abhaProfile(_token);
                            },
                            child: Text(
                              'Add New Patient',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            )),
                      ))*/
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(StateSetter setStatea) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setStatea(() {
        dobController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      });
      //suggestion(setStatea);
    }
  }

  //Verify ABHA
  TextEditingController otpLinkController = new TextEditingController();

  String? authMethodSelectedvalue;
  var txnIdLinkAbha = '';
  // List of items in our dropdown menu
  var itemsAuthMethod = [''];

  void refreshLinkABha(){
    otpLinkController.text='';
    authMethodSelectedvalue='';
    itemsAuthMethod =[];
    txnIdLinkAbha = '';
    abhaIdController.text='';
  }

  void _showLinkHealthID() {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.white /*.withOpacity(0.6)*/,
      // Background color
      barrierDismissible: false,
      barrierLabel: 'Dialog',
      transitionDuration: Duration(milliseconds: 400),
      pageBuilder: (context, se, ___) {
        final localText = AppLocalizations.of(context)!;
        return StatefulBuilder(// You need this, notice the parameters below:
            builder: (BuildContext context, StateSetter setStateDialog) {
              return Scaffold(
                backgroundColor: Colors.white,
                body: Container(
                  padding: EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 50,),
                        Padding(
                          padding: const EdgeInsets.all(0.0),
                          child: Row(
                            children: [
                              Text(localText.linkHealthId,
                                  style:
                                  TextStyle(color: Colors.black, fontSize: 18)),
                              Spacer(),
                              InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                    refreshLinkABha();
                                  },
                                  child: Icon(Icons.close))
                            ],
                          ),
                        ),
                        SizedBox(height: 15,),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            localText.authenticationMethod,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: 5,),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5.0),
                              border: Border.all(
                                  color: Colors.blue,
                                  style: BorderStyle.solid,
                                  width: 0.50),
                            ),
                            child: DropdownButton(
                              isExpanded: true,
                              isDense: true,
                              // Initial Value
                              value: authMethodSelectedvalue,
                              underline: SizedBox(),
                              // Down Arrow Icon
                              icon: const Icon(Icons.keyboard_arrow_down),

                              // Array list of items
                              items: items.map((String items) {
                                return DropdownMenuItem(
                                  value: items,
                                  child: Text(
                                    items,
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11.sp),
                                  ),
                                );
                              }).toList(),
                              // After selecting the desired option,it will
                              // change button value to selected value
                              onChanged: (String? newValue) {
                                setStateDialog(() {
                                  authMethodSelectedvalue = newValue!;
                                });
                                _sendOtp(authMethodSelectedvalue);
                              },
                            ),
                          ),
                        ),

                        SizedBox(height: 15,),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            localText.otp,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: 5,),
                        TextFormField(
                          //readOnly: verifyAbhaFlag==true?true:false,
                          controller: otpLinkController,
                          style: TextStyle(
                            fontSize: 11,
                          ),
                          //keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: localText.enterOtp,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(5)),
                                borderSide: BorderSide(color: Colors.grey)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(5)),
                                borderSide: BorderSide(color: Colors.grey)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(5)),
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              //vertical: 14.sp,
                              horizontal: 16.sp,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter OTP';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 20,),
                        Align(
                          alignment: Alignment.center,
                          child: InkWell(
                            onTap: () {
                              if(otpLinkController.text.isNotEmpty){
                                _verifyOtp(otpLinkController.text);
                              }
                              else {
                                Utils.showToastMessage('Please enter OTP');
                              }

                            },
                            child: Container(
                              width: 200.w,
                              height: 35.h,
                              //padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: ArgonColors.orangeApp,
                                borderRadius: BorderRadius.circular(5.0),
                                border: Border.all(
                                    color: ArgonColors.orangeApp, width: 1.w),
                              ),
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  localText.verifyAndLink,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      ],
                    )

                    ,
                  ),
                ),
              );
            });
      },
    );
  }


  Future<void> _fetch_modes() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "abha_address" : '${abhaIdController.text}$abhaIdEnd'
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.fetch_modes(data, clinicToken);

        if (response != null) {
          FetchModesResponse fetchModesResponse = FetchModesResponse.fromJson(response.data);

          if (fetchModesResponse.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);

            itemsAuthMethod = fetchModesResponse.sData?.authMethods??[];
            authMethodSelectedvalue = 'Mobile';

            _sendOtp(authMethodSelectedvalue);
            _showLinkHealthID();
            /*  setState(() {
             // _isLoading=false;
            });*/
            //Navigator.pop(context);
          }

          Utils.showToastMessage('${fetchModesResponse.sMessage}');
        } else {
         // Utils.showToastMessage('Something went wrong!');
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

  Future<void> _sendOtp(var authMethodSelectedvalue) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);
      var authMethod  ='';
      if(authMethodSelectedvalue== 'Aadhaar'){
        authMethod  ='AADHAAR_OTP';
      }
      else {
        authMethod  ='MOBILE_OTP';
      }

      Map<String, dynamic> data = {
        "abha_address" : '${abhaIdController.text}$abhaIdEnd',
        "auth_mode" : authMethod // From fetch modes API , pass authMethods first element by default , if user doesnt passes auth mode
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.sendOtp(data, clinicToken);

        if (response != null) {
          SendOtpResponse sendOtpResponse = SendOtpResponse.fromJson(response.data);

          if (sendOtpResponse.sCode == 200) {
            txnIdLinkAbha = '';
            txnIdLinkAbha = sendOtpResponse.sData?.txnId??'';
            setState(() {
              // _isLoading=false;
            });
            //Navigator.pop(context);
          }

          Utils.showToastMessage('${sendOtpResponse.sMessage}');
        } else {
      //    Utils.showToastMessage('Something went wrong!');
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

  Future<void> _verifyOtp(var otpCode) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      var authMethod  ='';
      if(authMethodSelectedvalue== 'Aadhaar'){
        authMethod  ='AADHAAR_OTP';
      }
      else {
        authMethod  ='MOBILE_OTP';
      }


      Map<String, dynamic> data = {
        "txnId" : txnIdLinkAbha,
        "otp" : otpCode,
        "auth_mode" : authMethod
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.verifyOtp(data, clinicToken);

        if (response != null) {
          VerifyOtpResponse verifyOtpResponse = VerifyOtpResponse.fromJson(response.data);
          Utils.showToastMessage('${verifyOtpResponse.sMessage}');
          if (verifyOtpResponse.sCode == 200) {

            if(verifyOtpResponse?.sData?.tokens?.token!=null)
              _linkAbhaProfile(verifyOtpResponse.sData?.tokens?.token??'');

            setState(() {
              // _isLoading=false;
            });
            //Navigator.pop(context);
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

  Future<void> _linkAbhaProfile(var token) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "x-token" : token
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.linkAbhaProfile(data, clinicToken);

        if (response != null) {
          LinkAbhaProfileResponse linkAbhaProfileResponse = LinkAbhaProfileResponse.fromJson(response.data);

          if (linkAbhaProfileResponse.sCode == 200) {

            _addPatient(linkAbhaProfileResponse, token);
            setState(() {
              // _isLoading=false;
            });
            //Navigator.pop(context);
          }

          Utils.showToastMessage('${linkAbhaProfileResponse.sMessage}');
        } else {
          //Utils.showToastMessage('Something went wrong!');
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

  Future<void> _addPatient(LinkAbhaProfileResponse linkAbhaProfileResponse, var accessToken) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      String title="";
      var selectedGender = linkAbhaProfileResponse.sData?.gender??'';
      if(selectedGender=="M"){
        title="Mr";
      }
      else if(selectedGender=="F"){
        title="Mrs";
      }
      else if(selectedGender=="Other"){
        title="";
      }

      Map<String, dynamic> data ={
        "title" :title,// "Mr", // Mr, Mrs, Ms
        "patient_first_name" :linkAbhaProfileResponse.sData?.firstName ?? "",// "Sukrut Dattatray Hindlekar",
        "patient_middle_name" : linkAbhaProfileResponse.sData?.middleName??'',
        "patient_last_name" : linkAbhaProfileResponse.sData?.lastName??'',
        "patient_gender" : selectedGender ?? "", // Male, Female, Other
        "patient_dob" :linkAbhaProfileResponse.sData?.dateOfBirth ?? "",//"29-01-1997", //Format DD-MM-YYYY eg: 29-01-1995
        "patient_blood_group" : "",  // A+, A- , B+, B-, O+, O-, AB+, AB-
        "mother_first_name" : '',
        "mother_last_name" : "",
        "mother_dob" : "", //Format DD-MM-YYYY eg: 29-01-1995
        "mother_weight" : "",
        "mother_mobile" : "",
        "mother_email" : "",
        "father_first_name" : "",
        "father_last_name" : "",
        "father_mobile" : "",
        "father_email" : "",
        "patient_aadhaar_number" : "",
        "patient_mobile" : linkAbhaProfileResponse.sData?.mobile ?? "",//"9552045547",
        "patient_email" : "",
        "patient_office_email" : "",
        "patient_address" : linkAbhaProfileResponse.sData?.address??'',
        "patient_country_id" : "", // Pass country ID from getCountries API
        "patient_state_id" : "", // Pass state ID from getState API
        "patient_city" : "",
        "patient_pincode" : linkAbhaProfileResponse.sData?.pinCode??'',
        "patient_office_address" : "",
        "patient_office_country_id" : "",
        "patient_office_state_id" : "",
        "patient_office_city" : "",
        "patient_office_pincode" : "",
        "abdm_request_id" : linkAbhaProfileResponse.sData?.requestid??'',
        "abdm_access_token" : accessToken??'',
        "abdm_health_id" : linkAbhaProfileResponse.sData?.abhaAddress??'',
        "abdm_card_base64" : "",
        "abdm_card_content_type" : "",
        "patient_base64" : linkAbhaProfileResponse.sData?.profilePhoto??''
      };

      print('data $data');

      Patientcontroller controller = Patientcontroller();
      try {
        final response =
        await controller.addPatient(data, clinicToken);

        if (response != null) {
          AddPatientResponse responseAddPatient = AddPatientResponse.fromJson(response.data);
          if (responseAddPatient.sCode == 200) {

            int patientAge = 0;
            try {
              if(linkAbhaProfileResponse.sData!=null && linkAbhaProfileResponse.sData?.dateOfBirth!=null && linkAbhaProfileResponse.sData!.dateOfBirth!.isNotEmpty){
                patientAge = Utils.calculateAge(linkAbhaProfileResponse.sData!.dateOfBirth!);
              }
            }
            catch(e){

            }

            Patients patient = Patients(
                patientNo: (responseAddPatient?.sData?.patientNo ?? "").toString(),
                patientName: linkAbhaProfileResponse.sData?.fullName ?? '',
                gender: selectedGender ?? '',
                dateOfBirth: linkAbhaProfileResponse.sData?.dateOfBirth??'',
                patientId: (responseAddPatient?.sData!.patientId ?? "").toString(),
                age: patientAge.toString() ?? "0");

            Utils.showToastMessage('${responseAddPatient.sMessage}');
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            refreshLinkABha();
            _isLoading = false;

            Navigator.of(context).pop();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AppointmentScreen(appointments: null,patients: patient,)),
            );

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
        if (_isLoading) {
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }


  //Auto link
  AbhaAuthInitiate? abhaAuthInitiate;
  Future<void> _initiateAuth() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);


      Map<String, dynamic> data = {
        "abha_address" : '${abhaIdController.text}$abhaIdEnd'
      };

      AbhaController controller = AbhaController();
      try {
        final response = await controller.initiateAuth(data, clinicToken);

        if (response != null) {
          abhaAuthInitiate = AbhaAuthInitiate.fromJson(response.data);

          if (abhaAuthInitiate?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
            _fetchAuthStatus();
          }

          Utils.showToastMessage('${abhaAuthInitiate?.sMessage}');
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

  Future<void> _fetchAuthStatus() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);


      Map<String, dynamic> data = {
        "request_id" : abhaAuthInitiate?.sData?.requestId??''
      };

      AbhaController controller = AbhaController();
      try {
        final response = await controller.fetchAuthStatus(data, clinicToken);

        if (response != null) {
          AbhaAuthInitiate abhaAuthInitiate = AbhaAuthInitiate.fromJson(response.data);

          if (abhaAuthInitiate.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
          }

          Utils.showToastMessage('${abhaAuthInitiate.sMessage}');
        } else {
         // Utils.showToastMessage('Something went wrong!');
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

  Future<void> _confirmAuth() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);


      Map<String, dynamic> data = {
        "request_id" : abhaAuthInitiate?.sData?.requestId??'',
        "name" : "Sukrut Dattatray Hindlekar",
        "gender" : "M", // M, F, O
        "date_of_birth" : "1997-01-29", //Format yyyy-mm-dd
        "mobile" : "9552045547"
      };

      AbhaController controller = AbhaController();
      try {
        final response = await controller.fetchAuthStatus(data, clinicToken);

        if (response != null) {
          AbhaAuthInitiate abhaAuthInitiate = AbhaAuthInitiate.fromJson(response.data);

          if (abhaAuthInitiate.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
          }

          Utils.showToastMessage('${abhaAuthInitiate.sMessage}');
        } else {
          //Utils.showToastMessage('Something went wrong!');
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

  Future<void> _generateToken() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "abhaAddress" : "sukrut_12929@sbx", // Pass all these details from Fetch Profile API
        "name" : "Sukrut Dattatray Hindlekar",
        "gender" : "M", // M for male, F for femal, O for others
        "yearOfBirth" : "1997" // only year of birth
      };

      AbhaController controller = AbhaController();
      try {
        final response = await controller.generateToken(data, clinicToken);
        AbhaGenerateToken abhaGenerateToken;
        if (response != null) {
          abhaGenerateToken = AbhaGenerateToken.fromJson(response.data);

          if (abhaGenerateToken?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
          }

          Utils.showToastMessage('${abhaGenerateToken?.sMessage}');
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

  Future<void> _generateTokenStatus() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "request_id" : "d41df2c7-988f-4a2d-bbad-82a71d76ed01"
      };

      AbhaController controller = AbhaController();
      try {
        final response = await controller.generateTokenStatus(data, clinicToken);

        AbhaGenerateTokenStatus generateTokenStatus;
        if (response != null) {
          generateTokenStatus = AbhaGenerateTokenStatus.fromJson(response.data);

          if (generateTokenStatus?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
          }

          Utils.showToastMessage('${generateTokenStatus?.sMessage}');
        } else {
         // Utils.showToastMessage('Something went wrong!');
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

  GetStates getStates = new GetStates();
  SDataState selectedState = new SDataState();
  //GetState and districts
  Future<void> _getStates() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      //Utils.onLoading(context);


      AbhaController controller = AbhaController();
      try {
        final response = await controller.getStates(clinicToken);

        if (response != null) {
          getStates = GetStates.fromJson(response.data);

          if (getStates?.sCode == 200) {
            _isLoading=false;
            // Navigator.pop(context);
          }

          //Utils.showToastMessage('${getStates.sMessage}');
        } else {
          // Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //  Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        /* if (_isLoading) {
          Navigator.pop(context);
        }*/
      }
    } else {
      // Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  GetDistricts getDistricts = new GetDistricts();
  SDataDistricts selectedDistrict = new SDataDistricts();

  Future<void> _getDistricts() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "stateId" : selectedState.stateCode
      };

      AbhaController controller = AbhaController();
      try {
        final response = await controller.getDistricts(data, clinicToken);

        if (response != null) {
          getDistricts = GetDistricts.fromJson(response.data);

          if (getDistricts.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
          }

          Utils.showToastMessage('${getDistricts.sMessage}');
        } else {
        //  Utils.showToastMessage('Something went wrong!');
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

// Create abha Addhaar

  var sendOTP = 'SendOtp';
  var verifyOTP = 'VierfyOtp';
  AadhaarSendOtp? aadhaarSendOtp;
  VerifyOtpAadhaar? verifyOtpAadhaar;
  VerifyOtpMobile? verifyOtpMobile;
  Future<void> _aadhaarOTPABHA(var clickVal, setStateDialog) async {
    listABHAID = [];
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic>? jsonData;
      var methodName = '';

      //Aadhaar
      if(dropdownvalue == 'Aadhaar'){
        if (clickVal == sendOTP) {
          jsonData = {
            "aadhaar" : aadhaarController.text??''
          };
          methodName = AbhaController.aadharSendOTP;
        }
        else if (clickVal == verifyOTP) {
          jsonData = {
            "txnId" : aadhaarSendOtp?.sData?.txnId??'',
            "otp" : otpController.text??'',
            "mobile" : mobileController.text
          };
          methodName = AbhaController.aadharVerifyOTP;
        }
      }
      else {
        //Mobile
        if (clickVal == sendOTP) {
          jsonData = {
            "mobile" : mobileController.text??''
          };
          methodName = AbhaController.mobileSendotp;
        }
        else if (clickVal == verifyOTP) {
          jsonData = {
            "otp" : otpController.text??'',
            "txnId" : aadhaarSendOtp?.sData?.txnId??''
          };
          methodName = AbhaController.mobileVerifyotp;
        }
      }


      AbhaController controller = AbhaController();
      try {
        final response = await controller.aadhaarCreateABHA(methodName, jsonData, clinicToken);

        if (response != null) {
          var sMessage;
          if (clickVal == sendOTP) {
            aadhaarSendOtp = AadhaarSendOtp.fromJson(response.data);
            if (aadhaarSendOtp?.sCode == 200) {
              _isLoading=false;
              Navigator.pop(context);
              setStateDialog(() {
                linkExistAbha = true;
                sendOtpAbha = false;
                termCondFlag = false;
              });
            }
            sMessage = aadhaarSendOtp?.sMessage;
          }
          else if (clickVal == verifyOTP) {
            if(dropdownvalue == 'Aadhaar'){
              verifyOtpAadhaar = VerifyOtpAadhaar.fromJson(response.data);
              if (verifyOtpAadhaar?.sCode == 200) {
                createMobileAadhharView = false;
                _isLoading=false;
                Navigator.pop(context);
                setStateDialog(() {
                  linkExistAbha = false;
                  showLinkAbhaIdList = true;
                  listABHAID.add(ABHAID(verifyOtpAadhaar?.sData?.aBHAProfile?.phrAddress?.first??'', true));
                });
              }
              sMessage = verifyOtpAadhaar?.sMessage;
            }
            else {
              verifyOtpMobile = VerifyOtpMobile.fromJson(response.data);
              if (verifyOtpMobile?.sCode == 200) {
                _isLoading=false;
                Navigator.pop(context);

                setStateDialog(() {
                  linkExistAbha = false;
                  showLinkAbhaIdList = true;
                  /* for (var _element in verifyOtpMobile?.sData?.mappedPhrAddress ?? []) {
                    listABHAID.add(ABHAID(_element, false));
                  }
*/
                  if(verifyOtpMobile?.sData?.users!=null){
                    for (var imageAsset in verifyOtpMobile!.sData!.users!) {
                      listABHAID.add(ABHAID(imageAsset.abhaAddress??'', true));
                    }
                  }
                });
              }
              sMessage = verifyOtpMobile?.sMessage;
            }
          }

          Utils.showToastMessage(sMessage);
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


  Future<void> _aadhaarCreateABHA(setStateDialog) async {
    //listABHAID = [];
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic>? jsonData  = {
        "abhaAddress" : txtABHAIDMobileController.text,
        "txnId" : aadhaarSendOtp?.sData?.txnId??''
      };
      var methodName = AbhaController.aadhaarCreate;


      AbhaController controller = AbhaController();
      try {
        final response = await controller.aadhaarCreateABHA(methodName, jsonData, clinicToken);

        if (response != null) {
          var sMessage;
          CreateAadhaarResponse createAadhaarResponse = CreateAadhaarResponse.fromJson(response.data);
          if (createAadhaarResponse?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
            Navigator.pop(context);
            _healthCardLinkExisting(setStateDialog, verifyOtpAadhaar?.sData?.tokens?.token??'');
            _profileLinkExisting(setStateDialog, verifyOtpAadhaar?.sData?.tokens?.token??'');
          }
          sMessage = createAadhaarResponse?.sMessage;
          Utils.showToastMessage(sMessage);
        } else {
          //Utils.showToastMessage('Something went wrong!');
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

//Mobile create
  Future<void> _mobileCreateLinkExisitingABHA(setStateDialog) async {

    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic>? jsonData  = {
        "txnId" : verifyOtpMobile?.sData?.txnId??'',
        "abha_address" : _selectedAbhaIDValue,
        "x_token" : 'Bearer ${verifyOtpMobile?.sData?.tokens?.token}'
      };
      var methodName = AbhaController.mobileLinkExisting;


      AbhaController controller = AbhaController();
      try {
        final response = await controller.aadhaarCreateABHA(methodName, jsonData, clinicToken);

        if (response != null) {
          var sMessage;
          MobileLinkAbhaAddress createAadhaarResponse = MobileLinkAbhaAddress.fromJson(response.data);
          if (createAadhaarResponse?.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
            _healthCardMobile(setStateDialog, createAadhaarResponse?.sData?.token??'');
            //_profileLinkMobile(setStateDialog, createAadhaarResponse?.sData?.token??'');
          }
          sMessage = createAadhaarResponse?.sMessage;
          Utils.showToastMessage(sMessage);
        } else {
        //  Utils.showToastMessage('Something went wrong!');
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

  Future<void> _healthCardMobile(StateSetter setStateDialog, var token) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "token" : 'Bearer ${token}'
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.aadhaarCreateABHA(AbhaController.mobileHealthCard,data, clinicToken);

        if (response != null) {
          HealthCardResposne healthCardResposne = HealthCardResposne.fromJson(response.data);

          if (healthCardResposne.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
            setStateDialog(() {
              healthCardShow = true;
              showLinkAbhaIdList = false;
              _base64HealthcardID = healthCardResposne?.sData?.content??'';
            });
            // _viewImage(healthCardResposne.sData?.content??'', verifyOtpExisting?.sData?.token??'');
          }

          Utils.showToastMessage('${healthCardResposne.sMessage}');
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

  Future<void> _profileLinkMobile(StateSetter setStateDialog, var token) async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Map<String, dynamic> data = {
        "token" : token
      };

      AbhaController controller = AbhaController();
      try {

        final response = await controller.aadhaarCreateABHA(AbhaController.mobileProfile, data, clinicToken);

        if (response != null) {
          ProfileExisting profileExisting = ProfileExisting.fromJson(response.data);

          if (profileExisting.sCode == 200) {
            _isLoading=false;
            Navigator.pop(context);
          }

          Utils.showToastMessage('${profileExisting.sMessage}');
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
  List<String> listMobileAbhaSuggestion = [];
  var _valueSelectedSuggestId;
  Future<void> _submitDetailsMobile(StateSetter setStateDialog) async {

    if(firstNameController.text.isEmpty){
      Utils.showToastMessage('Enter First Name');
    }
    else if(lastNameController.text.isEmpty){
      Utils.showToastMessage('Enter Last Name');
    }
    else if(gender_dropdownvalue==null||gender_dropdownvalue==''){
      Utils.showToastMessage('Select Gender');
    }
    else if(dobController.text.isEmpty){
      Utils.showToastMessage('Select Date of Birth');
    }
    else if(patientEmailController.text.isEmpty){
      Utils.showToastMessage('Enter Email ID');
    }
    else if(mobileCreateController.text.isEmpty){
      Utils.showToastMessage('Enter Mobile Number');
    }

    else if(patientAddressController.text.isEmpty){
      Utils.showToastMessage('Enter Address');
    }
    else if(patientPinCodeController.text.isEmpty){
      Utils.showToastMessage('Enter Pincode');
    }
    else {

      if (await Utils.isConnected()) {
        bool _isLoading = true;
        Utils.onLoading(context);

        var name = '${firstNameController.text} ${firstMiddleController.text} ${lastNameController.text}';

        var gender = '';
        if(gender_dropdownvalue=='Male'){
          gender = 'M';
        }
        else if(gender_dropdownvalue=='Female'){
          gender = 'F';
        }
        else if(gender_dropdownvalue=='Other'){
          gender = 'O';
        }

        DateFormat dateFormat = DateFormat('dd/mm/yyyy');

        // Parse the dateString to DateTime
        DateTime birthDate = dateFormat.parse(dobController.text);
        var selectedDate =DateFormat('yyyy-mm-dd').format(birthDate);

        /* Map<String, dynamic> data = {
          "sessionId" : aadhaarSendOtp?.sData?.sessionId??'',
          "name" : name,
          "dateOfBirth" : selectedDate, // Format yyyy-mm-dd
          "gender" : gender, // M for male, F for femal, O for others
          "stateCode" : selectedState.stateCode,
          "districtCode" : selectedDistrict.code,
          "email" : patientEmailController.text,
          "mobile" : mobileCreateController.text,
          "pinCode" : patientPinCodeController.text,
          "address" : patientAddressController.text
        };*/
        Map<String, dynamic> data = {
          "txnId" : verifyOtpMobile?.sData?.txnId??'',
          "firstName" : firstNameController.text,
          "lastName" : lastNameController.text,
          "dateOfBirth" : selectedDate
        };

        listMobileAbhaSuggestion = [];
        _valueSelectedSuggestId = '';
        AbhaController controller = AbhaController();
        var methodName = AbhaController.mobileSubmitDetails;
        try {

          final response = await controller.aadhaarCreateABHA(methodName,data, clinicToken);

          if (response != null) {
            AbhaSuggestionModel abhaSuggestionModel = AbhaSuggestionModel.fromJson(response.data);

            if (abhaSuggestionModel.sCode == 200) {
              _isLoading=false;
              Navigator.pop(context);

              if(abhaSuggestionModel?.sData?.abhaAddressList!=null)
                {
                  listMobileAbhaSuggestion = abhaSuggestionModel!.sData!.abhaAddressList!;
                }

              setStateDialog(() {
                createMobileAadhharView = false;
              });

            }

            Utils.showToastMessage('${abhaSuggestionModel.sMessage}');
          } else {
           // Utils.showToastMessage('Something went wrong!');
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
  }



  Future<void> _mobileCreateABHA(setStateDialog) async {

    if(firstNameController.text.isEmpty){
      Utils.showToastMessage('Enter First Name');
    }
    else if(lastNameController.text.isEmpty){
      Utils.showToastMessage('Enter Last Name');
    }
    else if(gender_dropdownvalue==null||gender_dropdownvalue==''){
      Utils.showToastMessage('Select Gender');
    }
    else if(dobController.text.isEmpty){
      Utils.showToastMessage('Select Date of Birth');
    }
    else if(patientEmailController.text.isEmpty){
      Utils.showToastMessage('Enter Email ID');
    }
    else if(mobileCreateController.text.isEmpty){
      Utils.showToastMessage('Enter Mobile Number');
    }

    else if(patientAddressController.text.isEmpty){
      Utils.showToastMessage('Enter Address');
    }
    else if(patientPinCodeController.text.isEmpty){
      Utils.showToastMessage('Enter Pincode');
    }
    else {
      if (await Utils.isConnected()) {
        bool _isLoading = true;
        Utils.onLoading(context);

        /*  Map<String, dynamic>? jsonData  = {
        "sessionId" : aadhaarSendOtp?.sData?.sessionId??'',
        "abha_address" : txtABHAIDMobileController.text
      };*/


        var gender = '';
        if(gender_dropdownvalue=='Male'){
          gender = 'M';
        }
        else if(gender_dropdownvalue=='Female'){
          gender = 'F';
        }
        else if(gender_dropdownvalue=='Other'){
          gender = 'O';
        }

        DateFormat dateFormat = DateFormat('dd/mm/yyyy');

        // Parse the dateString to DateTime
        DateTime birthDate = dateFormat.parse(dobController.text);
        var selectedDate =DateFormat('yyyy-mm-dd').format(birthDate);


        Map<String, dynamic>? jsonData = {
          "txnId" : verifyOtpMobile?.sData?.txnId??'',
          "abha_address" : '${txtABHAIDMobileController.text}$abhaIdEnd',
          "firstName" : firstNameController.text,
          "lastName" : lastNameController.text,
          "dateOfBirth" : selectedDate, // Format yyyy-mm-dd
          "gender" : gender, // M for male, F for femal, O for others
          "stateCode" : selectedState.stateCode.toString(),
          "stateName" : selectedState.stateName, // Pass selected state name also
          "districtCode" : selectedDistrict.code.toString(),
          "districtName" : selectedDistrict.name, // Pass selected district name as well
          "email" : patientEmailController.text,
          "mobile" : mobileCreateController.text,
          "pinCode" : patientPinCodeController.text,
          "address" : patientAddressController.text
        };
        var methodName = AbhaController.mobileCreateAbhaAddress;


        AbhaController controller = AbhaController();
        try {
          final response = await controller.aadhaarCreateABHA(methodName, jsonData, clinicToken);

          if (response != null) {
            var sMessage;
            MobileCreateAddressResponse mobileCreateAddressResponse = MobileCreateAddressResponse.fromJson(response.data);
            if (mobileCreateAddressResponse?.sCode == 200) {
              _isLoading=false;
              Navigator.pop(context);
              Navigator.pop(context);
              _healthCardMobile(setStateDialog, mobileCreateAddressResponse?.sData?.tokens?.token??'');
              // _profileLinkExisting(setStateDialog, mobileCreateAddressResponse?.sData?.token??'');
            }
            else {
              /*Utils.showToastMessage('This ABHA Address already exists. Please create with unique ABHA address');*/
            }
            sMessage = mobileCreateAddressResponse?.sMessage;
            Utils.showToastMessage(sMessage);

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

  }

}

class ABHAID {
  String? abhaId;
  bool selectedAbha = false;

  ABHAID(this.abhaId, this.selectedAbha);
}