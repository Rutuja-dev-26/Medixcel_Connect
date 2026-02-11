import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('bn'),
    Locale('hi')
  ];

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to our app'**
  String get welcome;

  /// No description provided for @login_button.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login_button;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @patients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get patients;

  /// No description provided for @bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get bills;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @selfHelp.
  ///
  /// In en, this message translates to:
  /// **'Self-help'**
  String get selfHelp;

  /// No description provided for @scanAndShare.
  ///
  /// In en, this message translates to:
  /// **'Scan and Share'**
  String get scanAndShare;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @appUpdates.
  ///
  /// In en, this message translates to:
  /// **'App Updates'**
  String get appUpdates;

  /// No description provided for @upcomingAppointments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Appointments'**
  String get upcomingAppointments;

  /// No description provided for @morningSummary.
  ///
  /// In en, this message translates to:
  /// **'Morning Summary'**
  String get morningSummary;

  /// No description provided for @biometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Biometric Login'**
  String get biometricLogin;

  /// No description provided for @updatePin.
  ///
  /// In en, this message translates to:
  /// **'Update PIN'**
  String get updatePin;

  /// No description provided for @switchClinic.
  ///
  /// In en, this message translates to:
  /// **'Switch Clinic'**
  String get switchClinic;

  /// No description provided for @defaultEmrSettings.
  ///
  /// In en, this message translates to:
  /// **'Default EMR Settings'**
  String get defaultEmrSettings;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @allowBackDatedAppointments.
  ///
  /// In en, this message translates to:
  /// **'Allow Back-dated Appointments'**
  String get allowBackDatedAppointments;

  /// No description provided for @hindiLanguage.
  ///
  /// In en, this message translates to:
  /// **'Hindi Language'**
  String get hindiLanguage;

  /// No description provided for @change_language.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get change_language;

  /// No description provided for @verifyPin.
  ///
  /// In en, this message translates to:
  /// **'Verify PIN'**
  String get verifyPin;

  /// No description provided for @loginWithBiometric.
  ///
  /// In en, this message translates to:
  /// **'Login With Biometric'**
  String get loginWithBiometric;

  /// No description provided for @enter4DigitPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your 4 digit PIN'**
  String get enter4DigitPin;

  /// No description provided for @signInWithOtp.
  ///
  /// In en, this message translates to:
  /// **'Sign In with OTP'**
  String get signInWithOtp;

  /// No description provided for @enterEmailOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter your Email or Mobile No.'**
  String get enterEmailOrMobile;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @setupNewPin.
  ///
  /// In en, this message translates to:
  /// **'SET-UP NEW PIN'**
  String get setupNewPin;

  /// No description provided for @enterNewPin.
  ///
  /// In en, this message translates to:
  /// **'Enter new PIN'**
  String get enterNewPin;

  /// No description provided for @reenterNewPin.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new PIN'**
  String get reenterNewPin;

  /// No description provided for @pinInstruction.
  ///
  /// In en, this message translates to:
  /// **'PIN is a 4-digit PIN that you have to set for mandatory two-factor authentication'**
  String get pinInstruction;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @pinSuccessfullySet.
  ///
  /// In en, this message translates to:
  /// **'PIN successfully set'**
  String get pinSuccessfullySet;

  /// No description provided for @pinLengthError.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4 digits long'**
  String get pinLengthError;

  /// No description provided for @pinMismatchError.
  ///
  /// In en, this message translates to:
  /// **'PIN and Re-entered PIN do not match'**
  String get pinMismatchError;

  /// No description provided for @noVisitToday.
  ///
  /// In en, this message translates to:
  /// **'You have no visit today'**
  String get noVisitToday;

  /// No description provided for @noVisit.
  ///
  /// In en, this message translates to:
  /// **'You have no visit'**
  String get noVisit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @consultFreely.
  ///
  /// In en, this message translates to:
  /// **'Consult Freely. Practice Anywhere'**
  String get consultFreely;

  /// No description provided for @selectClinic.
  ///
  /// In en, this message translates to:
  /// **'Please select your clinic'**
  String get selectClinic;

  /// No description provided for @youHaveNoBillingDetails.
  ///
  /// In en, this message translates to:
  /// **'You have no billing details'**
  String get youHaveNoBillingDetails;

  /// No description provided for @addPatient.
  ///
  /// In en, this message translates to:
  /// **'Add Patient'**
  String get addPatient;

  /// No description provided for @noPatients.
  ///
  /// In en, this message translates to:
  /// **'You have no patients yet'**
  String get noPatients;

  /// No description provided for @fillDetailsToAddPatient.
  ///
  /// In en, this message translates to:
  /// **'Fill below details to add patient'**
  String get fillDetailsToAddPatient;

  /// No description provided for @uploadProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Profile Photo'**
  String get uploadProfilePhoto;

  /// No description provided for @patientFullName.
  ///
  /// In en, this message translates to:
  /// **'Patient\'s Full Name'**
  String get patientFullName;

  /// No description provided for @enterPatientFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the patient\'s full name'**
  String get enterPatientFullName;

  /// No description provided for @dob.
  ///
  /// In en, this message translates to:
  /// **'Date Of Birth'**
  String get dob;

  /// No description provided for @enterDob.
  ///
  /// In en, this message translates to:
  /// **'Please enter the date of birth'**
  String get enterDob;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @enterAge.
  ///
  /// In en, this message translates to:
  /// **'Please enter the age'**
  String get enterAge;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @enterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter the mobile number'**
  String get enterMobileNumber;

  /// No description provided for @enterValidMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number'**
  String get enterValidMobileNumber;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @isGuardianPresent.
  ///
  /// In en, this message translates to:
  /// **'Is the guardian present?'**
  String get isGuardianPresent;

  /// No description provided for @guardian_check_message.
  ///
  /// In en, this message translates to:
  /// **'Please check if the guardian is present.'**
  String get guardian_check_message;

  /// No description provided for @guardianFullName.
  ///
  /// In en, this message translates to:
  /// **'Guardian Full Name'**
  String get guardianFullName;

  /// No description provided for @enterGuardianFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the guardian full name'**
  String get enterGuardianFullName;

  /// No description provided for @addPatientButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add Patient'**
  String get addPatientButton;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong!'**
  String get somethingWentWrong;

  /// No description provided for @quickDemo.
  ///
  /// In en, this message translates to:
  /// **'Quick Demo'**
  String get quickDemo;

  /// No description provided for @noVideoAvailable.
  ///
  /// In en, this message translates to:
  /// **'No video available for this topic'**
  String get noVideoAvailable;

  /// No description provided for @supportRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Your support request has been sent successfully!'**
  String get supportRequestSent;

  /// No description provided for @pleaseSelectSupportType.
  ///
  /// In en, this message translates to:
  /// **'Please select a support type *'**
  String get pleaseSelectSupportType;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @requestCallback.
  ///
  /// In en, this message translates to:
  /// **'Request Callback'**
  String get requestCallback;

  /// No description provided for @supportType.
  ///
  /// In en, this message translates to:
  /// **'Support Type'**
  String get supportType;

  /// No description provided for @appointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointments;

  /// No description provided for @abha.
  ///
  /// In en, this message translates to:
  /// **'ABHA'**
  String get abha;

  /// No description provided for @emr.
  ///
  /// In en, this message translates to:
  /// **'EMR (Electronic Medical Record)'**
  String get emr;

  /// No description provided for @teleconsultation.
  ///
  /// In en, this message translates to:
  /// **'Tele Consultation'**
  String get teleconsultation;

  /// No description provided for @mis.
  ///
  /// In en, this message translates to:
  /// **'MIS (Management Information System)'**
  String get mis;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @billDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill Details'**
  String get billDetailsTitle;

  /// No description provided for @billItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill Items'**
  String get billItemsTitle;

  /// No description provided for @consultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get consultation;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @taxesLabel.
  ///
  /// In en, this message translates to:
  /// **'Taxes'**
  String get taxesLabel;

  /// No description provided for @netAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Net Amount'**
  String get netAmountLabel;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @paidAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmountLabel;

  /// No description provided for @pendingAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending Amount'**
  String get pendingAmountLabel;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @sNoLabel.
  ///
  /// In en, this message translates to:
  /// **'SNo'**
  String get sNoLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @detailLabel.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get detailLabel;

  /// No description provided for @paidByLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid ₹{amount} by {paymentMode}'**
  String paidByLabel(Object amount, Object paymentMode);

  /// No description provided for @billNumber.
  ///
  /// In en, this message translates to:
  /// **'Bill Number :'**
  String get billNumber;

  /// No description provided for @visitNumber.
  ///
  /// In en, this message translates to:
  /// **'Visit No'**
  String get visitNumber;

  /// No description provided for @billedTo.
  ///
  /// In en, this message translates to:
  /// **'Billed To :'**
  String get billedTo;

  /// No description provided for @billDate.
  ///
  /// In en, this message translates to:
  /// **'Bill Date :'**
  String get billDate;

  /// No description provided for @visitDate.
  ///
  /// In en, this message translates to:
  /// **'Visit Date :'**
  String get visitDate;

  /// No description provided for @pendingAmount.
  ///
  /// In en, this message translates to:
  /// **'Pending Amount :'**
  String get pendingAmount;

  /// No description provided for @visitTime.
  ///
  /// In en, this message translates to:
  /// **'Visit Time :'**
  String get visitTime;

  /// No description provided for @inClinic.
  ///
  /// In en, this message translates to:
  /// **'in clinic'**
  String get inClinic;

  /// No description provided for @withDoctor.
  ///
  /// In en, this message translates to:
  /// **'with'**
  String get withDoctor;

  /// No description provided for @onDateAtTime.
  ///
  /// In en, this message translates to:
  /// **'on {date} at {time}'**
  String onDateAtTime(Object date, Object time);

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @currentWeek.
  ///
  /// In en, this message translates to:
  /// **'Current Week'**
  String get currentWeek;

  /// No description provided for @currentMonth.
  ///
  /// In en, this message translates to:
  /// **'Current Month'**
  String get currentMonth;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'(Rs.)'**
  String get currencySymbol;

  /// No description provided for @billed.
  ///
  /// In en, this message translates to:
  /// **'Billed'**
  String get billed;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// No description provided for @yearToDate.
  ///
  /// In en, this message translates to:
  /// **'Year to Date'**
  String get yearToDate;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To Date'**
  String get toDate;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @newP.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newP;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @avgPatientLoad.
  ///
  /// In en, this message translates to:
  /// **'Avg Patient Load'**
  String get avgPatientLoad;

  /// No description provided for @avgPatientWaitTime.
  ///
  /// In en, this message translates to:
  /// **'Avg Patient Wait Time'**
  String get avgPatientWaitTime;

  /// No description provided for @mins.
  ///
  /// In en, this message translates to:
  /// **'Mins'**
  String get mins;

  /// No description provided for @noOfLogins.
  ///
  /// In en, this message translates to:
  /// **'No of Logins'**
  String get noOfLogins;

  /// No description provided for @logins.
  ///
  /// In en, this message translates to:
  /// **'Logins'**
  String get logins;

  /// No description provided for @timeSpent.
  ///
  /// In en, this message translates to:
  /// **'Time Spent'**
  String get timeSpent;

  /// No description provided for @timeInHrs.
  ///
  /// In en, this message translates to:
  /// **'Time in Hrs'**
  String get timeInHrs;

  /// No description provided for @appointmentType.
  ///
  /// In en, this message translates to:
  /// **'Appointment Type'**
  String get appointmentType;

  /// No description provided for @clinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get clinic;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @abdm.
  ///
  /// In en, this message translates to:
  /// **'ABDM'**
  String get abdm;

  /// No description provided for @hfr.
  ///
  /// In en, this message translates to:
  /// **'HFR'**
  String get hfr;

  /// No description provided for @hprDhis.
  ///
  /// In en, this message translates to:
  /// **'HPR DHIS'**
  String get hprDhis;

  /// No description provided for @dhis.
  ///
  /// In en, this message translates to:
  /// **'DHIS'**
  String get dhis;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @languageBengali.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get languageBengali;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @useAI.
  ///
  /// In en, this message translates to:
  /// **'Use AI'**
  String get useAI;

  /// No description provided for @writeClinicalNotes.
  ///
  /// In en, this message translates to:
  /// **'Write Clinical Notes'**
  String get writeClinicalNotes;

  /// No description provided for @medicalSummary.
  ///
  /// In en, this message translates to:
  /// **'Medical Summary'**
  String get medicalSummary;

  /// No description provided for @visitedSummaryText.
  ///
  /// In en, this message translates to:
  /// **'Visited 15 days ago for hypertension and high cholesterol. Often complains of headaches and dizziness (6 visits this year). Takes Amlodipine 5 mg and Atorvastatin 20 mg. Allergic to penicillin and peanuts. Has Type 2 Diabetes for 10 years. Smokes 5 cigs/day, drinks alcohol occasionally. Family history of heart disease and diabetes. BP: 150/90, BMI: 28. Needs diet changes and to quit smoking for better health.'**
  String get visitedSummaryText;

  /// No description provided for @clickToTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Click to take photo'**
  String get clickToTakePhoto;

  /// No description provided for @complaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get complaints;

  /// No description provided for @vitals.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get vitals;

  /// No description provided for @diagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get diagnosis;

  /// No description provided for @icd10.
  ///
  /// In en, this message translates to:
  /// **'ICD-10'**
  String get icd10;

  /// No description provided for @prescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get prescription;

  /// No description provided for @searchMedicinesHint.
  ///
  /// In en, this message translates to:
  /// **'Search medicines.'**
  String get searchMedicinesHint;

  /// No description provided for @doctorsPad.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s Pad'**
  String get doctorsPad;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @followUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-Up'**
  String get followUp;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @doctorNote.
  ///
  /// In en, this message translates to:
  /// **'Doctor Note'**
  String get doctorNote;

  /// No description provided for @abhaRecords.
  ///
  /// In en, this message translates to:
  /// **'ABHA Records'**
  String get abhaRecords;

  /// No description provided for @how_to_book_appointment_new_patient.
  ///
  /// In en, this message translates to:
  /// **'How to book an appointment for a new patient?'**
  String get how_to_book_appointment_new_patient;

  /// No description provided for @how_to_book_appointment_existing_patient.
  ///
  /// In en, this message translates to:
  /// **'How to book an appointment for an existing patient?'**
  String get how_to_book_appointment_existing_patient;

  /// No description provided for @how_to_book_appointment_with_abha.
  ///
  /// In en, this message translates to:
  /// **'How to book an appointment with ABHA?'**
  String get how_to_book_appointment_with_abha;

  /// No description provided for @how_to_update_patient_details.
  ///
  /// In en, this message translates to:
  /// **'How to update patient details when adding an appointment?'**
  String get how_to_update_patient_details;

  /// No description provided for @how_to_reschedule_cancel_appointment.
  ///
  /// In en, this message translates to:
  /// **'How to reschedule or cancel an appointment?'**
  String get how_to_reschedule_cancel_appointment;

  /// No description provided for @how_to_view_daily_visit_list.
  ///
  /// In en, this message translates to:
  /// **'How to view the daily visit list?'**
  String get how_to_view_daily_visit_list;

  /// No description provided for @how_to_view_upcoming_visit_list.
  ///
  /// In en, this message translates to:
  /// **'How to view upcoming visit list?'**
  String get how_to_view_upcoming_visit_list;

  /// No description provided for @how_to_view_past_visit_list.
  ///
  /// In en, this message translates to:
  /// **'How to view past visit list?'**
  String get how_to_view_past_visit_list;

  /// No description provided for @how_to_search_patient_and_view_record.
  ///
  /// In en, this message translates to:
  /// **'How to search for a patient and see their complete medical record?'**
  String get how_to_search_patient_and_view_record;

  /// No description provided for @how_to_view_patient_records_abdm.
  ///
  /// In en, this message translates to:
  /// **'How to view patient records via ABDM?'**
  String get how_to_view_patient_records_abdm;

  /// No description provided for @how_to_pay_pending_bill.
  ///
  /// In en, this message translates to:
  /// **'How to pay a pending bill?'**
  String get how_to_pay_pending_bill;

  /// No description provided for @how_to_access_patient_bills.
  ///
  /// In en, this message translates to:
  /// **'How to access patient bills?'**
  String get how_to_access_patient_bills;

  /// No description provided for @how_to_check_pending_payments_today.
  ///
  /// In en, this message translates to:
  /// **'How to check pending payments for the day?'**
  String get how_to_check_pending_payments_today;

  /// No description provided for @how_to_create_abha_for_new_patient.
  ///
  /// In en, this message translates to:
  /// **'How to create ABHA for new patients?'**
  String get how_to_create_abha_for_new_patient;

  /// No description provided for @how_to_link_existing_abha_with_appointment.
  ///
  /// In en, this message translates to:
  /// **'How to link a patient’s existing ABHA with an appointment?'**
  String get how_to_link_existing_abha_with_appointment;

  /// No description provided for @how_to_link_abha_completed_consultation.
  ///
  /// In en, this message translates to:
  /// **'How to link ABHA for a completed consultation?'**
  String get how_to_link_abha_completed_consultation;

  /// No description provided for @how_to_upload_rx_complete_consultation.
  ///
  /// In en, this message translates to:
  /// **'How to upload an Rx and complete a consultation?'**
  String get how_to_upload_rx_complete_consultation;

  /// No description provided for @how_to_add_notes_complete_consultation.
  ///
  /// In en, this message translates to:
  /// **'How to add clinical notes and complete a consultation?'**
  String get how_to_add_notes_complete_consultation;

  /// No description provided for @how_to_consult_using_voice_analyzer.
  ///
  /// In en, this message translates to:
  /// **'How to consult using the Voice analyzer?'**
  String get how_to_consult_using_voice_analyzer;

  /// No description provided for @how_to_view_prescription_info.
  ///
  /// In en, this message translates to:
  /// **'How to view prescription or consultation information for the patient?'**
  String get how_to_view_prescription_info;

  /// No description provided for @how_to_send_prescription_info_whatsapp.
  ///
  /// In en, this message translates to:
  /// **'How to send prescription or consultation information to the patient via WhatsApp?'**
  String get how_to_send_prescription_info_whatsapp;

  /// No description provided for @how_to_create_prescription_templates.
  ///
  /// In en, this message translates to:
  /// **'How to create pre-set prescription templates?'**
  String get how_to_create_prescription_templates;

  /// No description provided for @how_to_create_test_recommendation_lists.
  ///
  /// In en, this message translates to:
  /// **'How to create test recommendation lists?'**
  String get how_to_create_test_recommendation_lists;

  /// No description provided for @how_to_add_complete_tele_consult.
  ///
  /// In en, this message translates to:
  /// **'How to add and complete a tele-consult?'**
  String get how_to_add_complete_tele_consult;

  /// No description provided for @how_to_enable_tele_consultation.
  ///
  /// In en, this message translates to:
  /// **'How to enable tele-consultation?'**
  String get how_to_enable_tele_consultation;

  /// No description provided for @how_to_change_account_password.
  ///
  /// In en, this message translates to:
  /// **'How to change account password?'**
  String get how_to_change_account_password;

  /// No description provided for @how_to_change_account_pin.
  ///
  /// In en, this message translates to:
  /// **'How to change account PIN?'**
  String get how_to_change_account_pin;

  /// No description provided for @how_to_consult_in_multiple_clinics.
  ///
  /// In en, this message translates to:
  /// **'How to consult in multiple clinics?'**
  String get how_to_consult_in_multiple_clinics;

  /// No description provided for @how_to_switch_between_clinics.
  ///
  /// In en, this message translates to:
  /// **'How to switch between clinics?'**
  String get how_to_switch_between_clinics;

  /// No description provided for @how_to_set_primary_consultation_type.
  ///
  /// In en, this message translates to:
  /// **'How to set the primary consultation type?'**
  String get how_to_set_primary_consultation_type;

  /// No description provided for @how_to_setup_biometric_login.
  ///
  /// In en, this message translates to:
  /// **'How to setup biometric login?'**
  String get how_to_setup_biometric_login;

  /// No description provided for @how_to_check_clinic_insights.
  ///
  /// In en, this message translates to:
  /// **'How to check clinic insights?'**
  String get how_to_check_clinic_insights;

  /// No description provided for @doctorNotesAnalyser.
  ///
  /// In en, this message translates to:
  /// **'Doctor Notes Analyser'**
  String get doctorNotesAnalyser;

  /// No description provided for @transcribedNotes.
  ///
  /// In en, this message translates to:
  /// **'Transcribed Notes'**
  String get transcribedNotes;

  /// No description provided for @chiefComplaints.
  ///
  /// In en, this message translates to:
  /// **'Chief Complaints'**
  String get chiefComplaints;

  /// No description provided for @advice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get advice;

  /// No description provided for @provisionalDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Provisional Diagnosis'**
  String get provisionalDiagnosis;

  /// No description provided for @drugListSelectOne.
  ///
  /// In en, this message translates to:
  /// **'Drug List - Select one from list'**
  String get drugListSelectOne;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @bloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get bloodPressure;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get heartRate;

  /// No description provided for @noPrescriptionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No prescriptions available'**
  String get noPrescriptionsAvailable;

  /// No description provided for @strength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get strength;

  /// No description provided for @formulation.
  ///
  /// In en, this message translates to:
  /// **'Formulation'**
  String get formulation;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @noOfDays.
  ///
  /// In en, this message translates to:
  /// **'No. of Days'**
  String get noOfDays;

  /// No description provided for @instruction.
  ///
  /// In en, this message translates to:
  /// **'Instruction'**
  String get instruction;

  /// No description provided for @matchingDrugs.
  ///
  /// In en, this message translates to:
  /// **'Matching Drugs'**
  String get matchingDrugs;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @visitHistory.
  ///
  /// In en, this message translates to:
  /// **'Visit History'**
  String get visitHistory;

  /// No description provided for @noVisitHistoryFound.
  ///
  /// In en, this message translates to:
  /// **'No Visit History Found'**
  String get noVisitHistoryFound;

  /// No description provided for @noDoctorNotesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No doctor notes available'**
  String get noDoctorNotesAvailable;

  /// No description provided for @unknownComplaint.
  ///
  /// In en, this message translates to:
  /// **'Unknown Complaint'**
  String get unknownComplaint;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @dosageFrequency.
  ///
  /// In en, this message translates to:
  /// **'Dosage | Frequency'**
  String get dosageFrequency;

  /// No description provided for @drugNameStrengthFormulation.
  ///
  /// In en, this message translates to:
  /// **'Drug Name [Strength | Formulation]'**
  String get drugNameStrengthFormulation;

  /// No description provided for @doctorNotes.
  ///
  /// In en, this message translates to:
  /// **'Doctor Notes'**
  String get doctorNotes;

  /// No description provided for @unknownVital.
  ///
  /// In en, this message translates to:
  /// **'Unknown Vital'**
  String get unknownVital;

  /// No description provided for @vitalName.
  ///
  /// In en, this message translates to:
  /// **'Vital Name'**
  String get vitalName;

  /// No description provided for @noImageFound.
  ///
  /// In en, this message translates to:
  /// **'No image found'**
  String get noImageFound;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// No description provided for @noDocumentFound.
  ///
  /// In en, this message translates to:
  /// **'No document found'**
  String get noDocumentFound;

  /// No description provided for @consultationDetails.
  ///
  /// In en, this message translates to:
  /// **'Consultation Details'**
  String get consultationDetails;

  /// No description provided for @tapToStop.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop'**
  String get tapToStop;

  /// No description provided for @consultationAboutToComplete.
  ///
  /// In en, this message translates to:
  /// **'It is about to complete the consultation'**
  String get consultationAboutToComplete;

  /// No description provided for @consultationDataGathered.
  ///
  /// In en, this message translates to:
  /// **'We have almost gathered your consultation data'**
  String get consultationDataGathered;

  /// No description provided for @analysingData.
  ///
  /// In en, this message translates to:
  /// **'Analysing Data'**
  String get analysingData;

  /// No description provided for @transcribedNote.
  ///
  /// In en, this message translates to:
  /// **'Transcribed Note'**
  String get transcribedNote;

  /// No description provided for @totalUsageTime.
  ///
  /// In en, this message translates to:
  /// **'Total Usage Time'**
  String get totalUsageTime;

  /// No description provided for @analysedNotedSummary.
  ///
  /// In en, this message translates to:
  /// **'Analysed Noted Summary'**
  String get analysedNotedSummary;

  /// No description provided for @analysedOn.
  ///
  /// In en, this message translates to:
  /// **'Analysed on'**
  String get analysedOn;

  /// No description provided for @hearRecording.
  ///
  /// In en, this message translates to:
  /// **'Hear Recording'**
  String get hearRecording;

  /// No description provided for @drugList.
  ///
  /// In en, this message translates to:
  /// **'Drug List'**
  String get drugList;

  /// No description provided for @noAdvice.
  ///
  /// In en, this message translates to:
  /// **'No advice'**
  String get noAdvice;

  /// No description provided for @noDiagnosisAvailable.
  ///
  /// In en, this message translates to:
  /// **'No diagnosis available'**
  String get noDiagnosisAvailable;

  /// No description provided for @noVitalsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No vitals available'**
  String get noVitalsAvailable;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @fillBelowDetailsToAddPatient.
  ///
  /// In en, this message translates to:
  /// **'Fill below details to add patient'**
  String get fillBelowDetailsToAddPatient;

  /// No description provided for @patientsFullName.
  ///
  /// In en, this message translates to:
  /// **'Patient\'s Full Name'**
  String get patientsFullName;

  /// No description provided for @pleaseEnterPatientsFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the patient\'s full name'**
  String get pleaseEnterPatientsFullName;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date Of Birth'**
  String get dateOfBirth;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @pleaseEnterGuardianFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the guardian full name'**
  String get pleaseEnterGuardianFullName;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @searchPatientName.
  ///
  /// In en, this message translates to:
  /// **'Search Patient by Name, Number, Mobile, or ABHA'**
  String get searchPatientName;

  /// No description provided for @enterPatientHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Patient by Name, Number, Mobile, or ABHA'**
  String get enterPatientHint;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'+ Add New'**
  String get addNew;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age: '**
  String get ageLabel;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender: '**
  String get genderLabel;

  /// No description provided for @abhaIdLabel.
  ///
  /// In en, this message translates to:
  /// **'ABHA Id: '**
  String get abhaIdLabel;

  /// No description provided for @availableSlots.
  ///
  /// In en, this message translates to:
  /// **'Available Slots'**
  String get availableSlots;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @consultantFees.
  ///
  /// In en, this message translates to:
  /// **'Consultant Fees'**
  String get consultantFees;

  /// No description provided for @walkInConsultation.
  ///
  /// In en, this message translates to:
  /// **'Walk-in Consultation'**
  String get walkInConsultation;

  /// No description provided for @selectConsultantType.
  ///
  /// In en, this message translates to:
  /// **'Select Consultant Type :'**
  String get selectConsultantType;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// No description provided for @payLater.
  ///
  /// In en, this message translates to:
  /// **'Pay Later'**
  String get payLater;

  /// No description provided for @pleaseEnterValidMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number'**
  String get pleaseEnterValidMobileNumber;

  /// No description provided for @enterPatientName.
  ///
  /// In en, this message translates to:
  /// **'Enter Patient Name'**
  String get enterPatientName;

  /// No description provided for @patient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patient;

  /// No description provided for @visitDateTime.
  ///
  /// In en, this message translates to:
  /// **'Visit Date & Time'**
  String get visitDateTime;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get bookNow;

  /// No description provided for @bookWithAbha.
  ///
  /// In en, this message translates to:
  /// **'Book With ABHA'**
  String get bookWithAbha;

  /// No description provided for @appointmentActions.
  ///
  /// In en, this message translates to:
  /// **'Appointment Actions'**
  String get appointmentActions;

  /// No description provided for @rxUploadAndSave.
  ///
  /// In en, this message translates to:
  /// **'Rx upload and save'**
  String get rxUploadAndSave;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @linkWithAbha.
  ///
  /// In en, this message translates to:
  /// **'Link with ABHA'**
  String get linkWithAbha;

  /// No description provided for @viewRx.
  ///
  /// In en, this message translates to:
  /// **'View Rx'**
  String get viewRx;

  /// No description provided for @cancelAppointment.
  ///
  /// In en, this message translates to:
  /// **'Cancel Appointment'**
  String get cancelAppointment;

  /// No description provided for @enterYourReasonHere.
  ///
  /// In en, this message translates to:
  /// **'Enter your reason here'**
  String get enterYourReasonHere;

  /// No description provided for @uploadRx.
  ///
  /// In en, this message translates to:
  /// **'Upload Rx'**
  String get uploadRx;

  /// No description provided for @useCamera.
  ///
  /// In en, this message translates to:
  /// **'Use Camera'**
  String get useCamera;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @healthIdAbhaAddress.
  ///
  /// In en, this message translates to:
  /// **'Health ID (ABHA Address)'**
  String get healthIdAbhaAddress;

  /// No description provided for @healthId.
  ///
  /// In en, this message translates to:
  /// **'Health ID'**
  String get healthId;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @createAbha.
  ///
  /// In en, this message translates to:
  /// **'Create ABHA'**
  String get createAbha;

  /// No description provided for @igree1.
  ///
  /// In en, this message translates to:
  /// **'I intend to create Ayushman Bharat Health Account Number (“ABHA number”) and Ayushman Bharat Health Account address (“ABHA Address”) using a document other than Aadhaar. (Click here to proceed further)'**
  String get igree1;

  /// No description provided for @igree2.
  ///
  /// In en, this message translates to:
  /// **'I consent to the usage of my ABHA address and ABHA number for linking my legacy (past) government health records and those which will be generated during this encounter.'**
  String get igree2;

  /// No description provided for @igree3.
  ///
  /// In en, this message translates to:
  /// **'I authorize the sharing of all my health records with healthcare provider(s) for the purpose of providing healthcare services to me during this encounter.'**
  String get igree3;

  /// No description provided for @igree4.
  ///
  /// In en, this message translates to:
  /// **'I consent to the anonymization and subsequent use of my government health records for public health purposes.'**
  String get igree4;

  /// No description provided for @igree5.
  ///
  /// In en, this message translates to:
  /// **'I, confirm that I have duly informed and explained the beneficiary of the contents of consent for the aforementioned purposes.'**
  String get igree5;

  /// No description provided for @igree6.
  ///
  /// In en, this message translates to:
  /// **'I have been explained about the consent as stated above and hereby provide my consent for the aforementioned purposes.'**
  String get igree6;

  /// No description provided for @checkAvailableAbhaAddress.
  ///
  /// In en, this message translates to:
  /// **'Check Available ABHA Address'**
  String get checkAvailableAbhaAddress;

  /// No description provided for @abhaNumber.
  ///
  /// In en, this message translates to:
  /// **'ABHA Number'**
  String get abhaNumber;

  /// No description provided for @linkExisting.
  ///
  /// In en, this message translates to:
  /// **'Link Existing'**
  String get linkExisting;

  /// No description provided for @createNew.
  ///
  /// In en, this message translates to:
  /// **'Create New'**
  String get createNew;

  /// No description provided for @createVia.
  ///
  /// In en, this message translates to:
  /// **'Create Via'**
  String get createVia;

  /// No description provided for @aadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Number'**
  String get aadhaarNumber;

  /// No description provided for @iHerebyDeclareThat.
  ///
  /// In en, this message translates to:
  /// **'I hereby declare that'**
  String get iHerebyDeclareThat;

  /// No description provided for @agreeAll.
  ///
  /// In en, this message translates to:
  /// **'Agree All'**
  String get agreeAll;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @useExisting.
  ///
  /// In en, this message translates to:
  /// **'Use Existing'**
  String get useExisting;

  /// No description provided for @createAbhaAddress.
  ///
  /// In en, this message translates to:
  /// **'Create ABHA Address'**
  String get createAbhaAddress;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @enterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter First Name'**
  String get enterFirstName;

  /// No description provided for @middleName.
  ///
  /// In en, this message translates to:
  /// **'Middle Name'**
  String get middleName;

  /// No description provided for @enterMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Enter Middle Name'**
  String get enterMiddleName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @enterLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter Last Name'**
  String get enterLastName;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @emailId.
  ///
  /// In en, this message translates to:
  /// **'Email ID'**
  String get emailId;

  /// No description provided for @enterEmailId.
  ///
  /// In en, this message translates to:
  /// **'Enter Email ID'**
  String get enterEmailId;

  /// No description provided for @enterMobileNo.
  ///
  /// In en, this message translates to:
  /// **'Enter Mobile Number'**
  String get enterMobileNo;

  /// No description provided for @pinCode.
  ///
  /// In en, this message translates to:
  /// **'Pin Code'**
  String get pinCode;

  /// No description provided for @enterPincode.
  ///
  /// In en, this message translates to:
  /// **'Enter Pincode'**
  String get enterPincode;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @abhaId.
  ///
  /// In en, this message translates to:
  /// **'ABHA ID'**
  String get abhaId;

  /// No description provided for @suggestedAbhaAddress.
  ///
  /// In en, this message translates to:
  /// **'Suggested ABHA Address'**
  String get suggestedAbhaAddress;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @linkHealthId.
  ///
  /// In en, this message translates to:
  /// **'Link Health ID'**
  String get linkHealthId;

  /// No description provided for @authenticationMethod.
  ///
  /// In en, this message translates to:
  /// **'Authentication Method'**
  String get authenticationMethod;

  /// No description provided for @otp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get otp;

  /// No description provided for @verifyAndLink.
  ///
  /// In en, this message translates to:
  /// **'Verify & Link'**
  String get verifyAndLink;

  /// No description provided for @msg_no_slots_available.
  ///
  /// In en, this message translates to:
  /// **'slots are not available'**
  String get msg_no_slots_available;

  /// No description provided for @fileSize.
  ///
  /// In en, this message translates to:
  /// **'File Size'**
  String get fileSize;

  /// No description provided for @teleConsultDetails.
  ///
  /// In en, this message translates to:
  /// **'Tele-Consult Details'**
  String get teleConsultDetails;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @consultationType.
  ///
  /// In en, this message translates to:
  /// **'Consultation Type'**
  String get consultationType;

  /// No description provided for @addedOn.
  ///
  /// In en, this message translates to:
  /// **'Added On'**
  String get addedOn;

  /// No description provided for @addedBy.
  ///
  /// In en, this message translates to:
  /// **'Added By'**
  String get addedBy;

  /// No description provided for @patientConsentStatus.
  ///
  /// In en, this message translates to:
  /// **'Patient Consent Status'**
  String get patientConsentStatus;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @teleConsultChecklist.
  ///
  /// In en, this message translates to:
  /// **'Tele-Consult Checklist'**
  String get teleConsultChecklist;

  /// No description provided for @meetingHistory.
  ///
  /// In en, this message translates to:
  /// **'Meeting History'**
  String get meetingHistory;

  /// No description provided for @meetingPending.
  ///
  /// In en, this message translates to:
  /// **'Meeting is still pending!'**
  String get meetingPending;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// No description provided for @enterPayment.
  ///
  /// In en, this message translates to:
  /// **'Enter Payment'**
  String get enterPayment;

  /// No description provided for @paymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get paymentMode;

  /// No description provided for @acceptPayment.
  ///
  /// In en, this message translates to:
  /// **'Accept Payment'**
  String get acceptPayment;

  /// No description provided for @continueW.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueW;

  /// No description provided for @youHavePendingAmount.
  ///
  /// In en, this message translates to:
  /// **'You have a pending amount'**
  String get youHavePendingAmount;

  /// No description provided for @pendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Pending Payment'**
  String get pendingPayment;

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collect;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'bn', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'bn': return AppLocalizationsBn();
    case 'hi': return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
