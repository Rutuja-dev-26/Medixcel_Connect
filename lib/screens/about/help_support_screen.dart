import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/about/self_help_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Model/Appointment/GetAppointments.dart';
import '../../constants/Constant.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/VideoPlayer.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  _HelpSupportScreenState createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _formKey = GlobalKey<FormState>();
  String? selectedSupportType;
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController detailsController = TextEditingController();
  bool isRequestCallback = false;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  void _showVideoDialog(String videoUrl) async {
    print("video url: $videoUrl");

    // Allow portrait and landscape orientations
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        // Check device orientation
        final bool isLandscape =
            MediaQuery.of(context).orientation == Orientation.landscape;

        return Dialog(
          // Remove default padding in landscape, use padding in portrait
          insetPadding: isLandscape ? EdgeInsets.zero : EdgeInsets.all(16.0),
          shape: isLandscape
              ? null // No border radius for fullscreen
              : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Container(
            // Explicitly set dimensions to prevent resizing on video load
            width: isLandscape
                ? MediaQuery.of(context).size.width
                : MediaQuery.of(context).size.width - 32.0, // Account for 16.0 padding on each side
            height: isLandscape
                ? MediaQuery.of(context).size.height
                : 300, // Fixed height in portrait
            child: Stack(
              children: [
                // Ensure VideoPlayer fills the container without affecting its size
                Positioned.fill(
                  child: VideoPlayer(videoUrl: videoUrl),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: IconButton(
                    icon: const Icon(
                      Icons.ondemand_video,
                      color: Colors.red,
                      size: 28,
                    ),
                    onPressed: () async {
                      // Try opening video URL in YouTube app or browser
                      final Uri uri = Uri.parse(videoUrl);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Cannot open YouTube link")),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Reset orientation to allow all orientations after dialog is closed
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  @override
  void initState() {
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);

    super.initState();
  }
  Map<String, List<Map<String, String>>>? selfHelpContent;
  void setSelfContent(BuildContext context){
    final localText = AppLocalizations.of(context)!;
    selfHelpContent = {
      localText.appointments: [
        {
          "title": localText.how_to_book_appointment_new_patient,
          "url": "https://youtu.be/hh2D02qjexk?si=XtcLgBAfY8AUaEow"
        },
        {
          "title": localText.how_to_book_appointment_existing_patient,
          "url": "https://youtu.be/u227-5fZbsw?si=-smrdMQMpMy_jXBF"
        },
        {
          "title": localText.how_to_book_appointment_with_abha,
          "url": ""
        },
        {
          "title": localText.how_to_update_patient_details,
          "url": "https://youtu.be/zHUuOXvaaN4?si=EK0fAEyTeAw0NZr7"
        },
        {
          "title": localText.how_to_reschedule_cancel_appointment,
          "url": "https://youtu.be/MLZJlC80zsw?si=3xedYFl3ZrhdcaB-"
        },
        {
          "title": localText.how_to_view_daily_visit_list,
          "url": "https://youtu.be/t-2L_ixdyzc?si=pqDdVQAGT3ScleWe"
        },
        {
          "title": localText.how_to_view_upcoming_visit_list,
          "url": "https://youtu.be/t-2L_ixdyzc?si=pqDdVQAGT3ScleWe"
        },
        {
          "title": localText.how_to_view_past_visit_list,
          "url": "https://youtu.be/t-2L_ixdyzc?si=pqDdVQAGT3ScleWe"
        },
      ],
      localText.patients: [
        {
          "title": localText.how_to_search_patient_and_view_record,
          "url": "https://youtu.be/CIDdL-_Rh3g?si=PTxYJefmZMjNXW0e"
        },
        {
          "title": localText.how_to_view_patient_records_abdm,
          "url": "https://youtu.be/EJgnW5810Yw?si=QlKUubtdjBNiELuU"
        },
      ],
      localText.bills: [
        {
          "title": localText.how_to_pay_pending_bill,
          "url": "https://youtu.be/yxFmTzrKFaI?si=XiXwnu7rLJCfXOpl"
        },
        {
          "title": localText.how_to_access_patient_bills,
          "url": "https://youtu.be/idGizF37SLk?si=Z9uONJYf6Nv3NNim"
        },
        {
          "title": localText.how_to_check_pending_payments_today,
          "url": "https://youtu.be/yxFmTzrKFaI?si=F4nNOVy8apcisMse"
        },
      ],
      localText.abha: [
        {
          "title": localText.how_to_create_abha_for_new_patient,
          "url": "https://youtu.be/_N-OKV8jdJY?si=rrB84etHp90-CsdB"
        },
        {
          "title": localText.how_to_link_existing_abha_with_appointment,
          "url": "https://youtu.be/0q07N9gCjVg?si=ys_ViMicyKeqlJMI"
        },
        {
          "title": localText.how_to_link_abha_completed_consultation,
          "url": "https://youtu.be/laMTCgQvrLM?si=h3RFpkfpGOsSIS7p"
        },
      ],
      localText.emr: [
        {
          "title": localText.how_to_upload_rx_complete_consultation,
          "url": "https://youtu.be/G-ta9aRAh08?si=-Fvn2nm6z__QoMei"
        },
        {
          "title": localText.how_to_add_notes_complete_consultation,
          "url": "https://youtu.be/G-ta9aRAh08?si=q5TBawCbjiSD4wIt"
        },
        {
          "title": localText.how_to_consult_using_voice_analyzer,
          "url": "https://youtu.be/kx1bnJPG-l4?si=uxSTmcNJQJ4JLv8h"
        },
        {
          "title": localText.how_to_view_prescription_info,
          "url": "https://youtu.be/CIDdL-_Rh3g?si=M7yzxvgdDCCCRxlf"
        },
        {
          "title": localText.how_to_send_prescription_info_whatsapp,
          "url": ""
        },
        {
          "title": localText.how_to_create_prescription_templates,
          "url": "https://youtu.be/7rBMV8NkM9Q?si=XvwZ7LJ49E8fFoDz"
        },
        {
          "title": localText.how_to_create_test_recommendation_lists,
          "url": "https://youtu.be/6eLAet3XL1s?si=x-UfI8hPzuUV-h9e"
        },
      ],
      localText.teleconsultation: [
        {
          "title": localText.how_to_add_complete_tele_consult,
          "url": ""
        },
        {
          "title": localText.how_to_enable_tele_consultation,
          "url": "https://youtu.be/5eyghphP9hM?si=77hf5DlA_106rRqo"
        },
      ],
      localText.settings: [
        {
          "title": localText.how_to_change_account_password,
          "url": "https://youtu.be/GTDzvMzjQOs?si=tA6IY1rRrJVC6HOd"
        },
        {
          "title": localText.how_to_change_account_pin,
          "url": ""
        },
        {
          "title": localText.how_to_consult_in_multiple_clinics,
          "url": "https://youtu.be/-YB7KJPHRC4?si=4nKJOF2NTZyrfaZh"
        },
        {
          "title": localText.how_to_switch_between_clinics,
          "url": "https://youtu.be/-YB7KJPHRC4?si=6Eelp6Fp2FkMbO8f"
        },
        {
          "title": localText.how_to_set_primary_consultation_type,
          "url": ""
        },
        {
          "title": localText.how_to_setup_biometric_login,
          "url": ""
        },
      ],
      localText.mis: [
        {
          "title": localText.how_to_check_clinic_insights,
          "url": "https://youtu.be/2ZbO58C6hdY?si=Psl7aMxVr3nlF_KN"
        },
      ],
    };

    setState(() {
      selfHelpContent;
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
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    setSelfContent(context);
    return Scaffold(
      drawerEnableOpenDragGesture: false,
      backgroundColor: Colors.white,
      key: _scaffoldKey,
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
      drawer: ArgonDrawer(currentPage: Constant.help),
      body: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(0.0),
        child: Column(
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
                onCloseButtonClick:  (bool? value) {
                  setState(() {
                    searchFlag = value!;
                  });
                },
              ),
            SizedBox(height: 20,),
            ElevatedButton(
              onPressed: () async {
                const url = "https://www.youtube.com/playlist?list=PLhPogY29qZOvxM8WNnbK3iXOMXedp1KnD";
                final uri = Uri.parse(url);

                if (await canLaunchUrl(uri)) {
                  // 🔹 Opens in YouTube app (if installed), else browser
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  Utils.showToastMessage("Could not open YouTube link");
                }
              },
              style: ElevatedButton.styleFrom(
                //minimumSize: Size(double.infinity, 52),
                backgroundColor: ArgonColors.primary,
                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),

                ),
              ),
              /*style: ElevatedButton.styleFrom(
                backgroundColor: ArgonColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                minimumSize: const Size(30, 40),
              ),*/
              child: Text(
                localText.quickDemo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            ),
            Expanded(
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView.separated(
                    itemCount: selfHelpContent!.entries.length,
                    separatorBuilder: (context, index) => Divider(
                      color: ArgonColors.muted, // Custom color for the divider
                      thickness: 1.0, // Divider thickness
                      height: 10.0, // Space between the tiles
                    ),
                    itemBuilder: (context, index) {

                      final entry = selfHelpContent?.entries.elementAt(index);
                      return ExpansionTile(
                        title: Text(
                          entry!.key,
                          /*style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18.0,
                            color: ArgonColors.primary,
                          ),*/
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: ArgonColors.black,
                          ),
                        ),
                        tilePadding: const EdgeInsets.symmetric(horizontal: 8.0),
                        childrenPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                        children: entry.value.map((item) {
                          return ListTile(
                            title: Text(
                              item['title'] ?? '',
                              style: TextStyle(
                                fontSize: 12.0,
                              ),
                            ),
                            leading: IconButton(
                              icon: const Icon(Icons.play_circle_outline_sharp),
                              onPressed: () {
                                final videoUrl = item['url'];
                                if (videoUrl != null && videoUrl.isNotEmpty) {
                                  _showVideoDialog(videoUrl);
                                } else {
                                  Utils.showToastMessage("No video available for this topic");
                                }

                              },

                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        TextInputType? keyboardType,
        int maxLines = 1,
        String? Function(String?)? validator,
      }) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(
            label,
            style: TextStyle(fontSize: 12,
              fontWeight:FontWeight.bold,
            ),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
            ),
            validator: validator,
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(
      String label,
      List<Map<String, String>> items,
      Function(String?) onChanged,
      ) {
    final localText = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<String>(
            value: selectedSupportType,
            onChanged: onChanged,
            validator: (value) {
              if (value == null || value.isEmpty || value == '0') {
                return  localText.pleaseSelectSupportType;
              }
              return null;
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(),
            ),
            items: items.map((supportType) {
              return DropdownMenuItem<String>(
                value: supportType['id'],
                child: Text(supportType['name']!, style: TextStyle(fontSize: 12)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _showSuccessDialog(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(  localText.success,
              style: TextStyle(fontSize: 10)),
          content: Text(localText.supportRequestSent,
              style: TextStyle(fontSize: 12)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(localText.ok,
                  style: TextStyle(fontSize: 12)),
            ),
          ],
        );
      },
    );
  }
}
