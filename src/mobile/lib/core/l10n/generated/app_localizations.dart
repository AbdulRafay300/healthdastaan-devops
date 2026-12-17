import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'HealthDastaan'**
  String get appTitle;

  /// Home bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Health record bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Health record'**
  String get tabBookOfLife;

  /// Mental Health bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Mental Health'**
  String get tabMentalHealth;

  /// Doctors bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get tabDoctors;

  /// Profile bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Title for the system status screen
  ///
  /// In en, this message translates to:
  /// **'System Status'**
  String get systemStatusTitle;

  /// Subtitle for system status screen
  ///
  /// In en, this message translates to:
  /// **'End-to-end API & Service Connectivity'**
  String get systemStatusSubtitle;

  /// Label for backend REST API status
  ///
  /// In en, this message translates to:
  /// **'Backend REST API'**
  String get backendService;

  /// Label for database status
  ///
  /// In en, this message translates to:
  /// **'PostgreSQL Database'**
  String get databaseService;

  /// Label for AI service status
  ///
  /// In en, this message translates to:
  /// **'AI Health Service'**
  String get aiService;

  /// Status text when service is running
  ///
  /// In en, this message translates to:
  /// **'Operational'**
  String get statusOperational;

  /// Status text when service is degraded
  ///
  /// In en, this message translates to:
  /// **'Degraded'**
  String get statusDegraded;

  /// Status text when service is down
  ///
  /// In en, this message translates to:
  /// **'Offline / Down'**
  String get statusDown;

  /// Status text when service state is unknown
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// Button to refresh health status
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// Message shown while checking health
  ///
  /// In en, this message translates to:
  /// **'Checking service connectivity...'**
  String get checkingStatus;

  /// Message shown when offline
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Operating in offline mode.'**
  String get offlineBannerMessage;

  /// Language selector label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Urdu language name
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get urdu;

  /// Roman Urdu language name
  ///
  /// In en, this message translates to:
  /// **'Roman Urdu'**
  String get romanUrdu;

  /// Label showing the current flavor environment
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environmentLabel;

  /// Label showing the active API base URL
  ///
  /// In en, this message translates to:
  /// **'API Base URL'**
  String get apiBaseUrlLabel;

  /// Placeholder content for unbuilt features
  ///
  /// In en, this message translates to:
  /// **'This feature module is under active construction.'**
  String get placeholderScreenContent;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Generic unexpected error message
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get unexpectedError;

  /// No description provided for @phrTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Health Record'**
  String get phrTitle;

  /// No description provided for @vitalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vitals & Biometrics'**
  String get vitalsTitle;

  /// No description provided for @addVital.
  ///
  /// In en, this message translates to:
  /// **'Log Vital Sign'**
  String get addVital;

  /// No description provided for @conditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conditions & Diagnoses'**
  String get conditionsTitle;

  /// No description provided for @addCondition.
  ///
  /// In en, this message translates to:
  /// **'Add Condition'**
  String get addCondition;

  /// No description provided for @medicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions & Medications'**
  String get medicationsTitle;

  /// No description provided for @addMedication.
  ///
  /// In en, this message translates to:
  /// **'Add Medication'**
  String get addMedication;

  /// No description provided for @allergiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Allergies & Intolerances'**
  String get allergiesTitle;

  /// No description provided for @addAllergy.
  ///
  /// In en, this message translates to:
  /// **'Add Allergy'**
  String get addAllergy;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Documents & Reports'**
  String get documentsTitle;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get uploadDocument;

  /// No description provided for @patientProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient Demographics Profile'**
  String get patientProfileTitle;

  /// No description provided for @noRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No records found in this category.'**
  String get noRecordsFound;

  /// No description provided for @fhirReadOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Read-only view. This bundle contains private health information.'**
  String get fhirReadOnlyNotice;

  /// No description provided for @errorFallback.
  ///
  /// In en, this message translates to:
  /// **'We could not complete this request.'**
  String get errorFallback;

  /// No description provided for @errorBadRequest.
  ///
  /// In en, this message translates to:
  /// **'Check your entries and try again.'**
  String get errorBadRequest;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'We could not verify your sign-in. Try again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this action.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item is unavailable.'**
  String get errorNotFound;

  /// No description provided for @errorMethodNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This action is unavailable.'**
  String get errorMethodNotAllowed;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'We could not complete this request. Review the details and try again.'**
  String get errorConflict;

  /// No description provided for @errorUnprocessableEntity.
  ///
  /// In en, this message translates to:
  /// **'Check your entries and try again.'**
  String get errorUnprocessableEntity;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Wait a moment before trying again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorInternalServerError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again in a moment.'**
  String get errorInternalServerError;

  /// No description provided for @errorNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'This action is unavailable.'**
  String get errorNotImplemented;

  /// No description provided for @errorBadGateway.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again shortly.'**
  String get errorBadGateway;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again shortly.'**
  String get errorServiceUnavailable;

  /// No description provided for @errorDatabaseError.
  ///
  /// In en, this message translates to:
  /// **'We could not complete this request. Try again later.'**
  String get errorDatabaseError;

  /// No description provided for @errorPayloadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a smaller file and try again.'**
  String get errorPayloadTooLarge;

  /// No description provided for @errorPractitionerNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Your doctor access is unavailable. Check your application status.'**
  String get errorPractitionerNotApproved;

  /// No description provided for @errorRejectionReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for rejecting this application.'**
  String get errorRejectionReasonRequired;

  /// No description provided for @errorUserNotVerified.
  ///
  /// In en, this message translates to:
  /// **'The applicant must verify their account before you can approve it.'**
  String get errorUserNotVerified;

  /// No description provided for @errorInvalidStatusTransition.
  ///
  /// In en, this message translates to:
  /// **'This action is not valid for the current status.'**
  String get errorInvalidStatusTransition;

  /// No description provided for @errorDecisionAlreadyRecorded.
  ///
  /// In en, this message translates to:
  /// **'A decision has already been recorded. Refresh to see it.'**
  String get errorDecisionAlreadyRecorded;

  /// No description provided for @errorRegistrationConflict.
  ///
  /// In en, this message translates to:
  /// **'We could not complete registration with these details.'**
  String get errorRegistrationConflict;

  /// No description provided for @errorDuplicateRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Check your registration number and try again.'**
  String get errorDuplicateRegistrationNumber;

  /// No description provided for @errorAccountExists.
  ///
  /// In en, this message translates to:
  /// **'We could not complete registration with these details.'**
  String get errorAccountExists;

  /// No description provided for @errorPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Verify your contact details to continue.'**
  String get errorPendingVerification;

  /// No description provided for @errorPractitionerRejected.
  ///
  /// In en, this message translates to:
  /// **'Your doctor application was rejected. View the decision for details.'**
  String get errorPractitionerRejected;

  /// No description provided for @errorOrganizationPending.
  ///
  /// In en, this message translates to:
  /// **'Your clinic or hospital is awaiting approval.'**
  String get errorOrganizationPending;

  /// No description provided for @errorAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended. Contact support for help.'**
  String get errorAccountSuspended;

  /// No description provided for @errorAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Your account is locked. Contact support for help.'**
  String get errorAccountLocked;

  /// No description provided for @errorMfaRequired.
  ///
  /// In en, this message translates to:
  /// **'Complete the security check to continue.'**
  String get errorMfaRequired;

  /// No description provided for @errorMfaInvalid.
  ///
  /// In en, this message translates to:
  /// **'We could not verify this code. Try again.'**
  String get errorMfaInvalid;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Check your sign-in details and try again.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorPhoneAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered. Sign in or reset your password.'**
  String get errorPhoneAlreadyRegistered;

  /// No description provided for @errorEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Sign in or reset your password.'**
  String get errorEmailAlreadyRegistered;

  /// No description provided for @errorNationalIdAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This CNIC or passport is already registered. Sign in or reset your password.'**
  String get errorNationalIdAlreadyRegistered;

  /// No description provided for @errorProfileIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile before performing this action.'**
  String get errorProfileIncomplete;

  /// No description provided for @errorContactAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'This contact value is already verified.'**
  String get errorContactAlreadyVerified;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the verification code and try again.'**
  String get errorOtpInvalid;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new code.'**
  String get errorOtpExpired;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Wait before trying again.'**
  String get errorRateLimited;

  /// No description provided for @errorWrongPortal.
  ///
  /// In en, this message translates to:
  /// **'Use the portal for your account to sign in.'**
  String get errorWrongPortal;

  /// No description provided for @applicationStatus.
  ///
  /// In en, this message translates to:
  /// **'Application status'**
  String get applicationStatus;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get signInAgain;

  /// No description provided for @reviewReady.
  ///
  /// In en, this message translates to:
  /// **'Credentials submitted for review.'**
  String get reviewReady;

  /// No description provided for @reviewIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Add the missing credentials.'**
  String get reviewIncomplete;

  /// No description provided for @pmdcCredential.
  ///
  /// In en, this message translates to:
  /// **'PMDC certificate'**
  String get pmdcCredential;

  /// No description provided for @degreeCredential.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get degreeCredential;

  /// No description provided for @cnicCredential.
  ///
  /// In en, this message translates to:
  /// **'CNIC copy'**
  String get cnicCredential;

  /// No description provided for @chooseClinicalFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseClinicalFile;

  /// No description provided for @clinicalFileRules.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPEG, or PNG, up to 5 MiB.'**
  String get clinicalFileRules;

  /// No description provided for @invalidClinicalFile.
  ///
  /// In en, this message translates to:
  /// **'Select a valid PDF, JPEG, or PNG file up to 5 MiB.'**
  String get invalidClinicalFile;

  /// No description provided for @replaceCredential.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceCredential;

  /// No description provided for @deleteCredential.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteCredential;

  /// No description provided for @deleteCredentialTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this credential?'**
  String get deleteCredentialTitle;

  /// No description provided for @deleteCredentialNotice.
  ///
  /// In en, this message translates to:
  /// **'You can submit another copy while the application is pending.'**
  String get deleteCredentialNotice;

  /// No description provided for @resubmitApplication.
  ///
  /// In en, this message translates to:
  /// **'Resubmit application'**
  String get resubmitApplication;

  /// No description provided for @confirmReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get confirmReason;

  /// No description provided for @unknownStatus.
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get unknownStatus;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @statusConsentStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusConsentStatusActive;

  /// No description provided for @statusConsentStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get statusConsentStatusWithdrawn;

  /// No description provided for @statusConsentStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusConsentStatusExpired;

  /// No description provided for @statusConsentAccessRead.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get statusConsentAccessRead;

  /// No description provided for @statusConsentAccessWrite.
  ///
  /// In en, this message translates to:
  /// **'Edit access'**
  String get statusConsentAccessWrite;

  /// No description provided for @statusDoctorVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get statusDoctorVerificationPending;

  /// No description provided for @statusDoctorVerificationApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusDoctorVerificationApproved;

  /// No description provided for @statusDoctorVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusDoctorVerificationRejected;

  /// No description provided for @statusClinicHospitalStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get statusClinicHospitalStatusPending;

  /// No description provided for @statusClinicHospitalStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statusClinicHospitalStatusVerified;

  /// No description provided for @statusClinicHospitalStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get statusClinicHospitalStatusSuspended;

  /// No description provided for @statusClinicHospitalStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusClinicHospitalStatusRejected;

  /// No description provided for @statusUserStatusPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get statusUserStatusPendingVerification;

  /// No description provided for @statusUserStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusUserStatusActive;

  /// No description provided for @statusUserStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get statusUserStatusSuspended;

  /// No description provided for @statusUserStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get statusUserStatusLocked;

  /// No description provided for @statusUserStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusUserStatusPending;

  /// No description provided for @statusUserStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get statusUserStatusBlocked;

  /// No description provided for @statusRecordVerificationUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Unconfirmed'**
  String get statusRecordVerificationUnconfirmed;

  /// No description provided for @statusRecordVerificationProvisional.
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get statusRecordVerificationProvisional;

  /// No description provided for @statusRecordVerificationDifferential.
  ///
  /// In en, this message translates to:
  /// **'Possible diagnosis'**
  String get statusRecordVerificationDifferential;

  /// No description provided for @statusRecordVerificationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusRecordVerificationConfirmed;

  /// No description provided for @statusRecordVerificationRefuted.
  ///
  /// In en, this message translates to:
  /// **'Ruled out'**
  String get statusRecordVerificationRefuted;

  /// No description provided for @statusRecordVerificationEnteredInError.
  ///
  /// In en, this message translates to:
  /// **'Entered in error'**
  String get statusRecordVerificationEnteredInError;

  /// No description provided for @statusAppointmentStatusProposed.
  ///
  /// In en, this message translates to:
  /// **'Proposed'**
  String get statusAppointmentStatusProposed;

  /// No description provided for @statusAppointmentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusAppointmentStatusPending;

  /// No description provided for @statusAppointmentStatusBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get statusAppointmentStatusBooked;

  /// No description provided for @statusAppointmentStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get statusAppointmentStatusArrived;

  /// No description provided for @statusAppointmentStatusFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusAppointmentStatusFulfilled;

  /// No description provided for @statusAppointmentStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusAppointmentStatusCancelled;

  /// No description provided for @statusAppointmentStatusNoshow.
  ///
  /// In en, this message translates to:
  /// **'Did not attend'**
  String get statusAppointmentStatusNoshow;

  /// No description provided for @statusAppointmentStatusEnteredInError.
  ///
  /// In en, this message translates to:
  /// **'Entered in error'**
  String get statusAppointmentStatusEnteredInError;

  /// No description provided for @statusSyncStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get statusSyncStatusPending;

  /// No description provided for @statusSyncStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get statusSyncStatusProcessing;

  /// No description provided for @statusSyncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get statusSyncStatusSynced;

  /// No description provided for @statusSyncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get statusSyncStatusFailed;

  /// No description provided for @otpPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Verification'**
  String get otpPageTitle;

  /// No description provided for @otpPageHeading.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-Digit Code'**
  String get otpPageHeading;

  /// No description provided for @otpVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify & Activate Account'**
  String get otpVerify;

  /// No description provided for @otpIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Please enter all 6 digits of the verification code.'**
  String get otpIncomplete;

  /// No description provided for @otpBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get otpBack;

  /// No description provided for @otpResend.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get otpResend;

  /// No description provided for @otpResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String otpResendCountdown(int seconds);

  /// No description provided for @wrongPortalMobile.
  ///
  /// In en, this message translates to:
  /// **'Use the organization portal at healthdastaan.com or the admin portal at admin.healthdastaan.com, as appropriate for your account.'**
  String get wrongPortalMobile;

  /// No description provided for @plannedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Planned – not available yet'**
  String get plannedUnavailable;

  /// No description provided for @assessmentNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get assessmentNotSaved;

  /// No description provided for @mentalHealthPersistence.
  ///
  /// In en, this message translates to:
  /// **'Saving mental health assessments'**
  String get mentalHealthPersistence;

  /// No description provided for @systemNotice.
  ///
  /// In en, this message translates to:
  /// **'System notice'**
  String get systemNotice;

  /// No description provided for @loadingContent.
  ///
  /// In en, this message translates to:
  /// **'Loading content'**
  String get loadingContent;

  /// No description provided for @switchToLightMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to light theme'**
  String get switchToLightMode;

  /// No description provided for @switchToDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark theme'**
  String get switchToDarkMode;

  /// No description provided for @openNavigationMenu.
  ///
  /// In en, this message translates to:
  /// **'Open navigation menu'**
  String get openNavigationMenu;

  /// No description provided for @assessmentPhq1.
  ///
  /// In en, this message translates to:
  /// **'Little interest or pleasure in doing things?'**
  String get assessmentPhq1;

  /// No description provided for @assessmentPhq2.
  ///
  /// In en, this message translates to:
  /// **'Feeling down, depressed, or hopeless?'**
  String get assessmentPhq2;

  /// No description provided for @assessmentPhq3.
  ///
  /// In en, this message translates to:
  /// **'Trouble falling or staying asleep, or sleeping too much?'**
  String get assessmentPhq3;

  /// No description provided for @assessmentPhq4.
  ///
  /// In en, this message translates to:
  /// **'Feeling tired or having little energy?'**
  String get assessmentPhq4;

  /// No description provided for @assessmentPhq5.
  ///
  /// In en, this message translates to:
  /// **'Poor appetite or overeating?'**
  String get assessmentPhq5;

  /// No description provided for @assessmentPhq6.
  ///
  /// In en, this message translates to:
  /// **'Feeling bad about yourself — or that you are a failure or have let yourself or your family down?'**
  String get assessmentPhq6;

  /// No description provided for @assessmentPhq7.
  ///
  /// In en, this message translates to:
  /// **'Trouble concentrating on things, such as reading the newspaper or watching television?'**
  String get assessmentPhq7;

  /// No description provided for @assessmentPhq8.
  ///
  /// In en, this message translates to:
  /// **'Moving or speaking so slowly that other people could have noticed? Or the opposite — being so fidgety or restless that you have been moving around a lot more than usual?'**
  String get assessmentPhq8;

  /// No description provided for @assessmentPhq9.
  ///
  /// In en, this message translates to:
  /// **'Thoughts that you would be better off dead, or of hurting yourself in some way?'**
  String get assessmentPhq9;

  /// No description provided for @assessmentGad1.
  ///
  /// In en, this message translates to:
  /// **'Feeling nervous, anxious, or on edge?'**
  String get assessmentGad1;

  /// No description provided for @assessmentGad2.
  ///
  /// In en, this message translates to:
  /// **'Not being able to stop or control worrying?'**
  String get assessmentGad2;

  /// No description provided for @assessmentGad3.
  ///
  /// In en, this message translates to:
  /// **'Worrying too much about different things?'**
  String get assessmentGad3;

  /// No description provided for @assessmentGad4.
  ///
  /// In en, this message translates to:
  /// **'Trouble relaxing?'**
  String get assessmentGad4;

  /// No description provided for @assessmentGad5.
  ///
  /// In en, this message translates to:
  /// **'Being so restless that it is hard to sit still?'**
  String get assessmentGad5;

  /// No description provided for @assessmentGad6.
  ///
  /// In en, this message translates to:
  /// **'Becoming easily annoyed or irritable?'**
  String get assessmentGad6;

  /// No description provided for @assessmentGad7.
  ///
  /// In en, this message translates to:
  /// **'Feeling afraid, as if something awful might happen?'**
  String get assessmentGad7;

  /// No description provided for @assessmentFrequency1.
  ///
  /// In en, this message translates to:
  /// **'Not at all (0)'**
  String get assessmentFrequency1;

  /// No description provided for @assessmentFrequency2.
  ///
  /// In en, this message translates to:
  /// **'Several days (1)'**
  String get assessmentFrequency2;

  /// No description provided for @assessmentFrequency3.
  ///
  /// In en, this message translates to:
  /// **'More than half the days (2)'**
  String get assessmentFrequency3;

  /// No description provided for @assessmentFrequency4.
  ///
  /// In en, this message translates to:
  /// **'Nearly every day (3)'**
  String get assessmentFrequency4;

  /// No description provided for @mentalCrisisLine.
  ///
  /// In en, this message translates to:
  /// **'24/7 Crisis Support Line'**
  String get mentalCrisisLine;

  /// No description provided for @mentalCrisisAdvice.
  ///
  /// In en, this message translates to:
  /// **'Need urgent support? Call Umang Helpline 0800-22444 or 1122.'**
  String get mentalCrisisAdvice;

  /// No description provided for @mentalScreeningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Affective Wellness & Clinical Screenings'**
  String get mentalScreeningsTitle;

  /// No description provided for @mentalScreeningsDescription.
  ///
  /// In en, this message translates to:
  /// **'Standardized clinical questionnaires (PHQ-9 & GAD-7) designed to track mood trends and support early intervention.'**
  String get mentalScreeningsDescription;

  /// No description provided for @mentalAssessmentTools.
  ///
  /// In en, this message translates to:
  /// **'Clinical Assessment Tools'**
  String get mentalAssessmentTools;

  /// No description provided for @mentalAssessmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Validated psychological evaluation surveys'**
  String get mentalAssessmentSubtitle;

  /// No description provided for @mentalPhqTitle.
  ///
  /// In en, this message translates to:
  /// **'PHQ-9 Depression Scale'**
  String get mentalPhqTitle;

  /// No description provided for @mentalGadTitle.
  ///
  /// In en, this message translates to:
  /// **'GAD-7 Anxiety Scale'**
  String get mentalGadTitle;

  /// No description provided for @mentalPhqDescription.
  ///
  /// In en, this message translates to:
  /// **'Evaluates interest, energy, sleep, and mood severity over the past 2 weeks.'**
  String get mentalPhqDescription;

  /// No description provided for @mentalGadDescription.
  ///
  /// In en, this message translates to:
  /// **'Measures nervousness, worry, restlessness, and anxiety over the past 2 weeks.'**
  String get mentalGadDescription;

  /// No description provided for @mentalPhqStart.
  ///
  /// In en, this message translates to:
  /// **'Start PHQ-9 Assessment'**
  String get mentalPhqStart;

  /// No description provided for @mentalGadStart.
  ///
  /// In en, this message translates to:
  /// **'Start GAD-7 Assessment'**
  String get mentalGadStart;

  /// No description provided for @mentalPhqAssessment.
  ///
  /// In en, this message translates to:
  /// **'PHQ-9 Assessment'**
  String get mentalPhqAssessment;

  /// No description provided for @mentalGadAssessment.
  ///
  /// In en, this message translates to:
  /// **'GAD-7 Assessment'**
  String get mentalGadAssessment;

  /// No description provided for @mentalFrequencyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Over the last 2 weeks, how often have you been bothered by:'**
  String get mentalFrequencyPrompt;

  /// No description provided for @mentalBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get mentalBack;

  /// No description provided for @mentalComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete Assessment'**
  String get mentalComplete;

  /// No description provided for @mentalContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get mentalContinue;

  /// No description provided for @mentalPhqResults.
  ///
  /// In en, this message translates to:
  /// **'PHQ-9 Screening Results'**
  String get mentalPhqResults;

  /// No description provided for @mentalGadResults.
  ///
  /// In en, this message translates to:
  /// **'GAD-7 Screening Results'**
  String get mentalGadResults;

  /// No description provided for @mentalClinicalClassification.
  ///
  /// In en, this message translates to:
  /// **'Clinical Classification:'**
  String get mentalClinicalClassification;

  /// No description provided for @mentalEducationalNote.
  ///
  /// In en, this message translates to:
  /// **'Note: This automated screening is an educational self-check and does not replace formal clinical diagnosis by a licensed psychiatrist or psychologist.'**
  String get mentalEducationalNote;

  /// No description provided for @mentalReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to Portal'**
  String get mentalReturn;

  /// No description provided for @mentalRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake Assessment'**
  String get mentalRetake;

  /// No description provided for @mentalTotalScore.
  ///
  /// In en, this message translates to:
  /// **'Total score: {score}'**
  String mentalTotalScore(int score);

  /// No description provided for @onboardingRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Health Record, Always With You'**
  String get onboardingRecordTitle;

  /// No description provided for @onboardingRecordDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep all your medical history, vitals, and diagnostic lab reports in one secure place.'**
  String get onboardingRecordDescription;

  /// No description provided for @onboardingRecordBadge.
  ///
  /// In en, this message translates to:
  /// **'UNIFIED PHR'**
  String get onboardingRecordBadge;

  /// No description provided for @onboardingConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Share With Consent'**
  String get onboardingConsentTitle;

  /// No description provided for @onboardingConsentDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose who can access your personal health record.'**
  String get onboardingConsentDescription;

  /// No description provided for @onboardingConsentBadge.
  ///
  /// In en, this message translates to:
  /// **'PRIVACY'**
  String get onboardingConsentBadge;

  /// No description provided for @onboardingMentalTitle.
  ///
  /// In en, this message translates to:
  /// **'Mental Health Support'**
  String get onboardingMentalTitle;

  /// No description provided for @onboardingMentalDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the available self-assessments. Saving results is planned.'**
  String get onboardingMentalDescription;

  /// No description provided for @onboardingMentalBadge.
  ///
  /// In en, this message translates to:
  /// **'MENTAL HEALTH'**
  String get onboardingMentalBadge;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingStart;

  /// No description provided for @splashInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing Secure Keystore...'**
  String get splashInitializing;

  /// No description provided for @splashChecking.
  ///
  /// In en, this message translates to:
  /// **'Verifying Encryption & Tokens...'**
  String get splashChecking;

  /// No description provided for @splashPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing Clinical Environment...'**
  String get splashPreparing;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal health record and mental health'**
  String get splashSubtitle;

  /// No description provided for @auditTitle.
  ///
  /// In en, this message translates to:
  /// **'Access Audit Trail'**
  String get auditTitle;

  /// No description provided for @auditAll.
  ///
  /// In en, this message translates to:
  /// **'All Activity'**
  String get auditAll;

  /// No description provided for @auditGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get auditGranted;

  /// No description provided for @auditDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get auditDenied;

  /// No description provided for @auditEmpty.
  ///
  /// In en, this message translates to:
  /// **'No access activity yet'**
  String get auditEmpty;

  /// No description provided for @auditEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Access activity will appear here when available.'**
  String get auditEmptyHint;

  /// No description provided for @auditConsentGranted.
  ///
  /// In en, this message translates to:
  /// **'Consent granted'**
  String get auditConsentGranted;

  /// No description provided for @auditConsentWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Consent withdrawn'**
  String get auditConsentWithdrawn;

  /// No description provided for @auditAccessChecked.
  ///
  /// In en, this message translates to:
  /// **'Access checked'**
  String get auditAccessChecked;

  /// No description provided for @auditRecordRead.
  ///
  /// In en, this message translates to:
  /// **'Health record accessed'**
  String get auditRecordRead;

  /// No description provided for @auditOther.
  ///
  /// In en, this message translates to:
  /// **'Access activity'**
  String get auditOther;

  /// No description provided for @auditPakistanTime.
  ///
  /// In en, this message translates to:
  /// **'{date} PKT'**
  String auditPakistanTime(String date);

  /// No description provided for @drawerEndSession.
  ///
  /// In en, this message translates to:
  /// **'End Session'**
  String get drawerEndSession;

  /// No description provided for @drawerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get drawerCancel;

  /// No description provided for @drawerSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get drawerSignOut;

  /// No description provided for @drawerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get drawerSignIn;

  /// No description provided for @drawerSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out? All cached encrypted session tokens will be purged.'**
  String get drawerSignOutConfirm;

  /// No description provided for @drawerGuest.
  ///
  /// In en, this message translates to:
  /// **'GUEST'**
  String get drawerGuest;

  /// No description provided for @drawerDualRole.
  ///
  /// In en, this message translates to:
  /// **'PATIENT & DOCTOR'**
  String get drawerDualRole;

  /// No description provided for @drawerPractitioner.
  ///
  /// In en, this message translates to:
  /// **'HEALTHCARE PRACTITIONER'**
  String get drawerPractitioner;

  /// No description provided for @drawerPatient.
  ///
  /// In en, this message translates to:
  /// **'PATIENT'**
  String get drawerPatient;

  /// No description provided for @drawerGuestSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in for full access'**
  String get drawerGuestSignIn;

  /// No description provided for @drawerConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent & Privacy'**
  String get drawerConsent;

  /// No description provided for @drawerReceivedConsent.
  ///
  /// In en, this message translates to:
  /// **'Received Patient Consents'**
  String get drawerReceivedConsent;

  /// No description provided for @drawerDoctorCredentials.
  ///
  /// In en, this message translates to:
  /// **'Doctor Credentials'**
  String get drawerDoctorCredentials;

  /// No description provided for @drawerPreferences.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES & SYSTEM'**
  String get drawerPreferences;

  /// No description provided for @mentalPhqLength.
  ///
  /// In en, this message translates to:
  /// **'9 Questions • 2 Mins'**
  String get mentalPhqLength;

  /// No description provided for @mentalGadLength.
  ///
  /// In en, this message translates to:
  /// **'7 Questions • 2 Mins'**
  String get mentalGadLength;

  /// No description provided for @unrecordedBloodType.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get unrecordedBloodType;

  /// No description provided for @healthOverview.
  ///
  /// In en, this message translates to:
  /// **'Health Overview'**
  String get healthOverview;

  /// No description provided for @bloodTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood Type'**
  String get bloodTypeLabel;

  /// No description provided for @activeIdentifiers.
  ///
  /// In en, this message translates to:
  /// **'Active Identifiers'**
  String get activeIdentifiers;

  /// No description provided for @recentVitalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vitals recorded yet'**
  String get recentVitalsEmpty;

  /// No description provided for @recentVitalsHint.
  ///
  /// In en, this message translates to:
  /// **'Log a vital sign to see it here.'**
  String get recentVitalsHint;

  /// No description provided for @homeMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get homeMorning;

  /// No description provided for @homeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get homeAfternoon;

  /// No description provided for @homeEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get homeEvening;

  /// No description provided for @homePatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get homePatient;

  /// No description provided for @homePatientProfile.
  ///
  /// In en, this message translates to:
  /// **'Patient Profile'**
  String get homePatientProfile;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your health summary & daily wellness portal'**
  String get homeSubtitle;

  /// No description provided for @homeConsentHint.
  ///
  /// In en, this message translates to:
  /// **'Inspect records authorized by patients for care coordination'**
  String get homeConsentHint;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeQuickActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Key healthcare services & record access'**
  String get homeQuickActionsHint;

  /// No description provided for @homeFindDoctors.
  ///
  /// In en, this message translates to:
  /// **'Find doctors'**
  String get homeFindDoctors;

  /// No description provided for @homeWellness.
  ///
  /// In en, this message translates to:
  /// **'Wellness portal'**
  String get homeWellness;

  /// No description provided for @homeRecords.
  ///
  /// In en, this message translates to:
  /// **'Health Records'**
  String get homeRecords;

  /// No description provided for @homeMyConsent.
  ///
  /// In en, this message translates to:
  /// **'My Consent'**
  String get homeMyConsent;

  /// No description provided for @homePrivacySharing.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Sharing'**
  String get homePrivacySharing;

  /// No description provided for @homeRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get homeRecentActivity;

  /// No description provided for @homeLatestVitals.
  ///
  /// In en, this message translates to:
  /// **'Latest physiological readings'**
  String get homeLatestVitals;

  /// No description provided for @bookFhirTitle.
  ///
  /// In en, this message translates to:
  /// **'FHIR R4 Bundle Export'**
  String get bookFhirTitle;

  /// No description provided for @bookClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bookClose;

  /// No description provided for @bookAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add Clinical Record'**
  String get bookAddRecord;

  /// No description provided for @bookVitalExamples.
  ///
  /// In en, this message translates to:
  /// **'Heart rate, Blood Pressure, SpO2, Temperature, Glucose'**
  String get bookVitalExamples;

  /// No description provided for @bookUploadReport.
  ///
  /// In en, this message translates to:
  /// **'Upload Medical Report'**
  String get bookUploadReport;

  /// No description provided for @bookUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Upload lab test PDF, JPEG scan, or clinical report attachment'**
  String get bookUploadHint;

  /// No description provided for @bookRecordDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Record Diagnosis / Condition'**
  String get bookRecordDiagnosis;

  /// No description provided for @bookDiagnosisHint.
  ///
  /// In en, this message translates to:
  /// **'View or add diagnostic conditions and clinical status'**
  String get bookDiagnosisHint;

  /// No description provided for @bookEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts (ICE)'**
  String get bookEmergencyContacts;

  /// No description provided for @bookFhirAction.
  ///
  /// In en, this message translates to:
  /// **'Export FHIR R4 Bundle'**
  String get bookFhirAction;

  /// No description provided for @bookProfileDetails.
  ///
  /// In en, this message translates to:
  /// **'Patient Profile & Identifiers'**
  String get bookProfileDetails;

  /// No description provided for @bookOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get bookOverview;

  /// No description provided for @bookDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Diagnoses'**
  String get bookDiagnoses;

  /// No description provided for @bookReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get bookReports;

  /// No description provided for @bookFullList.
  ///
  /// In en, this message translates to:
  /// **'Full List'**
  String get bookFullList;

  /// No description provided for @bookEmptyConditions.
  ///
  /// In en, this message translates to:
  /// **'No active conditions or diagnoses recorded.'**
  String get bookEmptyConditions;

  /// No description provided for @bookFullLibrary.
  ///
  /// In en, this message translates to:
  /// **'Full Library'**
  String get bookFullLibrary;

  /// No description provided for @bookEmptyDocuments.
  ///
  /// In en, this message translates to:
  /// **'No clinical documents uploaded yet.'**
  String get bookEmptyDocuments;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String homeGreeting(String greeting, String name);

  /// No description provided for @homeIdentifierCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Registered'**
  String homeIdentifierCount(int count);

  /// No description provided for @bookBloodAndIds.
  ///
  /// In en, this message translates to:
  /// **'Blood type: {bloodType} • Identifiers: {count}'**
  String bookBloodAndIds(String bloodType, int count);

  /// No description provided for @mobileResetAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Account Password'**
  String get mobileResetAccountPassword;

  /// No description provided for @mobileEmailPhoneOrCnic.
  ///
  /// In en, this message translates to:
  /// **'Email, phone or CNIC'**
  String get mobileEmailPhoneOrCnic;

  /// No description provided for @mobileSendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get mobileSendVerificationCode;

  /// No description provided for @mobileBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get mobileBackToLogin;

  /// No description provided for @mobileAccountRestricted.
  ///
  /// In en, this message translates to:
  /// **'Account Restricted'**
  String get mobileAccountRestricted;

  /// No description provided for @mobileDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get mobileDismiss;

  /// No description provided for @mobileContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get mobileContactSupport;

  /// No description provided for @mobileWebPortalAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Web Portal Access Required'**
  String get mobileWebPortalAccessRequired;

  /// No description provided for @mobileUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get mobileUnderstood;

  /// No description provided for @mobileVerifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get mobileVerifyOtp;

  /// No description provided for @mobilePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get mobilePassword;

  /// No description provided for @mobileSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get mobileSignIn;

  /// No description provided for @mobilePractitionerRegistration.
  ///
  /// In en, this message translates to:
  /// **'Doctor registration'**
  String get mobilePractitionerRegistration;

  /// No description provided for @mobileLicense.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get mobileLicense;

  /// No description provided for @mobileProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get mobileProfile;

  /// No description provided for @mobileSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get mobileSecurity;

  /// No description provided for @mobileCouncilRegistrationNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Council Registration Number *'**
  String get mobileCouncilRegistrationNumberRequired;

  /// No description provided for @mobilePractitionerSpecialtyRequired.
  ///
  /// In en, this message translates to:
  /// **'Doctor specialty *'**
  String get mobilePractitionerSpecialtyRequired;

  /// No description provided for @mobileAuthority.
  ///
  /// In en, this message translates to:
  /// **'Authority'**
  String get mobileAuthority;

  /// No description provided for @mobileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get mobileCountry;

  /// No description provided for @mobileNextPractitionerProfile.
  ///
  /// In en, this message translates to:
  /// **'Continue to Doctor profile'**
  String get mobileNextPractitionerProfile;

  /// No description provided for @mobileFirstNameRequired.
  ///
  /// In en, this message translates to:
  /// **'First Name *'**
  String get mobileFirstNameRequired;

  /// No description provided for @mobileLastNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Last Name *'**
  String get mobileLastNameRequired;

  /// No description provided for @mobileQualificationsOptional.
  ///
  /// In en, this message translates to:
  /// **'Qualifications (Optional)'**
  String get mobileQualificationsOptional;

  /// No description provided for @mobileEGMbbsFcpsCardiology.
  ///
  /// In en, this message translates to:
  /// **'e.g. MBBS, FCPS Cardiology'**
  String get mobileEGMbbsFcpsCardiology;

  /// No description provided for @mobileClinicalBioOptional.
  ///
  /// In en, this message translates to:
  /// **'Clinical Bio (Optional)'**
  String get mobileClinicalBioOptional;

  /// No description provided for @mobileBriefSummaryOfClinicalExpertise.
  ///
  /// In en, this message translates to:
  /// **'Brief summary of clinical expertise'**
  String get mobileBriefSummaryOfClinicalExpertise;

  /// No description provided for @mobileBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get mobileBack;

  /// No description provided for @mobileNextAccountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Next: Account Security'**
  String get mobileNextAccountSecurity;

  /// No description provided for @mobileMobilePhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile Phone'**
  String get mobileMobilePhone;

  /// No description provided for @mobileEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get mobileEmailAddress;

  /// No description provided for @mobilePasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password *'**
  String get mobilePasswordRequired;

  /// No description provided for @mobileEnterPasswordForYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Enter password for your account'**
  String get mobileEnterPasswordForYourAccount;

  /// No description provided for @mobileConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password *'**
  String get mobileConfirmPasswordRequired;

  /// No description provided for @mobileSubmitDoctorCredentialing.
  ///
  /// In en, this message translates to:
  /// **'Submit Doctor Credentialing'**
  String get mobileSubmitDoctorCredentialing;

  /// No description provided for @mobilePatientRegistration.
  ///
  /// In en, this message translates to:
  /// **'Patient Registration'**
  String get mobilePatientRegistration;

  /// No description provided for @mobilePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get mobilePersonal;

  /// No description provided for @mobileContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get mobileContact;

  /// No description provided for @mobileDateOfBirthRequired.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth *'**
  String get mobileDateOfBirthRequired;

  /// No description provided for @mobileGenderRequired.
  ///
  /// In en, this message translates to:
  /// **'Gender *'**
  String get mobileGenderRequired;

  /// No description provided for @mobileNextContactIdentity.
  ///
  /// In en, this message translates to:
  /// **'Next: Contact & Identity'**
  String get mobileNextContactIdentity;

  /// No description provided for @mobileNationalityRequired.
  ///
  /// In en, this message translates to:
  /// **'Nationality *'**
  String get mobileNationalityRequired;

  /// No description provided for @mobileMobilePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Phone Number'**
  String get mobileMobilePhoneNumber;

  /// No description provided for @mobileNextSecurityTerms.
  ///
  /// In en, this message translates to:
  /// **'Next: Security & Terms'**
  String get mobileNextSecurityTerms;

  /// No description provided for @mobileEnterAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter account password'**
  String get mobileEnterAccountPassword;

  /// No description provided for @mobileCreatePatientAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Patient Account'**
  String get mobileCreatePatientAccount;

  /// No description provided for @mobileNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get mobileNewPassword;

  /// No description provided for @mobileNewPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'New Password *'**
  String get mobileNewPasswordRequired;

  /// No description provided for @mobileUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get mobileUpdatePassword;

  /// No description provided for @mobileRevokingThisConsentPolicyWillImmediatelyTerminatePractitionerAccessAndTriggerThePurgeOfVectorEmbeddingsTiedToThisConsent.
  ///
  /// In en, this message translates to:
  /// **'Revoking this consent policy will immediately terminate practitioner access and trigger the purge of vector embeddings tied to this consent.'**
  String
  get mobileRevokingThisConsentPolicyWillImmediatelyTerminatePractitionerAccessAndTriggerThePurgeOfVectorEmbeddingsTiedToThisConsent;

  /// No description provided for @mobileReasonForWithdrawalOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason for Withdrawal (Optional)'**
  String get mobileReasonForWithdrawalOptional;

  /// No description provided for @mobileEGConsultationCompleted.
  ///
  /// In en, this message translates to:
  /// **'e.g. Consultation completed'**
  String get mobileEGConsultationCompleted;

  /// No description provided for @mobileKeepActive.
  ///
  /// In en, this message translates to:
  /// **'Keep Active'**
  String get mobileKeepActive;

  /// No description provided for @mobileConfirmWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Confirm Withdrawal'**
  String get mobileConfirmWithdrawal;

  /// No description provided for @mobileConsentPolicyDetail.
  ///
  /// In en, this message translates to:
  /// **'Consent Policy Detail'**
  String get mobileConsentPolicyDetail;

  /// No description provided for @mobileClinicalDataScope.
  ///
  /// In en, this message translates to:
  /// **'Clinical Data Scope'**
  String get mobileClinicalDataScope;

  /// No description provided for @mobileMedicalPurpose.
  ///
  /// In en, this message translates to:
  /// **'Medical Purpose'**
  String get mobileMedicalPurpose;

  /// No description provided for @mobilePeriodStart.
  ///
  /// In en, this message translates to:
  /// **'Period Start'**
  String get mobilePeriodStart;

  /// No description provided for @mobilePeriodEnd.
  ///
  /// In en, this message translates to:
  /// **'Period End'**
  String get mobilePeriodEnd;

  /// No description provided for @mobileGrantedAt.
  ///
  /// In en, this message translates to:
  /// **'Granted At'**
  String get mobileGrantedAt;

  /// No description provided for @mobileBackToConsentsList.
  ///
  /// In en, this message translates to:
  /// **'Back to Consents List'**
  String get mobileBackToConsentsList;

  /// No description provided for @mobileEnterOrganizationId.
  ///
  /// In en, this message translates to:
  /// **'Enter Organization ID'**
  String get mobileEnterOrganizationId;

  /// No description provided for @mobileVerifiedOrganizationUuid.
  ///
  /// In en, this message translates to:
  /// **'Verified Organization UUID'**
  String get mobileVerifiedOrganizationUuid;

  /// No description provided for @mobileCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mobileCancel;

  /// No description provided for @mobileSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get mobileSelect;

  /// No description provided for @mobileSearchByDoctorNameOrSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Search by Doctor name or specialty...'**
  String get mobileSearchByDoctorNameOrSpecialty;

  /// No description provided for @mobileGrantNewAccessConsent.
  ///
  /// In en, this message translates to:
  /// **'Grant New Access Consent'**
  String get mobileGrantNewAccessConsent;

  /// No description provided for @mobileAccessType.
  ///
  /// In en, this message translates to:
  /// **'Access Type'**
  String get mobileAccessType;

  /// No description provided for @mobileAuthorizedPurpose.
  ///
  /// In en, this message translates to:
  /// **'Authorized Purpose'**
  String get mobileAuthorizedPurpose;

  /// No description provided for @mobileConsentExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Consent Expiry Date'**
  String get mobileConsentExpiryDate;

  /// No description provided for @mobileConsentAuthorizationNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Consent Authorization Notes (Optional)'**
  String get mobileConsentAuthorizationNotesOptional;

  /// No description provided for @mobileEGConsentGrantedForOngoingCardiologyConsultation.
  ///
  /// In en, this message translates to:
  /// **'e.g. Consent granted for ongoing cardiology consultation.'**
  String get mobileEGConsentGrantedForOngoingCardiologyConsultation;

  /// No description provided for @mobileAuthorizeGrantConsent.
  ///
  /// In en, this message translates to:
  /// **'Authorize & Grant Consent'**
  String get mobileAuthorizeGrantConsent;

  /// No description provided for @mobileConsentPrivacyGovernance.
  ///
  /// In en, this message translates to:
  /// **'Consent & Privacy Governance'**
  String get mobileConsentPrivacyGovernance;

  /// No description provided for @mobileViewAccessAuditLog.
  ///
  /// In en, this message translates to:
  /// **'View Access Audit Log'**
  String get mobileViewAccessAuditLog;

  /// No description provided for @mobileGrantNewAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant New Access'**
  String get mobileGrantNewAccess;

  /// No description provided for @mobileAllConsents.
  ///
  /// In en, this message translates to:
  /// **'All Consents'**
  String get mobileAllConsents;

  /// No description provided for @mobileActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get mobileActive;

  /// No description provided for @mobileWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get mobileWithdrawn;

  /// No description provided for @mobileExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get mobileExpired;

  /// No description provided for @mobileRevokeAccess.
  ///
  /// In en, this message translates to:
  /// **'Revoke Access'**
  String get mobileRevokeAccess;

  /// No description provided for @mobileEGCareCompleted.
  ///
  /// In en, this message translates to:
  /// **'e.g. Care completed'**
  String get mobileEGCareCompleted;

  /// No description provided for @mobileReceivedPatientConsents.
  ///
  /// In en, this message translates to:
  /// **'Received Patient Consents'**
  String get mobileReceivedPatientConsents;

  /// No description provided for @mobileSharedPatients.
  ///
  /// In en, this message translates to:
  /// **'Shared Patients'**
  String get mobileSharedPatients;

  /// No description provided for @mobileActiveConsents.
  ///
  /// In en, this message translates to:
  /// **'Active Consents'**
  String get mobileActiveConsents;

  /// No description provided for @mobileAllReceived.
  ///
  /// In en, this message translates to:
  /// **'All Received'**
  String get mobileAllReceived;

  /// No description provided for @mobileNoReceivedConsentsFound.
  ///
  /// In en, this message translates to:
  /// **'No Received Consents Found'**
  String get mobileNoReceivedConsentsFound;

  /// No description provided for @mobilePatientsWhoAuthorizeDataAccessWillAppearHereInYourCarePortal.
  ///
  /// In en, this message translates to:
  /// **'Patients who authorize data access will appear here in your care portal.'**
  String get mobilePatientsWhoAuthorizeDataAccessWillAppearHereInYourCarePortal;

  /// No description provided for @mobileNoSharedPatients.
  ///
  /// In en, this message translates to:
  /// **'No Shared Patients'**
  String get mobileNoSharedPatients;

  /// No description provided for @mobilePatientsWhoGrantYouActiveClinicalConsentWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Patients who grant you active clinical consent will appear here.'**
  String get mobilePatientsWhoGrantYouActiveClinicalConsentWillAppearHere;

  /// No description provided for @mobileNoConsentedRecords.
  ///
  /// In en, this message translates to:
  /// **'No Consented Records'**
  String get mobileNoConsentedRecords;

  /// No description provided for @mobileNoClinicalRecordsAreAvailableWithinTheConsentedDataTypes.
  ///
  /// In en, this message translates to:
  /// **'No clinical records are available within the consented data types.'**
  String get mobileNoClinicalRecordsAreAvailableWithinTheConsentedDataTypes;

  /// No description provided for @mobileSearchVerifiedDoctorsByNameOrSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Search verified doctors by name or specialty...'**
  String get mobileSearchVerifiedDoctorsByNameOrSpecialty;

  /// No description provided for @mobileNoVerifiedDoctorsFound.
  ///
  /// In en, this message translates to:
  /// **'No Verified Doctors Found'**
  String get mobileNoVerifiedDoctorsFound;

  /// No description provided for @mobileApprovedPractitionersWillAppearHereOnceVerified.
  ///
  /// In en, this message translates to:
  /// **'Approved practitioners will appear here once verified.'**
  String get mobileApprovedPractitionersWillAppearHereOnceVerified;

  /// No description provided for @mobileGrantConsent.
  ///
  /// In en, this message translates to:
  /// **'Grant Consent'**
  String get mobileGrantConsent;

  /// No description provided for @mobileAreYouSureYouWantToEndYourCurrentSessionAllEncryptedTokensWillBeClearedFromThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to end your current session? All encrypted tokens will be cleared from this device.'**
  String
  get mobileAreYouSureYouWantToEndYourCurrentSessionAllEncryptedTokensWillBeClearedFromThisDevice;

  /// No description provided for @mobileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get mobileSignOut;

  /// No description provided for @mobilePatientDemographicsCnic.
  ///
  /// In en, this message translates to:
  /// **'Patient Demographics & CNIC'**
  String get mobilePatientDemographicsCnic;

  /// No description provided for @mobileManageFullNameBloodTypeAndPakistaniCnicCredentials.
  ///
  /// In en, this message translates to:
  /// **'Manage full name, blood type, and Pakistani CNIC credentials'**
  String get mobileManageFullNameBloodTypeAndPakistaniCnicCredentials;

  /// No description provided for @mobileManageDataSharingConsentsGivenToDoctorsAndInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Manage data sharing consents given to doctors and institutions'**
  String get mobileManageDataSharingConsentsGivenToDoctorsAndInstitutions;

  /// No description provided for @mobileInspectForensicTransparencyLogOfWhoAccessedYourRecords.
  ///
  /// In en, this message translates to:
  /// **'Inspect forensic transparency log of who accessed your records'**
  String get mobileInspectForensicTransparencyLogOfWhoAccessedYourRecords;

  /// No description provided for @mobileManageEmergencyContactsIncludedInYourFhirProfile.
  ///
  /// In en, this message translates to:
  /// **'Manage emergency contacts included in your FHIR profile'**
  String get mobileManageEmergencyContactsIncludedInYourFhirProfile;

  /// No description provided for @mobileEndClinicalSessionSignOut.
  ///
  /// In en, this message translates to:
  /// **'End Clinical Session (Sign Out)'**
  String get mobileEndClinicalSessionSignOut;

  /// No description provided for @mobileRecordAllergyIntolerance.
  ///
  /// In en, this message translates to:
  /// **'Record Allergy / Intolerance'**
  String get mobileRecordAllergyIntolerance;

  /// No description provided for @mobileSubstanceEGPenicillin.
  ///
  /// In en, this message translates to:
  /// **'Substance (e.g. Penicillin)'**
  String get mobileSubstanceEGPenicillin;

  /// No description provided for @mobileSnomedCode.
  ///
  /// In en, this message translates to:
  /// **'SNOMED / Code'**
  String get mobileSnomedCode;

  /// No description provided for @mobileCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get mobileCategory;

  /// No description provided for @mobileType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get mobileType;

  /// No description provided for @mobileCriticality.
  ///
  /// In en, this message translates to:
  /// **'Criticality'**
  String get mobileCriticality;

  /// No description provided for @mobileSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get mobileSeverity;

  /// No description provided for @mobileReactionOptional.
  ///
  /// In en, this message translates to:
  /// **'Reaction (optional)'**
  String get mobileReactionOptional;

  /// No description provided for @mobileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get mobileSave;

  /// No description provided for @mobileAllergiesIntolerances.
  ///
  /// In en, this message translates to:
  /// **'Allergies & Intolerances'**
  String get mobileAllergiesIntolerances;

  /// No description provided for @mobileAddAllergy.
  ///
  /// In en, this message translates to:
  /// **'Add Allergy'**
  String get mobileAddAllergy;

  /// No description provided for @mobileNoKnownAllergies.
  ///
  /// In en, this message translates to:
  /// **'No Known Allergies'**
  String get mobileNoKnownAllergies;

  /// No description provided for @mobileNoActiveClinicalAllergiesOrDrugIntolerancesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No active clinical allergies or drug intolerances recorded.'**
  String get mobileNoActiveClinicalAllergiesOrDrugIntolerancesRecorded;

  /// No description provided for @mobileConditionsDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Conditions & Diagnoses'**
  String get mobileConditionsDiagnoses;

  /// No description provided for @mobileConditionNameDiagnosisRequired.
  ///
  /// In en, this message translates to:
  /// **'Condition Name / Diagnosis *'**
  String get mobileConditionNameDiagnosisRequired;

  /// No description provided for @mobileEGType2DiabetesMellitusEssentialHypertension.
  ///
  /// In en, this message translates to:
  /// **'e.g. Type 2 Diabetes Mellitus, Essential Hypertension'**
  String get mobileEGType2DiabetesMellitusEssentialHypertension;

  /// No description provided for @mobileSnomedCtIcdCode.
  ///
  /// In en, this message translates to:
  /// **'SNOMED CT / ICD Code'**
  String get mobileSnomedCtIcdCode;

  /// No description provided for @mobileSaveDiagnosisCondition.
  ///
  /// In en, this message translates to:
  /// **'Save Diagnosis Condition'**
  String get mobileSaveDiagnosisCondition;

  /// No description provided for @mobileNoDiagnosesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No Diagnoses Recorded'**
  String get mobileNoDiagnosesRecorded;

  /// No description provided for @mobileNoActiveClinicalConditionsRecordedInYourHealthRecord.
  ///
  /// In en, this message translates to:
  /// **'No active clinical conditions recorded in your health record.'**
  String get mobileNoActiveClinicalConditionsRecordedInYourHealthRecord;

  /// No description provided for @mobileAddDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Add Diagnosis'**
  String get mobileAddDiagnosis;

  /// No description provided for @mobileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get mobileFullName;

  /// No description provided for @mobileRelationshipEGSpouseParent.
  ///
  /// In en, this message translates to:
  /// **'Relationship (e.g. spouse, parent)'**
  String get mobileRelationshipEGSpouseParent;

  /// No description provided for @mobilePhone923001234567.
  ///
  /// In en, this message translates to:
  /// **'Phone (+923001234567)'**
  String get mobilePhone923001234567;

  /// No description provided for @mobileRemoveEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Remove Emergency Contact'**
  String get mobileRemoveEmergencyContact;

  /// No description provided for @mobileRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get mobileRemove;

  /// No description provided for @mobileAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get mobileAddContact;

  /// No description provided for @mobileNoEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'No Emergency Contacts'**
  String get mobileNoEmergencyContacts;

  /// No description provided for @mobileAddATrustedFamilyMemberOrEmergencyContactForYourIceFhirProfile.
  ///
  /// In en, this message translates to:
  /// **'Add a trusted family member or emergency contact for your ICE & FHIR profile.'**
  String
  get mobileAddATrustedFamilyMemberOrEmergencyContactForYourIceFhirProfile;

  /// No description provided for @mobileEditContact.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get mobileEditContact;

  /// No description provided for @mobileRemoveContact.
  ///
  /// In en, this message translates to:
  /// **'Remove contact'**
  String get mobileRemoveContact;

  /// No description provided for @mobileMedicalDocumentsReports.
  ///
  /// In en, this message translates to:
  /// **'Medical Documents & Reports'**
  String get mobileMedicalDocumentsReports;

  /// No description provided for @mobileNoDocumentsUploaded.
  ///
  /// In en, this message translates to:
  /// **'No Documents Uploaded'**
  String get mobileNoDocumentsUploaded;

  /// No description provided for @mobileUploadLabTestPdfsJpegScansOrDischargeSummaries.
  ///
  /// In en, this message translates to:
  /// **'Upload lab test PDFs, JPEG scans, or discharge summaries.'**
  String get mobileUploadLabTestPdfsJpegScansOrDischargeSummaries;

  /// No description provided for @mobileUploadReport.
  ///
  /// In en, this message translates to:
  /// **'Upload Report'**
  String get mobileUploadReport;

  /// No description provided for @mobileDocumentTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Document Type *'**
  String get mobileDocumentTypeRequired;

  /// No description provided for @mobileDescriptionNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Description / Notes (Optional)'**
  String get mobileDescriptionNotesOptional;

  /// No description provided for @mobileEGCompleteBloodCountCbcFromDiagnosticLab.
  ///
  /// In en, this message translates to:
  /// **'e.g. Complete Blood Count (CBC) from Diagnostic Lab'**
  String get mobileEGCompleteBloodCountCbcFromDiagnosticLab;

  /// No description provided for @mobileUploadDocumentToCloudStorage.
  ///
  /// In en, this message translates to:
  /// **'Upload Document to Cloud Storage'**
  String get mobileUploadDocumentToCloudStorage;

  /// No description provided for @mobileLogSelfReportedMedication.
  ///
  /// In en, this message translates to:
  /// **'Log Self-Reported Medication'**
  String get mobileLogSelfReportedMedication;

  /// No description provided for @mobileMedicationNameEGMetformin500mg.
  ///
  /// In en, this message translates to:
  /// **'Medication Name (e.g. Metformin 500mg)'**
  String get mobileMedicationNameEGMetformin500mg;

  /// No description provided for @mobileRxnormMedicationCode.
  ///
  /// In en, this message translates to:
  /// **'RxNorm / Medication Code'**
  String get mobileRxnormMedicationCode;

  /// No description provided for @mobileDosageScheduleOptional.
  ///
  /// In en, this message translates to:
  /// **'Dosage / Schedule (optional)'**
  String get mobileDosageScheduleOptional;

  /// No description provided for @mobileMyMedications.
  ///
  /// In en, this message translates to:
  /// **'My Medications'**
  String get mobileMyMedications;

  /// No description provided for @mobileLogMedication.
  ///
  /// In en, this message translates to:
  /// **'Log Medication'**
  String get mobileLogMedication;

  /// No description provided for @mobileNoActiveMedications.
  ///
  /// In en, this message translates to:
  /// **'No Active Medications'**
  String get mobileNoActiveMedications;

  /// No description provided for @mobileYourPrescribedMedicationRequestsWillBeDisplayedHere.
  ///
  /// In en, this message translates to:
  /// **'Your prescribed medication requests will be displayed here.'**
  String get mobileYourPrescribedMedicationRequestsWillBeDisplayedHere;

  /// No description provided for @mobileSystolicRequired.
  ///
  /// In en, this message translates to:
  /// **'Systolic *'**
  String get mobileSystolicRequired;

  /// No description provided for @mobileDiastolicRequired.
  ///
  /// In en, this message translates to:
  /// **'Diastolic *'**
  String get mobileDiastolicRequired;

  /// No description provided for @mobileMeasurementValueRequired.
  ///
  /// In en, this message translates to:
  /// **'Measurement Value *'**
  String get mobileMeasurementValueRequired;

  /// No description provided for @mobileSaveVitalReading.
  ///
  /// In en, this message translates to:
  /// **'Save Vital Reading'**
  String get mobileSaveVitalReading;

  /// No description provided for @mobileVitalsLabFindings.
  ///
  /// In en, this message translates to:
  /// **'Vitals & Lab Findings'**
  String get mobileVitalsLabFindings;

  /// No description provided for @mobileAllObservations.
  ///
  /// In en, this message translates to:
  /// **'All Observations'**
  String get mobileAllObservations;

  /// No description provided for @mobileVitalSigns.
  ///
  /// In en, this message translates to:
  /// **'Vital Signs'**
  String get mobileVitalSigns;

  /// No description provided for @mobileLabFindings.
  ///
  /// In en, this message translates to:
  /// **'Lab Findings'**
  String get mobileLabFindings;

  /// No description provided for @mobileNoObservationsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No Observations Recorded'**
  String get mobileNoObservationsRecorded;

  /// No description provided for @mobileLogYourFirstHeartRateBloodPressureOrLabFinding.
  ///
  /// In en, this message translates to:
  /// **'Log your first heart rate, blood pressure, or lab finding.'**
  String get mobileLogYourFirstHeartRateBloodPressureOrLabFinding;

  /// No description provided for @mobileLogVitalReading.
  ///
  /// In en, this message translates to:
  /// **'Log Vital Reading'**
  String get mobileLogVitalReading;

  /// No description provided for @mobileLogVital.
  ///
  /// In en, this message translates to:
  /// **'Log Vital'**
  String get mobileLogVital;

  /// No description provided for @mobilePatientDemographics.
  ///
  /// In en, this message translates to:
  /// **'Patient Demographics'**
  String get mobilePatientDemographics;

  /// No description provided for @mobileFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get mobileFirstName;

  /// No description provided for @mobileLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get mobileLastName;

  /// No description provided for @mobileMobileNumberIsTiedToYourAccountLoginAndCannotBeAlteredFromDemographicRecords.
  ///
  /// In en, this message translates to:
  /// **'Mobile number is tied to your account login and cannot be altered from demographic records.'**
  String
  get mobileMobileNumberIsTiedToYourAccountLoginAndCannotBeAlteredFromDemographicRecords;

  /// No description provided for @mobileGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get mobileGender;

  /// No description provided for @mobileCnicVerified.
  ///
  /// In en, this message translates to:
  /// **'CNIC Verified'**
  String get mobileCnicVerified;

  /// No description provided for @mobileSaveProfileChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Profile Changes'**
  String get mobileSaveProfileChanges;

  /// No description provided for @mobileIfThisAccountCanBeRecoveredAVerificationCodeWillArriveThroughItsVerifiedContact.
  ///
  /// In en, this message translates to:
  /// **'If this account can be recovered, a verification code will arrive through its verified contact.'**
  String
  get mobileIfThisAccountCanBeRecoveredAVerificationCodeWillArriveThroughItsVerifiedContact;

  /// No description provided for @mobileForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get mobileForgotPassword;

  /// No description provided for @mobileEnterYourRegisteredEmailAddressOrMobileNumberWeWillSendYouA6DigitVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address or mobile number. We will send you a 6-digit verification code.'**
  String
  get mobileEnterYourRegisteredEmailAddressOrMobileNumberWeWillSendYouA6DigitVerificationCode;

  /// No description provided for @mobilePleaseContactSupportAtSupportHealthdastaanCom.
  ///
  /// In en, this message translates to:
  /// **'Please contact support at support@healthdastaan.com'**
  String get mobilePleaseContactSupportAtSupportHealthdastaanCom;

  /// No description provided for @mobileAuthenticationVerifiedWelcomeToHealthdastaan.
  ///
  /// In en, this message translates to:
  /// **'Authentication verified. Welcome to HealthDastaan!'**
  String get mobileAuthenticationVerifiedWelcomeToHealthdastaan;

  /// No description provided for @mobileClinicalAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Clinical Authentication'**
  String get mobileClinicalAuthentication;

  /// No description provided for @mobileSecureAccessForPatientsAndHealthcarePractitioners.
  ///
  /// In en, this message translates to:
  /// **'Secure access for patients and doctors.'**
  String get mobileSecureAccessForPatientsAndHealthcarePractitioners;

  /// No description provided for @mobileForgotPasswordQuestion.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get mobileForgotPasswordQuestion;

  /// No description provided for @mobile5ConsecutiveFailedAttemptsLockAccountFor15Minutes.
  ///
  /// In en, this message translates to:
  /// **'5 consecutive failed attempts lock account for 15 minutes.'**
  String get mobile5ConsecutiveFailedAttemptsLockAccountFor15Minutes;

  /// No description provided for @mobileRegisterAsPatient.
  ///
  /// In en, this message translates to:
  /// **'Register as Patient'**
  String get mobileRegisterAsPatient;

  /// No description provided for @mobileRegisterAsDoctor.
  ///
  /// In en, this message translates to:
  /// **'Register as Doctor'**
  String get mobileRegisterAsDoctor;

  /// No description provided for @mobileMedicalLicenseSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Medical License & Specialty'**
  String get mobileMedicalLicenseSpecialty;

  /// No description provided for @mobilePakistan.
  ///
  /// In en, this message translates to:
  /// **'Pakistan'**
  String get mobilePakistan;

  /// No description provided for @mobileUae.
  ///
  /// In en, this message translates to:
  /// **'UAE'**
  String get mobileUae;

  /// No description provided for @mobileSaudiArabia.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get mobileSaudiArabia;

  /// No description provided for @mobileUk.
  ///
  /// In en, this message translates to:
  /// **'UK'**
  String get mobileUk;

  /// No description provided for @mobileUsa.
  ///
  /// In en, this message translates to:
  /// **'USA'**
  String get mobileUsa;

  /// No description provided for @mobilePersonalProfileQualifications.
  ///
  /// In en, this message translates to:
  /// **'Personal Profile & Qualifications'**
  String get mobilePersonalProfileQualifications;

  /// No description provided for @mobileSecurityCredentialsTerms.
  ///
  /// In en, this message translates to:
  /// **'Security Credentials & Terms'**
  String get mobileSecurityCredentialsTerms;

  /// No description provided for @mobileICertifyThatMyMedicalRegistrationCredentialsAreActiveAndAccurateUnderPmdcRegulations.
  ///
  /// In en, this message translates to:
  /// **'I certify that my medical registration credentials are active and accurate under PMDC regulations.'**
  String
  get mobileICertifyThatMyMedicalRegistrationCredentialsAreActiveAndAccurateUnderPmdcRegulations;

  /// No description provided for @mobilePersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get mobilePersonalDetails;

  /// No description provided for @mobileMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get mobileMale;

  /// No description provided for @mobileFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get mobileFemale;

  /// No description provided for @mobileOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get mobileOther;

  /// No description provided for @mobileContactNationalIdentity.
  ///
  /// In en, this message translates to:
  /// **'Contact & National Identity'**
  String get mobileContactNationalIdentity;

  /// No description provided for @mobileIfYouAlreadyHaveAHealthdastaanAccountEnterYourRegisteredEmailPhoneHere.
  ///
  /// In en, this message translates to:
  /// **'If you already have a HealthDastaan account, enter your registered Email/Phone here.'**
  String
  get mobileIfYouAlreadyHaveAHealthdastaanAccountEnterYourRegisteredEmailPhoneHere;

  /// No description provided for @mobilePakistanPk.
  ///
  /// In en, this message translates to:
  /// **'Pakistan (PK)'**
  String get mobilePakistanPk;

  /// No description provided for @mobileUnitedArabEmiratesAe.
  ///
  /// In en, this message translates to:
  /// **'United Arab Emirates (AE)'**
  String get mobileUnitedArabEmiratesAe;

  /// No description provided for @mobileSaudiArabiaSa.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia (SA)'**
  String get mobileSaudiArabiaSa;

  /// No description provided for @mobileUnitedKingdomGb.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom (GB)'**
  String get mobileUnitedKingdomGb;

  /// No description provided for @mobileUnitedStatesUs.
  ///
  /// In en, this message translates to:
  /// **'United States (US)'**
  String get mobileUnitedStatesUs;

  /// No description provided for @mobileSecurityConsent.
  ///
  /// In en, this message translates to:
  /// **'Security & Consent'**
  String get mobileSecurityConsent;

  /// No description provided for @mobileEnterYourPasswordOrExistingAccountPasswordIfLinkingAnExistingAccount.
  ///
  /// In en, this message translates to:
  /// **'Enter your password (or existing account password if linking an existing account).'**
  String
  get mobileEnterYourPasswordOrExistingAccountPasswordIfLinkingAnExistingAccount;

  /// No description provided for @mobileIAcknowledgeDataPrivacyTermsAndGrantHealthdastaanPermissionToManageMyClinicalHealthRecord.
  ///
  /// In en, this message translates to:
  /// **'I acknowledge data privacy terms and grant HealthDastaan permission to manage my clinical health record.'**
  String
  get mobileIAcknowledgeDataPrivacyTermsAndGrantHealthdastaanPermissionToManageMyClinicalHealthRecord;

  /// No description provided for @mobilePasswordResetSuccessfullyPleaseLogInWithYourNewCredentials.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully! Please log in with your new credentials.'**
  String get mobilePasswordResetSuccessfullyPleaseLogInWithYourNewCredentials;

  /// No description provided for @mobileSetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get mobileSetNewPassword;

  /// No description provided for @mobileEnterThe6DigitResetCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit reset code sent to:'**
  String get mobileEnterThe6DigitResetCodeSentTo;

  /// No description provided for @mobileWithdrawConsentAccessQuestion.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Consent Access?'**
  String get mobileWithdrawConsentAccessQuestion;

  /// No description provided for @mobileConsentPolicyWithdrawnAndVectorEmbeddingsPurged.
  ///
  /// In en, this message translates to:
  /// **'Consent policy withdrawn and vector embeddings purged.'**
  String get mobileConsentPolicyWithdrawnAndVectorEmbeddingsPurged;

  /// No description provided for @mobileAuthorizationParameters.
  ///
  /// In en, this message translates to:
  /// **'Authorization Parameters'**
  String get mobileAuthorizationParameters;

  /// No description provided for @mobileAuthorizationNotes.
  ///
  /// In en, this message translates to:
  /// **'Authorization Notes'**
  String get mobileAuthorizationNotes;

  /// No description provided for @mobileWithdrawalReason.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal Reason'**
  String get mobileWithdrawalReason;

  /// No description provided for @mobileSelectApprovedDoctor.
  ///
  /// In en, this message translates to:
  /// **'Select Approved Doctor'**
  String get mobileSelectApprovedDoctor;

  /// No description provided for @mobileNoApprovedPractitionersFound.
  ///
  /// In en, this message translates to:
  /// **'No approved practitioners found.'**
  String get mobileNoApprovedPractitionersFound;

  /// No description provided for @mobileConsentPolicyGrantedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Consent policy granted successfully.'**
  String get mobileConsentPolicyGrantedSuccessfully;

  /// No description provided for @mobilePatientPrivacyAuthorization.
  ///
  /// In en, this message translates to:
  /// **'Patient Privacy Authorization'**
  String get mobilePatientPrivacyAuthorization;

  /// No description provided for @mobileServerEnforcedAccessBoundaryWithCryptographicAuditing.
  ///
  /// In en, this message translates to:
  /// **'Server-enforced access boundary with cryptographic auditing'**
  String get mobileServerEnforcedAccessBoundaryWithCryptographicAuditing;

  /// No description provided for @mobileTargetGranteeType.
  ///
  /// In en, this message translates to:
  /// **'Target Grantee Type'**
  String get mobileTargetGranteeType;

  /// No description provided for @mobilePractitioner.
  ///
  /// In en, this message translates to:
  /// **'Practitioner'**
  String get mobilePractitioner;

  /// No description provided for @mobileInstitutionFacility.
  ///
  /// In en, this message translates to:
  /// **'Institution / Facility'**
  String get mobileInstitutionFacility;

  /// No description provided for @mobileAllClinicalRecords.
  ///
  /// In en, this message translates to:
  /// **'All Clinical Records'**
  String get mobileAllClinicalRecords;

  /// No description provided for @mobileVitalSignsTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Vital Signs & Telemetry'**
  String get mobileVitalSignsTelemetry;

  /// No description provided for @mobileDiagnosesActiveConditions.
  ///
  /// In en, this message translates to:
  /// **'Diagnoses & Active Conditions'**
  String get mobileDiagnosesActiveConditions;

  /// No description provided for @mobileMedications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get mobileMedications;

  /// No description provided for @mobileLaboratoryDiagnosticReports.
  ///
  /// In en, this message translates to:
  /// **'Laboratory Diagnostic Reports'**
  String get mobileLaboratoryDiagnosticReports;

  /// No description provided for @mobileClinicalAttachments.
  ///
  /// In en, this message translates to:
  /// **'Clinical Attachments'**
  String get mobileClinicalAttachments;

  /// No description provided for @mobileMentalHealthScreening.
  ///
  /// In en, this message translates to:
  /// **'Mental Health Screening'**
  String get mobileMentalHealthScreening;

  /// No description provided for @mobileReadOnlyViewRecords.
  ///
  /// In en, this message translates to:
  /// **'Read Only (View Records)'**
  String get mobileReadOnlyViewRecords;

  /// No description provided for @mobileWriteSubmitClinicRecords.
  ///
  /// In en, this message translates to:
  /// **'Write (Submit Clinic Records)'**
  String get mobileWriteSubmitClinicRecords;

  /// No description provided for @mobileMedicalTreatment.
  ///
  /// In en, this message translates to:
  /// **'Medical Treatment'**
  String get mobileMedicalTreatment;

  /// No description provided for @mobileCareTeamCoordination.
  ///
  /// In en, this message translates to:
  /// **'Care Team Coordination'**
  String get mobileCareTeamCoordination;

  /// No description provided for @mobileAiDiagnosticRecommendation.
  ///
  /// In en, this message translates to:
  /// **'AI Diagnostic Recommendation'**
  String get mobileAiDiagnosticRecommendation;

  /// No description provided for @mobileEmergencyAccess.
  ///
  /// In en, this message translates to:
  /// **'Emergency Access'**
  String get mobileEmergencyAccess;

  /// No description provided for @mobileNoConsentsGrantedYet.
  ///
  /// In en, this message translates to:
  /// **'No Consents Granted Yet'**
  String get mobileNoConsentsGrantedYet;

  /// No description provided for @mobileYouHoldAbsoluteControlOverYourHealthRecordsGrantAccessToTrustedDoctorsOrHealthcareFacilitiesWhenYouNeedMedicalCare.
  ///
  /// In en, this message translates to:
  /// **'You hold absolute control over your health records. Grant access to trusted doctors or healthcare facilities when you need medical care.'**
  String
  get mobileYouHoldAbsoluteControlOverYourHealthRecordsGrantAccessToTrustedDoctorsOrHealthcareFacilitiesWhenYouNeedMedicalCare;

  /// No description provided for @mobileFailedToLoadConsents.
  ///
  /// In en, this message translates to:
  /// **'Failed to load consents'**
  String get mobileFailedToLoadConsents;

  /// No description provided for @mobileRevokeAccessConsentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Revoke Access Consent?'**
  String get mobileRevokeAccessConsentQuestion;

  /// No description provided for @mobileAccessConsentRevoked.
  ///
  /// In en, this message translates to:
  /// **'Access consent revoked.'**
  String get mobileAccessConsentRevoked;

  /// No description provided for @mobileLatestVitals.
  ///
  /// In en, this message translates to:
  /// **'Latest Vitals'**
  String get mobileLatestVitals;

  /// No description provided for @mobileAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get mobileAllergies;

  /// No description provided for @mobileActiveConditions.
  ///
  /// In en, this message translates to:
  /// **'Active Conditions'**
  String get mobileActiveConditions;

  /// No description provided for @mobileNationalIdCnic.
  ///
  /// In en, this message translates to:
  /// **'National ID (CNIC)'**
  String get mobileNationalIdCnic;

  /// No description provided for @mobilePractitionerClinicalPortal.
  ///
  /// In en, this message translates to:
  /// **'Practitioner Clinical Portal'**
  String get mobilePractitionerClinicalPortal;

  /// No description provided for @mobileActivePrivileges.
  ///
  /// In en, this message translates to:
  /// **'Active Privileges'**
  String get mobileActivePrivileges;

  /// No description provided for @mobileAccessLongitudinalPatientRecordsElectronicPrescriptionsAndTeleconsultationSessions.
  ///
  /// In en, this message translates to:
  /// **'Access longitudinal patient records, electronic prescriptions, and teleconsultation sessions.'**
  String
  get mobileAccessLongitudinalPatientRecordsElectronicPrescriptionsAndTeleconsultationSessions;

  /// No description provided for @mobileAreYouAHealthcareProviderQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are you a Healthcare Provider?'**
  String get mobileAreYouAHealthcareProviderQuestion;

  /// No description provided for @mobileLinkYourMedicalLicenseToUnlockDoctorToolsOnYourUnifiedLogin.
  ///
  /// In en, this message translates to:
  /// **'Link your medical license to unlock Doctor tools on your unified login.'**
  String get mobileLinkYourMedicalLicenseToUnlockDoctorToolsOnYourUnifiedLogin;

  /// No description provided for @mobileGuestUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Guest / Unauthenticated'**
  String get mobileGuestUnauthenticated;

  /// No description provided for @mobileSignInToSyncMedicalRecordsTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync medical records & telemetry.'**
  String get mobileSignInToSyncMedicalRecordsTelemetry;

  /// No description provided for @mobileThemeAppearance.
  ///
  /// In en, this message translates to:
  /// **'Theme Appearance'**
  String get mobileThemeAppearance;

  /// No description provided for @mobileSelectClinicalVitalityAppearanceMode.
  ///
  /// In en, this message translates to:
  /// **'Select Clinical Vitality appearance mode'**
  String get mobileSelectClinicalVitalityAppearanceMode;

  /// No description provided for @mobileLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get mobileLight;

  /// No description provided for @mobileDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get mobileDark;

  /// No description provided for @mobileSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get mobileSystem;

  /// No description provided for @mobileMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get mobileMedication;

  /// No description provided for @mobileFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get mobileFood;

  /// No description provided for @mobileEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get mobileEnvironment;

  /// No description provided for @mobileBiologic.
  ///
  /// In en, this message translates to:
  /// **'Biologic'**
  String get mobileBiologic;

  /// No description provided for @mobileAllergy.
  ///
  /// In en, this message translates to:
  /// **'Allergy'**
  String get mobileAllergy;

  /// No description provided for @mobileIntolerance.
  ///
  /// In en, this message translates to:
  /// **'Intolerance'**
  String get mobileIntolerance;

  /// No description provided for @mobileHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get mobileHigh;

  /// No description provided for @mobileLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get mobileLow;

  /// No description provided for @mobileUnableToAssess.
  ///
  /// In en, this message translates to:
  /// **'Unable to Assess'**
  String get mobileUnableToAssess;

  /// No description provided for @mobileMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get mobileMild;

  /// No description provided for @mobileModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get mobileModerate;

  /// No description provided for @mobileSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get mobileSevere;

  /// No description provided for @mobileClinicalConditionAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Clinical condition added successfully!'**
  String get mobileClinicalConditionAddedSuccessfully;

  /// No description provided for @mobileRecordNewConditionDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Record New Condition / Diagnosis'**
  String get mobileRecordNewConditionDiagnosis;

  /// No description provided for @mobileDocumentUploadedSuccessfullyToCloudflareR2Storage.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded successfully to Cloudflare R2 storage!'**
  String get mobileDocumentUploadedSuccessfullyToCloudflareR2Storage;

  /// No description provided for @mobileClinicalFileUpload.
  ///
  /// In en, this message translates to:
  /// **'Clinical File Upload'**
  String get mobileClinicalFileUpload;

  /// No description provided for @mobileMaxFileSize5mbSupportedFormatsPdfPdfJpegPngBinaryMagicBytesAndSha256IntegrityChecksEnforced.
  ///
  /// In en, this message translates to:
  /// **'Max file size: 5MB. Supported formats: PDF (%PDF), JPEG, PNG. Binary magic bytes and SHA-256 integrity checks enforced.'**
  String
  get mobileMaxFileSize5mbSupportedFormatsPdfPdfJpegPngBinaryMagicBytesAndSha256IntegrityChecksEnforced;

  /// No description provided for @mobileDocumentInformation.
  ///
  /// In en, this message translates to:
  /// **'Document Information'**
  String get mobileDocumentInformation;

  /// No description provided for @mobileLabReport.
  ///
  /// In en, this message translates to:
  /// **'Lab Report'**
  String get mobileLabReport;

  /// No description provided for @mobilePrescriptionOrder.
  ///
  /// In en, this message translates to:
  /// **'Prescription / Order'**
  String get mobilePrescriptionOrder;

  /// No description provided for @mobileImagingRadiology.
  ///
  /// In en, this message translates to:
  /// **'Imaging / Radiology'**
  String get mobileImagingRadiology;

  /// No description provided for @mobileDischargeSummary.
  ///
  /// In en, this message translates to:
  /// **'Discharge Summary'**
  String get mobileDischargeSummary;

  /// No description provided for @mobileReferralLetter.
  ///
  /// In en, this message translates to:
  /// **'Referral Letter'**
  String get mobileReferralLetter;

  /// No description provided for @mobileClinicalNote.
  ///
  /// In en, this message translates to:
  /// **'Clinical Note'**
  String get mobileClinicalNote;

  /// No description provided for @mobileVaccinationRecord.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Record'**
  String get mobileVaccinationRecord;

  /// No description provided for @mobileOtherClinicalRecord.
  ///
  /// In en, this message translates to:
  /// **'Other Clinical Record'**
  String get mobileOtherClinicalRecord;

  /// No description provided for @mobileVitalSignReadingRecordedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Vital sign reading recorded successfully!'**
  String get mobileVitalSignReadingRecordedSuccessfully;

  /// No description provided for @mobileSelectVitalSignType.
  ///
  /// In en, this message translates to:
  /// **'Select Vital Sign Type'**
  String get mobileSelectVitalSignType;

  /// No description provided for @mobileHeartRateBpm.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate (bpm)'**
  String get mobileHeartRateBpm;

  /// No description provided for @mobileBloodPressureMmhg.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure (mmHg)'**
  String get mobileBloodPressureMmhg;

  /// No description provided for @mobileOxygenSaturationSpo2.
  ///
  /// In en, this message translates to:
  /// **'Oxygen Saturation SpO2 (%)'**
  String get mobileOxygenSaturationSpo2;

  /// No description provided for @mobileBodyTemperatureC.
  ///
  /// In en, this message translates to:
  /// **'Body Temperature (°C)'**
  String get mobileBodyTemperatureC;

  /// No description provided for @mobileBloodGlucoseMgDl.
  ///
  /// In en, this message translates to:
  /// **'Blood Glucose (mg/dL)'**
  String get mobileBloodGlucoseMgDl;

  /// No description provided for @mobileWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get mobileWeightKg;

  /// No description provided for @mobileHeightCm.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get mobileHeightCm;

  /// No description provided for @mobileMeasurementInput.
  ///
  /// In en, this message translates to:
  /// **'Measurement Input'**
  String get mobileMeasurementInput;

  /// No description provided for @mobileNoChangesDetectedInDemographics.
  ///
  /// In en, this message translates to:
  /// **'No changes detected in demographics.'**
  String get mobileNoChangesDetectedInDemographics;

  /// No description provided for @mobilePatientProfileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Patient profile updated successfully!'**
  String get mobilePatientProfileUpdatedSuccessfully;

  /// No description provided for @mobileClinicalDemographics.
  ///
  /// In en, this message translates to:
  /// **'Clinical Demographics'**
  String get mobileClinicalDemographics;

  /// No description provided for @mobileNationalIdentifiersCnic.
  ///
  /// In en, this message translates to:
  /// **'National Identifiers (CNIC)'**
  String get mobileNationalIdentifiersCnic;

  /// No description provided for @mobilePakistaniCnic.
  ///
  /// In en, this message translates to:
  /// **'PAKISTANI CNIC'**
  String get mobilePakistaniCnic;

  /// No description provided for @clinicalInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get clinicalInactive;

  /// No description provided for @clinicalResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get clinicalResolved;

  /// No description provided for @clinicalRemission.
  ///
  /// In en, this message translates to:
  /// **'In remission'**
  String get clinicalRemission;

  /// No description provided for @clinicalRecurrence.
  ///
  /// In en, this message translates to:
  /// **'Recurrence'**
  String get clinicalRecurrence;

  /// No description provided for @clinicalRelapse.
  ///
  /// In en, this message translates to:
  /// **'Relapse'**
  String get clinicalRelapse;

  /// No description provided for @clinicalCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get clinicalCompleted;

  /// No description provided for @clinicalStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get clinicalStopped;

  /// No description provided for @clinicalOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get clinicalOnHold;

  /// No description provided for @clinicalDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get clinicalDraft;

  /// No description provided for @clinicalCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get clinicalCancelled;

  /// No description provided for @clinicalEnteredInError.
  ///
  /// In en, this message translates to:
  /// **'Entered in error'**
  String get clinicalEnteredInError;

  /// No description provided for @serviceDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Development'**
  String get serviceDevelopment;

  /// No description provided for @serviceStaging.
  ///
  /// In en, this message translates to:
  /// **'Staging'**
  String get serviceStaging;

  /// No description provided for @serviceProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get serviceProduction;

  /// No description provided for @statusRefreshed.
  ///
  /// In en, this message translates to:
  /// **'System status refreshed.'**
  String get statusRefreshed;

  /// No description provided for @recordPatientSummary.
  ///
  /// In en, this message translates to:
  /// **'Patient Summary'**
  String get recordPatientSummary;

  /// No description provided for @recordClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get recordClearSearch;

  /// No description provided for @recordSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results match your search.'**
  String get recordSearchNoResults;

  /// No description provided for @requiredIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email or phone number'**
  String get requiredIdentifier;

  /// No description provided for @invalidIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email, phone number or CNIC'**
  String get invalidIdentifier;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPassword;

  /// No description provided for @requiredName.
  ///
  /// In en, this message translates to:
  /// **'Please enter both First Name and Last Name.'**
  String get requiredName;

  /// No description provided for @requiredBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Please select your Date of Birth.'**
  String get requiredBirthDate;

  /// No description provided for @requiredEmailOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Please provide at least an Email address or Mobile number.'**
  String get requiredEmailOrMobile;

  /// No description provided for @invalidPakistaniMobile.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Pakistani mobile number (e.g. 03001234567).'**
  String get invalidPakistaniMobile;

  /// No description provided for @invalidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Email address.'**
  String get invalidEmailAddress;

  /// No description provided for @agreePrivacyTerms.
  ///
  /// In en, this message translates to:
  /// **'Please acknowledge clinical data consent and privacy terms to continue.'**
  String get agreePrivacyTerms;

  /// No description provided for @agreeCredentialTerms.
  ///
  /// In en, this message translates to:
  /// **'Please acknowledge practitioner credentialing terms to continue.'**
  String get agreeCredentialTerms;

  /// No description provided for @passwordMismatchSentence.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatchSentence;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @passwordCriteria.
  ///
  /// In en, this message translates to:
  /// **'Password must meet all 5 security complexity criteria.'**
  String get passwordCriteria;

  /// No description provided for @requiredResetCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter all 6 digits of the reset code.'**
  String get requiredResetCode;

  /// No description provided for @requiredCouncilNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter your Medical Council Registration Number.'**
  String get requiredCouncilNumber;

  /// No description provided for @invalidNumericValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid numeric value'**
  String get invalidNumericValue;

  /// No description provided for @invalidContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter 7 to 15 digits (optional leading +)'**
  String get invalidContactPhone;

  /// No description provided for @invalidGrantee.
  ///
  /// In en, this message translates to:
  /// **'Please select a valid grantee'**
  String get invalidGrantee;

  /// No description provided for @mobileYourAccountHasBeenRestrictedByAnAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Your account has been restricted by an administrator.'**
  String get mobileYourAccountHasBeenRestrictedByAnAdministrator;

  /// No description provided for @mobileSystemAdministrator.
  ///
  /// In en, this message translates to:
  /// **'System Administrator'**
  String get mobileSystemAdministrator;

  /// No description provided for @mobileWebPortal.
  ///
  /// In en, this message translates to:
  /// **'Web Portal'**
  String get mobileWebPortal;

  /// No description provided for @mobilePasswordMustBeAtLeast8Characters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get mobilePasswordMustBeAtLeast8Characters;

  /// No description provided for @mobileSelectDob.
  ///
  /// In en, this message translates to:
  /// **'Select DOB'**
  String get mobileSelectDob;

  /// No description provided for @mobileNationalIdentityCnic.
  ///
  /// In en, this message translates to:
  /// **'National Identity (CNIC)'**
  String get mobileNationalIdentityCnic;

  /// No description provided for @mobilePassportNumber.
  ///
  /// In en, this message translates to:
  /// **'Passport Number'**
  String get mobilePassportNumber;

  /// No description provided for @mobilePassportOrIdNumber.
  ///
  /// In en, this message translates to:
  /// **'Passport or ID number'**
  String get mobilePassportOrIdNumber;

  /// No description provided for @mobileHealthcareProvider.
  ///
  /// In en, this message translates to:
  /// **'Healthcare Provider'**
  String get mobileHealthcareProvider;

  /// No description provided for @mobileProcessingWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Processing Withdrawal...'**
  String get mobileProcessingWithdrawal;

  /// No description provided for @mobileRevokeWithdrawConsent.
  ///
  /// In en, this message translates to:
  /// **'Revoke & Withdraw Consent'**
  String get mobileRevokeWithdrawConsent;

  /// No description provided for @mobileSelectDoctorPractitioner.
  ///
  /// In en, this message translates to:
  /// **'Select Doctor / Practitioner *'**
  String get mobileSelectDoctorPractitioner;

  /// No description provided for @mobileSelectFacilityInstitution.
  ///
  /// In en, this message translates to:
  /// **'Select Facility / Institution *'**
  String get mobileSelectFacilityInstitution;

  /// No description provided for @mobilePatientHealthRecordAccess.
  ///
  /// In en, this message translates to:
  /// **'Patient Health Record Access'**
  String get mobilePatientHealthRecordAccess;

  /// No description provided for @mobileMinimalDepression04.
  ///
  /// In en, this message translates to:
  /// **'Minimal Depression (0–4)'**
  String get mobileMinimalDepression04;

  /// No description provided for @mobileMildDepression59.
  ///
  /// In en, this message translates to:
  /// **'Mild Depression (5–9)'**
  String get mobileMildDepression59;

  /// No description provided for @mobileModerateDepression1014.
  ///
  /// In en, this message translates to:
  /// **'Moderate Depression (10–14)'**
  String get mobileModerateDepression1014;

  /// No description provided for @mobileModeratelySevereDepression1519.
  ///
  /// In en, this message translates to:
  /// **'Moderately Severe Depression (15–19)'**
  String get mobileModeratelySevereDepression1519;

  /// No description provided for @mobileSevereDepression2027.
  ///
  /// In en, this message translates to:
  /// **'Severe Depression (20–27)'**
  String get mobileSevereDepression2027;

  /// No description provided for @mobileMinimalAnxiety04.
  ///
  /// In en, this message translates to:
  /// **'Minimal Anxiety (0–4)'**
  String get mobileMinimalAnxiety04;

  /// No description provided for @mobileMildAnxiety59.
  ///
  /// In en, this message translates to:
  /// **'Mild Anxiety (5–9)'**
  String get mobileMildAnxiety59;

  /// No description provided for @mobileModerateAnxiety1014.
  ///
  /// In en, this message translates to:
  /// **'Moderate Anxiety (10–14)'**
  String get mobileModerateAnxiety1014;

  /// No description provided for @mobileSevereAnxiety1521.
  ///
  /// In en, this message translates to:
  /// **'Severe Anxiety (15–21)'**
  String get mobileSevereAnxiety1521;

  /// No description provided for @mobileCloseForm.
  ///
  /// In en, this message translates to:
  /// **'Close Form'**
  String get mobileCloseForm;

  /// No description provided for @mobileConditionNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Condition name is required'**
  String get mobileConditionNameIsRequired;

  /// No description provided for @mobileAddEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Add Emergency Contact'**
  String get mobileAddEmergencyContact;

  /// No description provided for @mobileEditEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Edit Emergency Contact'**
  String get mobileEditEmergencyContact;

  /// No description provided for @mobileEnterContactName.
  ///
  /// In en, this message translates to:
  /// **'Enter contact name'**
  String get mobileEnterContactName;

  /// No description provided for @mobileEnterRelationship.
  ///
  /// In en, this message translates to:
  /// **'Enter relationship'**
  String get mobileEnterRelationship;

  /// No description provided for @mobileUploadedRecently.
  ///
  /// In en, this message translates to:
  /// **'Uploaded recently'**
  String get mobileUploadedRecently;

  /// No description provided for @mobileRecordedRecently.
  ///
  /// In en, this message translates to:
  /// **'Recorded recently'**
  String get mobileRecordedRecently;

  /// No description provided for @mobileMeasurementValueIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Measurement value is required'**
  String get mobileMeasurementValueIsRequired;

  /// No description provided for @mobileEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get mobileEditProfile;

  /// No description provided for @mobileFirstNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'First Name is required'**
  String get mobileFirstNameIsRequired;

  /// No description provided for @mobileLastNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Last Name is required'**
  String get mobileLastNameIsRequired;

  /// No description provided for @identifierExample.
  ///
  /// In en, this message translates to:
  /// **'{email} or {phone}'**
  String identifierExample(String email, String phone);

  /// No description provided for @exampleIdentifier.
  ///
  /// In en, this message translates to:
  /// **'e.g. {value}'**
  String exampleIdentifier(String value);

  /// No description provided for @profileAccountReference.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String profileAccountReference(String id);

  /// No description provided for @profilePrivateAccount.
  ///
  /// In en, this message translates to:
  /// **'Signed-in account'**
  String get profilePrivateAccount;

  /// No description provided for @sharedPatientScope.
  ///
  /// In en, this message translates to:
  /// **'Consent scope'**
  String get sharedPatientScope;

  /// No description provided for @sharedPatientAge.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, one{{years} year old} other{{years} years old}}'**
  String sharedPatientAge(int years);

  /// No description provided for @recordUnknownDescriptor.
  ///
  /// In en, this message translates to:
  /// **'Record details unavailable'**
  String get recordUnknownDescriptor;

  /// No description provided for @recordInsuranceCard.
  ///
  /// In en, this message translates to:
  /// **'Insurance card'**
  String get recordInsuranceCard;

  /// No description provided for @recordHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get recordHeartRate;

  /// No description provided for @recordBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure'**
  String get recordBloodPressure;

  /// No description provided for @recordOxygenSaturation.
  ///
  /// In en, this message translates to:
  /// **'Oxygen saturation (SpO2)'**
  String get recordOxygenSaturation;

  /// No description provided for @recordTemperature.
  ///
  /// In en, this message translates to:
  /// **'Body temperature'**
  String get recordTemperature;

  /// No description provided for @recordWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get recordWeight;

  /// No description provided for @recordHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get recordHeight;

  /// No description provided for @recordBloodGlucose.
  ///
  /// In en, this message translates to:
  /// **'Blood glucose'**
  String get recordBloodGlucose;

  /// No description provided for @referenceHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Normal resting range: 60–100 bpm'**
  String get referenceHeartRate;

  /// No description provided for @referenceBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Normal range: below 120 / 80 mmHg'**
  String get referenceBloodPressure;

  /// No description provided for @referenceOxygen.
  ///
  /// In en, this message translates to:
  /// **'Normal range: 95–100%'**
  String get referenceOxygen;

  /// No description provided for @referenceTemperature.
  ///
  /// In en, this message translates to:
  /// **'Normal range: 36.1–37.2 °C'**
  String get referenceTemperature;

  /// No description provided for @referenceBloodGlucose.
  ///
  /// In en, this message translates to:
  /// **'Reference varies with meal timing'**
  String get referenceBloodGlucose;

  /// No description provided for @auditActorUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get auditActorUser;

  /// No description provided for @auditActorService.
  ///
  /// In en, this message translates to:
  /// **'System service'**
  String get auditActorService;

  /// No description provided for @auditActorOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get auditActorOrganization;

  /// No description provided for @auditActorWithRole.
  ///
  /// In en, this message translates to:
  /// **'{name} ({role})'**
  String auditActorWithRole(String name, String role);

  /// No description provided for @auditOtherResource.
  ///
  /// In en, this message translates to:
  /// **'Other resource'**
  String get auditOtherResource;

  /// No description provided for @auditResourceIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Patient identifier'**
  String get auditResourceIdentifier;

  /// No description provided for @auditResourceContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get auditResourceContact;

  /// No description provided for @auditRecordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Health record updated'**
  String get auditRecordUpdated;

  /// No description provided for @auditRecordCreated.
  ///
  /// In en, this message translates to:
  /// **'Health record created'**
  String get auditRecordCreated;

  /// No description provided for @auditRecordDeleted.
  ///
  /// In en, this message translates to:
  /// **'Health record deleted'**
  String get auditRecordDeleted;

  /// No description provided for @profileFhirReference.
  ///
  /// In en, this message translates to:
  /// **'FHIR patient ID: {id}'**
  String profileFhirReference(String id);

  /// No description provided for @auditActorApiClient.
  ///
  /// In en, this message translates to:
  /// **'API client'**
  String get auditActorApiClient;

  /// No description provided for @conditionStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active condition'**
  String get conditionStatusActive;

  /// No description provided for @passwordStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get passwordStrengthLabel;

  /// No description provided for @passwordRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequiredHint;

  /// No description provided for @passwordMinimumHint.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long'**
  String get passwordMinimumHint;

  /// No description provided for @passwordComplexityHint.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long and contain at least one uppercase letter, one lowercase letter, one number, and one special character'**
  String get passwordComplexityHint;

  /// No description provided for @mobileViewDocument.
  ///
  /// In en, this message translates to:
  /// **'View Document'**
  String get mobileViewDocument;

  /// No description provided for @mobileLoadingDocument.
  ///
  /// In en, this message translates to:
  /// **'Loading document...'**
  String get mobileLoadingDocument;

  /// No description provided for @mobileUnsupportedDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Unsupported Document Format'**
  String get mobileUnsupportedDocumentType;

  /// No description provided for @mobileOnlyPdfAndImagesCanBeViewedSafely.
  ///
  /// In en, this message translates to:
  /// **'Only PDF, JPEG, and PNG documents can be viewed inside the app.'**
  String get mobileOnlyPdfAndImagesCanBeViewedSafely;

  /// No description provided for @mobileMissingDocumentReference.
  ///
  /// In en, this message translates to:
  /// **'Document details are unavailable. Please open this file again from your documents list.'**
  String get mobileMissingDocumentReference;

  /// No description provided for @mobileTapToViewDocument.
  ///
  /// In en, this message translates to:
  /// **'Tap to open securely in viewer'**
  String get mobileTapToViewDocument;

  /// No description provided for @bookTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinical timeline'**
  String get bookTimelineTitle;

  /// No description provided for @bookTimelineAll.
  ///
  /// In en, this message translates to:
  /// **'All record types'**
  String get bookTimelineAll;

  /// No description provided for @bookTimelineEncounter.
  ///
  /// In en, this message translates to:
  /// **'Encounter'**
  String get bookTimelineEncounter;

  /// No description provided for @bookTimelinePrescribed.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions'**
  String get bookTimelinePrescribed;

  /// No description provided for @bookTimelineReportedMedication.
  ///
  /// In en, this message translates to:
  /// **'Reported medications'**
  String get bookTimelineReportedMedication;

  /// No description provided for @bookTimelineSelfReported.
  ///
  /// In en, this message translates to:
  /// **'Self-reported'**
  String get bookTimelineSelfReported;

  /// No description provided for @bookTimelineUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'Source not recorded'**
  String get bookTimelineUnknownSource;

  /// No description provided for @bookTimelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records in this timeline.'**
  String get bookTimelineEmpty;

  /// No description provided for @bookTimelinePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get bookTimelinePrevious;

  /// No description provided for @bookTimelineNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get bookTimelineNext;

  /// No description provided for @errorSlotOverlap.
  ///
  /// In en, this message translates to:
  /// **'This time slot overlaps with an existing availability slot.'**
  String get errorSlotOverlap;

  /// No description provided for @errorSlotAlreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'This time slot is no longer available. Choose another slot.'**
  String get errorSlotAlreadyBooked;

  /// No description provided for @errorAppointmentNotCancellable.
  ///
  /// In en, this message translates to:
  /// **'This appointment can no longer be cancelled.'**
  String get errorAppointmentNotCancellable;

  /// No description provided for @errorAppointmentNotCompletable.
  ///
  /// In en, this message translates to:
  /// **'This appointment cannot be completed yet or is no longer active.'**
  String get errorAppointmentNotCompletable;

  /// No description provided for @appointmentsMyTitle.
  ///
  /// In en, this message translates to:
  /// **'My appointments'**
  String get appointmentsMyTitle;

  /// No description provided for @appointmentsUpcomingTab.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get appointmentsUpcomingTab;

  /// No description provided for @appointmentsPastTab.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get appointmentsPastTab;

  /// No description provided for @appointmentsEmptyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments'**
  String get appointmentsEmptyUpcoming;

  /// No description provided for @appointmentsEmptyUpcomingDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse verified doctors to book an appointment slot.'**
  String get appointmentsEmptyUpcomingDesc;

  /// No description provided for @appointmentsEmptyPast.
  ///
  /// In en, this message translates to:
  /// **'No past appointments'**
  String get appointmentsEmptyPast;

  /// No description provided for @appointmentsEmptyPastDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed or cancelled visits will appear here.'**
  String get appointmentsEmptyPastDesc;

  /// No description provided for @appointmentsBrowseDoctors.
  ///
  /// In en, this message translates to:
  /// **'Browse doctors'**
  String get appointmentsBrowseDoctors;

  /// No description provided for @appointmentsBookButton.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get appointmentsBookButton;

  /// No description provided for @appointmentsViewProfileBook.
  ///
  /// In en, this message translates to:
  /// **'View profile & slots'**
  String get appointmentsViewProfileBook;

  /// No description provided for @appointmentsDoctorProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor profile'**
  String get appointmentsDoctorProfileTitle;

  /// No description provided for @appointmentsAvailableSlots.
  ///
  /// In en, this message translates to:
  /// **'Available slots (Asia/Karachi)'**
  String get appointmentsAvailableSlots;

  /// No description provided for @appointmentsNoFreeSlots.
  ///
  /// In en, this message translates to:
  /// **'No free future slots available'**
  String get appointmentsNoFreeSlots;

  /// No description provided for @appointmentsNoFreeSlotsDesc.
  ///
  /// In en, this message translates to:
  /// **'Check back later for newly opened consultation times.'**
  String get appointmentsNoFreeSlotsDesc;

  /// No description provided for @appointmentsTypeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get appointmentsTypeOnline;

  /// No description provided for @appointmentsTypeInPerson.
  ///
  /// In en, this message translates to:
  /// **'In-person'**
  String get appointmentsTypeInPerson;

  /// No description provided for @appointmentsTypeBoth.
  ///
  /// In en, this message translates to:
  /// **'Online & in-person'**
  String get appointmentsTypeBoth;

  /// No description provided for @appointmentsFeeBandDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get appointmentsFeeBandDay;

  /// No description provided for @appointmentsFeeBandNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get appointmentsFeeBandNight;

  /// No description provided for @appointmentsFeeTbd.
  ///
  /// In en, this message translates to:
  /// **'Fee set by clinic'**
  String get appointmentsFeeTbd;

  /// No description provided for @appointmentsDayFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Day fee (6:00 AM–10:00 PM)'**
  String get appointmentsDayFeeLabel;

  /// No description provided for @appointmentsNightFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Night fee (10:00 PM–6:00 AM)'**
  String get appointmentsNightFeeLabel;

  /// No description provided for @appointmentsBookSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get appointmentsBookSlotTitle;

  /// No description provided for @appointmentsReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for visit (required)'**
  String get appointmentsReasonLabel;

  /// No description provided for @appointmentsReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe symptoms or follow-up purpose'**
  String get appointmentsReasonHint;

  /// No description provided for @appointmentsReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for the appointment.'**
  String get appointmentsReasonRequired;

  /// No description provided for @appointmentsConfirmBookingAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get appointmentsConfirmBookingAction;

  /// No description provided for @appointmentsConfirmBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm appointment booking'**
  String get appointmentsConfirmBookingTitle;

  /// No description provided for @appointmentsConfirmBookingDesc.
  ///
  /// In en, this message translates to:
  /// **'Confirm {type} appointment with {doctor} on {dateTime} ({fee})?'**
  String appointmentsConfirmBookingDesc(
    String type,
    String doctor,
    String dateTime,
    String fee,
  );

  /// No description provided for @appointmentsBookingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked.'**
  String get appointmentsBookingSuccess;

  /// No description provided for @appointmentsCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment'**
  String get appointmentsCancelAction;

  /// No description provided for @appointmentsConfirmCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment?'**
  String get appointmentsConfirmCancelTitle;

  /// No description provided for @appointmentsConfirmCancelDesc.
  ///
  /// In en, this message translates to:
  /// **'Cancelling releases the consultation slot immediately and cannot be undone.'**
  String get appointmentsConfirmCancelDesc;

  /// No description provided for @appointmentsCancelReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason to cancel this appointment.'**
  String get appointmentsCancelReasonRequired;

  /// No description provided for @appointmentsCancelSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment cancelled.'**
  String get appointmentsCancelSuccess;

  /// No description provided for @appointmentsCancelClosedHint.
  ///
  /// In en, this message translates to:
  /// **'Cancellation is closed once the start time passes.'**
  String get appointmentsCancelClosedHint;

  /// No description provided for @appointmentsReasonPrefix.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String appointmentsReasonPrefix(String reason);

  /// No description provided for @appointmentsCancelReasonPrefix.
  ///
  /// In en, this message translates to:
  /// **'Cancel reason: {reason}'**
  String appointmentsCancelReasonPrefix(String reason);

  /// No description provided for @appointmentsMeetingLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Meeting link'**
  String get appointmentsMeetingLinkLabel;

  /// No description provided for @appointmentsEncounterLinked.
  ///
  /// In en, this message translates to:
  /// **'Clinical encounter recorded'**
  String get appointmentsEncounterLinked;

  /// No description provided for @doctorScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'My schedule'**
  String get doctorScheduleTitle;

  /// No description provided for @doctorCreateSlotsSection.
  ///
  /// In en, this message translates to:
  /// **'Add availability slots'**
  String get doctorCreateSlotsSection;

  /// No description provided for @doctorDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date (Asia/Karachi)'**
  String get doctorDateLabel;

  /// No description provided for @doctorStartTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Start time (PKT)'**
  String get doctorStartTimeLabel;

  /// No description provided for @doctorEndTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'End time (PKT)'**
  String get doctorEndTimeLabel;

  /// No description provided for @doctorSlotTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Consultation type'**
  String get doctorSlotTypeLabel;

  /// No description provided for @doctorMeetingLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Online meeting link (optional)'**
  String get doctorMeetingLinkLabel;

  /// No description provided for @doctorMeetingLinkHint.
  ///
  /// In en, this message translates to:
  /// **'https://meet.jit.si/room-name'**
  String get doctorMeetingLinkHint;

  /// No description provided for @doctorBulkModeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Generate bulk slots'**
  String get doctorBulkModeSwitch;

  /// No description provided for @doctorSlotDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Slot interval'**
  String get doctorSlotDurationLabel;

  /// No description provided for @doctorDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String doctorDurationMinutes(int minutes);

  /// No description provided for @doctorBulkPreviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} slots will be submitted for Asia/Karachi.'**
  String doctorBulkPreviewCount(int count);

  /// No description provided for @doctorInvalidTimeRange.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time.'**
  String get doctorInvalidTimeRange;

  /// No description provided for @doctorInvalidBulkDuration.
  ///
  /// In en, this message translates to:
  /// **'Time window is shorter than the selected slot interval.'**
  String get doctorInvalidBulkDuration;

  /// No description provided for @doctorCreateSlotsButton.
  ///
  /// In en, this message translates to:
  /// **'Save schedule slots'**
  String get doctorCreateSlotsButton;

  /// No description provided for @doctorSlotsCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Schedule slots created.'**
  String get doctorSlotsCreatedToast;

  /// No description provided for @doctorUpcomingSlotsHeader.
  ///
  /// In en, this message translates to:
  /// **'My created slots'**
  String get doctorUpcomingSlotsHeader;

  /// No description provided for @doctorSlotsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No availability slots yet'**
  String get doctorSlotsEmpty;

  /// No description provided for @doctorSlotsEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Create single or bulk time slots above for patients to book.'**
  String get doctorSlotsEmptyDesc;

  /// No description provided for @doctorSlotBookedBadge.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get doctorSlotBookedBadge;

  /// No description provided for @doctorSlotFreeBadge.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get doctorSlotFreeBadge;

  /// No description provided for @doctorDeleteSlotAction.
  ///
  /// In en, this message translates to:
  /// **'Delete slot'**
  String get doctorDeleteSlotAction;

  /// No description provided for @doctorDeleteSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete availability slot?'**
  String get doctorDeleteSlotTitle;

  /// No description provided for @doctorDeleteSlotDesc.
  ///
  /// In en, this message translates to:
  /// **'Patients will no longer see {dateTime} as bookable.'**
  String doctorDeleteSlotDesc(String dateTime);

  /// No description provided for @doctorSlotDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Slot deleted.'**
  String get doctorSlotDeletedToast;

  /// No description provided for @doctorAppointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor appointments'**
  String get doctorAppointmentsTitle;

  /// No description provided for @doctorAppointmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No patient appointments found'**
  String get doctorAppointmentsEmpty;

  /// No description provided for @doctorAppointmentsEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Booked patient consultations will appear here.'**
  String get doctorAppointmentsEmptyDesc;

  /// No description provided for @doctorAppointmentsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get doctorAppointmentsFilterAll;

  /// No description provided for @doctorAppointmentsFilterBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get doctorAppointmentsFilterBooked;

  /// No description provided for @doctorAppointmentsFilterFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get doctorAppointmentsFilterFulfilled;

  /// No description provided for @doctorAppointmentsFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get doctorAppointmentsFilterCancelled;

  /// No description provided for @doctorCompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Complete appointment'**
  String get doctorCompleteAction;

  /// No description provided for @doctorCompleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete appointment?'**
  String get doctorCompleteConfirmTitle;

  /// No description provided for @doctorCompleteConfirmDesc.
  ///
  /// In en, this message translates to:
  /// **'Marks this consultation completed, records a clinical encounter, and queues FHIR sync.'**
  String get doctorCompleteConfirmDesc;

  /// No description provided for @doctorCompleteNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Consultation notes (optional)'**
  String get doctorCompleteNotesLabel;

  /// No description provided for @doctorCompleteAfterStartHint.
  ///
  /// In en, this message translates to:
  /// **'Completion unlocks at the scheduled start time.'**
  String get doctorCompleteAfterStartHint;

  /// No description provided for @doctorCompleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment completed and encounter recorded.'**
  String get doctorCompleteSuccess;

  /// No description provided for @doctorFeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Consultation fees'**
  String get doctorFeesTitle;

  /// No description provided for @doctorFeesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure Day (6 AM–10 PM) and Night (10 PM–6 AM) PKT fees'**
  String get doctorFeesSubtitle;

  /// No description provided for @doctorDayFeeInput.
  ///
  /// In en, this message translates to:
  /// **'Day consultation fee (PKR)'**
  String get doctorDayFeeInput;

  /// No description provided for @doctorNightFeeInput.
  ///
  /// In en, this message translates to:
  /// **'Night consultation fee (PKR, optional)'**
  String get doctorNightFeeInput;

  /// No description provided for @doctorServiceModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Service mode'**
  String get doctorServiceModeLabel;

  /// No description provided for @doctorInvalidFeeInput.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative amount.'**
  String get doctorInvalidFeeInput;

  /// No description provided for @doctorSaveFeesButton.
  ///
  /// In en, this message translates to:
  /// **'Save consultation fees'**
  String get doctorSaveFeesButton;

  /// No description provided for @doctorFeesSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Consultation fees updated.'**
  String get doctorFeesSavedToast;

  /// No description provided for @doctorToolsSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Practitioner workspace'**
  String get doctorToolsSectionLabel;

  /// No description provided for @c1VerifyPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify phone'**
  String get c1VerifyPhone;

  /// No description provided for @c1VerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get c1VerifyEmail;

  /// No description provided for @c1Verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get c1Verified;

  /// No description provided for @c1Contacts.
  ///
  /// In en, this message translates to:
  /// **'Verify or change contact details'**
  String get c1Contacts;

  /// No description provided for @c1UnverifiedContact.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone or email from your profile.'**
  String get c1UnverifiedContact;

  /// No description provided for @c1SendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get c1SendCode;

  /// No description provided for @c1ConfirmCode.
  ///
  /// In en, this message translates to:
  /// **'Confirm code'**
  String get c1ConfirmCode;

  /// No description provided for @c1NewPhone.
  ///
  /// In en, this message translates to:
  /// **'New phone number'**
  String get c1NewPhone;

  /// No description provided for @c1NewEmail.
  ///
  /// In en, this message translates to:
  /// **'New email address'**
  String get c1NewEmail;

  /// No description provided for @c1RevealCnic.
  ///
  /// In en, this message translates to:
  /// **'Reveal your CNIC'**
  String get c1RevealCnic;

  /// No description provided for @c1HideCnic.
  ///
  /// In en, this message translates to:
  /// **'Hide CNIC'**
  String get c1HideCnic;

  /// No description provided for @c1CurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get c1CurrentPassword;

  /// No description provided for @c1RevealNotice.
  ///
  /// In en, this message translates to:
  /// **'Your CNIC will be visible here for up to 30 seconds.'**
  String get c1RevealNotice;

  /// No description provided for @c1CompleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get c1CompleteProfile;

  /// No description provided for @c1ContinueLater.
  ///
  /// In en, this message translates to:
  /// **'Continue later'**
  String get c1ContinueLater;

  /// No description provided for @c1PendingReview.
  ///
  /// In en, this message translates to:
  /// **'Your profile is pending review.'**
  String get c1PendingReview;

  /// No description provided for @c1ProfileDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit profile details'**
  String get c1ProfileDetails;

  /// No description provided for @c1Locked.
  ///
  /// In en, this message translates to:
  /// **'Locked after verification'**
  String get c1Locked;

  /// No description provided for @c1RequestChange.
  ///
  /// In en, this message translates to:
  /// **'Request change'**
  String get c1RequestChange;

  /// No description provided for @c1ChangeRequests.
  ///
  /// In en, this message translates to:
  /// **'Change requests'**
  String get c1ChangeRequests;

  /// No description provided for @c1ProfessionalReview.
  ///
  /// In en, this message translates to:
  /// **'A professional change sends your profile back to review.'**
  String get c1ProfessionalReview;

  /// No description provided for @c1Reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get c1Reason;

  /// No description provided for @c1SupportingDocument.
  ///
  /// In en, this message translates to:
  /// **'Supporting document'**
  String get c1SupportingDocument;

  /// No description provided for @c1History.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get c1History;

  /// No description provided for @c1Edited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get c1Edited;

  /// No description provided for @c1CorrectEntry.
  ///
  /// In en, this message translates to:
  /// **'Correct this entry'**
  String get c1CorrectEntry;

  /// No description provided for @c1RequestCorrection.
  ///
  /// In en, this message translates to:
  /// **'Request a correction'**
  String get c1RequestCorrection;

  /// No description provided for @c1RemoveNotice.
  ///
  /// In en, this message translates to:
  /// **'It will be marked as entered in error, not deleted.'**
  String get c1RemoveNotice;

  /// No description provided for @c1PayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now (test mode)'**
  String get c1PayNow;

  /// No description provided for @c1PayClinic.
  ///
  /// In en, this message translates to:
  /// **'Pay at clinic'**
  String get c1PayClinic;

  /// No description provided for @c1TestMode.
  ///
  /// In en, this message translates to:
  /// **'TEST MODE'**
  String get c1TestMode;

  /// No description provided for @c1SimulateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Simulate success'**
  String get c1SimulateSuccess;

  /// No description provided for @c1SimulateFailure.
  ///
  /// In en, this message translates to:
  /// **'Simulate failure'**
  String get c1SimulateFailure;

  /// No description provided for @c1SimulateCancel.
  ///
  /// In en, this message translates to:
  /// **'Simulate cancellation'**
  String get c1SimulateCancel;

  /// No description provided for @c1PaymentResult.
  ///
  /// In en, this message translates to:
  /// **'Payment result'**
  String get c1PaymentResult;

  /// No description provided for @c1PaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get c1PaymentStatus;

  /// No description provided for @c1Refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get c1Refunded;

  /// No description provided for @c1RefundPending.
  ///
  /// In en, this message translates to:
  /// **'Refund pending'**
  String get c1RefundPending;

  /// No description provided for @c1Paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get c1Paid;

  /// No description provided for @c1Failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get c1Failed;

  /// No description provided for @c1Pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get c1Pending;

  /// No description provided for @c1Cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get c1Cancelled;

  /// No description provided for @c1Approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get c1Approved;

  /// No description provided for @c1Rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get c1Rejected;

  /// No description provided for @c1ErrorReference.
  ///
  /// In en, this message translates to:
  /// **'Error reference'**
  String get c1ErrorReference;

  /// No description provided for @c1Unavailable.
  ///
  /// In en, this message translates to:
  /// **'Temporarily unavailable'**
  String get c1Unavailable;

  /// No description provided for @c1Search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get c1Search;

  /// No description provided for @c1NoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get c1NoResults;

  /// No description provided for @c1PmdcHint.
  ///
  /// In en, this message translates to:
  /// **'For example, 12345-P'**
  String get c1PmdcHint;

  /// No description provided for @c1Submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get c1Submit;

  /// No description provided for @c1Year.
  ///
  /// In en, this message translates to:
  /// **'Qualification year'**
  String get c1Year;

  /// No description provided for @c1OtherQualification.
  ///
  /// In en, this message translates to:
  /// **'Other qualification'**
  String get c1OtherQualification;

  /// No description provided for @c1NetworkTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get c1NetworkTimeout;

  /// No description provided for @c1ServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check your connection and try again.'**
  String get c1ServerUnreachable;

  /// No description provided for @c1ContactRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number and email address.'**
  String get c1ContactRequired;

  /// No description provided for @c1Edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get c1Edit;

  /// No description provided for @c1Remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get c1Remove;

  /// No description provided for @c1Specialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get c1Specialization;

  /// No description provided for @c1PracticeAddress.
  ///
  /// In en, this message translates to:
  /// **'Practice address'**
  String get c1PracticeAddress;

  /// Button label to clear active list filters
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// Prompt text above registration links on sign-in
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountPrompt;

  /// No description provided for @homeFindDoctorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book visits & view slots'**
  String get homeFindDoctorsSubtitle;

  /// No description provided for @c1Done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get c1Done;

  /// No description provided for @c1ViewAppointments.
  ///
  /// In en, this message translates to:
  /// **'View my appointments'**
  String get c1ViewAppointments;

  /// No description provided for @appointmentsCancelRefundHint.
  ///
  /// In en, this message translates to:
  /// **'Appointment cancelled. Check Past to see refund details.'**
  String get appointmentsCancelRefundHint;

  /// No description provided for @appointmentsViewPastAction.
  ///
  /// In en, this message translates to:
  /// **'View Past'**
  String get appointmentsViewPastAction;

  /// No description provided for @c1PasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get c1PasswordRequired;

  /// No description provided for @c1AccountVerifiedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Account verified. Sign in to continue.'**
  String get c1AccountVerifiedSignIn;

  /// No description provided for @consentDurationSevenDays.
  ///
  /// In en, this message translates to:
  /// **'7 days (recommended)'**
  String get consentDurationSevenDays;

  /// No description provided for @consentRegistrationPrefix.
  ///
  /// In en, this message translates to:
  /// **'Registration #: {registrationNumber}'**
  String consentRegistrationPrefix(String registrationNumber);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
