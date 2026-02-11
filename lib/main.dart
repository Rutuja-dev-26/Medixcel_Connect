import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:home_widget/home_widget.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:outpatient_department/Database/VAMaster.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/provider/LocaleProvider.dart';
import 'package:outpatient_department/screens/patient/add_patient_screen.dart';
import 'package:outpatient_department/screens/performance/report_screen.dart';
import 'package:outpatient_department/screens/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:workmanager/workmanager.dart';

import 'Controller/AppointmentController.dart';
import 'Controller/notification_controller.dart';
import 'Controller/profile_controller.dart';
import 'Database/PrescriptionMaster.dart';
import 'Database/database_helper.dart';
import 'Model/Appointment/GetAppointments.dart';
import 'Model/Notification/PrescheduledAppointments.dart';
import 'Model/Notification/UpcomingAppointments.dart';
import 'Model/clinic/select_clinic_response.dart';
import 'Model/profile/profile_response.dart';
import 'constants/Constant.dart';
import 'constants/utils.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await DatabaseHelper.instance.createDatabase();
  await VAMasterTable.initializeDatabase();
  await PrescriptionMasterTable.initializeDatabase();

  // Register HomeWidget background callback
  HomeWidget.registerBackgroundCallback(backgroundCallback);

  // Initialize WorkManager
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: true, // set false for release
  );

  // Periodic task - must be >= 15 minutes
  Workmanager().registerPeriodicTask(
    "background_task",
    "fetchAppointmentsForWidget",
    frequency: const Duration(minutes: 15),
    constraints: Constraints(
      networkType: NetworkType.connected,
    ),
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => LocaleProvider(),
      child: const MyApp(),
    ),
  );
}

@pragma('vm:entry-point')
void backgroundCallback(Uri? uri) {
  debugPrint("✅ HomeWidget background callback triggered: $uri");
  if (uri?.host == 'updatecounter') {
    HomeWidget.saveWidgetData<String>('title', 'Updated from background callback');
    HomeWidget.updateWidget(name: 'HomeWidgetProvider');
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    debugPrint("WorkManager Triggered: $task");

    if (task == "fetchAppointmentsForWidget") {
      debugPrint("📡 Background Task Running: API will be called now...");

      await GetStorage.init();
      final box = GetStorage();

      try {
        var profileResponse = box.read(Constant.profileResponse);
        if (profileResponse != null && profileResponse != '') {
          ProfileResponse profileData =
          ProfileResponse.fromJson(json.decode(profileResponse));
          String staffId =
              profileData.sData?.sUserProfileDetails?.iStaffID ?? '';

          var clinicResponse = box.read(Constant.clinicTokenResponse);
          if (clinicResponse != null) {
            SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
            String token = selectClinicResponse.sData?.sAuthToken ?? '';

            // Call API
            Appointmentcontroller appointmentcontroller = Appointmentcontroller();

            Map<String, dynamic> data = {
              "staff_id": staffId,
              "from_date": DateFormat('yyyy-MM-dd').format(DateTime.now()),
              "to_date": DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 2))),
            };

            final response =
            await appointmentcontroller.getAppointments(data, token);

            if (response != null) {
              GetAppointments appointments =
              GetAppointments.fromJson(response.data);

              if (appointments.sCode == 200) {
                var appointmentList = appointments.sData?.appointments ?? [];

                // Save to HomeWidget
                /*await HomeWidget.saveWidgetData<String>('doctor_name', Constant.doctorname);
                await HomeWidget.saveWidgetData<String>('clinic_name', Constant.clinicName);*/
                await HomeWidget.saveWidgetData<int>('appointment_count', appointmentList.length);

                for (int i = 0; i < appointmentList.length; i++) {
                  var appt = appointmentList[i];
                  String name = appt.name ?? 'Unknown';
                  String age = appt.age?.toString() ?? '';
                  String gender = appt.gender ?? '';
                  String serviceType = appt.serviceType ?? '';
                  String service = appt.service ?? '';
                  String time = appt.time ?? '';
                  String date = appt.date ?? ''; // <-- ✅ Add this line (depends on your model)

                  await HomeWidget.saveWidgetData<String>('appointment${i + 1}_date', date);
                  await HomeWidget.saveWidgetData<String>('appointment${i + 1}_time', time);
                  await HomeWidget.saveWidgetData<String>(
                      'appointment${i + 1}_name',
                      '$name (${gender.isNotEmpty ? gender[0] : ''}/$age)');
                  await HomeWidget.saveWidgetData<String>(
                      'appointment${i + 1}_info', '$service ($serviceType)');
                }

                await HomeWidget.updateWidget(androidName: 'MyWidgetProvider');
                debugPrint("Parsed Appointments Data: ${jsonEncode(appointmentList)}");

                debugPrint(
                    "API HIT SUCCESSFULLY - Appointments Fetched: ${appointmentList.length}");
              } else {
                debugPrint("API Hit but failed: ${appointments.sMessage}");
              }
            }
          }
        }
      } catch (e, st) {
        debugPrint("Error hitting API in background: $e\n$st");
      }
    }

    return Future.value(true);
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocaleProvider>(context);
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp(
        title: 'Flutter Demo',
        locale: provider.locale,
        supportedLocales: const [
          Locale('en'),
          Locale('hi'),
          Locale('bn'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'OpenSans',
          scaffoldBackgroundColor: Colors.white,
          primaryColor: ArgonColors.blueApp,
          indicatorColor: ArgonColors.blueApp,
          radioTheme: RadioThemeData(
            fillColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.selected)) {
                return ArgonColors.blueApp;
              }
              return Colors.grey;
            }),
          ),
          progressIndicatorTheme: ProgressIndicatorThemeData(
            color: ArgonColors.blueApp,
          ),
          inputDecorationTheme: const InputDecorationTheme(),
          colorScheme: ColorScheme.light(primary: ArgonColors.blueApp),
        ),
        home: SplashScreen(),
      ),
    );
  }
}
