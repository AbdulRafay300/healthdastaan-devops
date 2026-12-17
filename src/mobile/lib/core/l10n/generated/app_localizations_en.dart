// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HealthDastaan';

  @override
  String get tabHome => 'Home';

  @override
  String get tabBookOfLife => 'Health record';

  @override
  String get tabMentalHealth => 'Mental Health';

  @override
  String get tabDoctors => 'Doctors';

  @override
  String get tabProfile => 'Profile';

  @override
  String get systemStatusTitle => 'System Status';

  @override
  String get systemStatusSubtitle => 'End-to-end API & Service Connectivity';

  @override
  String get backendService => 'Backend REST API';

  @override
  String get databaseService => 'PostgreSQL Database';

  @override
  String get aiService => 'AI Health Service';

  @override
  String get statusOperational => 'Operational';

  @override
  String get statusDegraded => 'Degraded';

  @override
  String get statusDown => 'Offline / Down';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get refreshStatus => 'Refresh Status';

  @override
  String get checkingStatus => 'Checking service connectivity...';

  @override
  String get offlineBannerMessage =>
      'No internet connection. Operating in offline mode.';

  @override
  String get languageLabel => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get romanUrdu => 'Roman Urdu';

  @override
  String get environmentLabel => 'Environment';

  @override
  String get apiBaseUrlLabel => 'API Base URL';

  @override
  String get placeholderScreenContent =>
      'This feature module is under active construction.';

  @override
  String get retry => 'Retry';

  @override
  String get unexpectedError =>
      'An unexpected error occurred. Please try again.';

  @override
  String get phrTitle => 'Personal Health Record';

  @override
  String get vitalsTitle => 'Vitals & Biometrics';

  @override
  String get addVital => 'Log Vital Sign';

  @override
  String get conditionsTitle => 'Conditions & Diagnoses';

  @override
  String get addCondition => 'Add Condition';

  @override
  String get medicationsTitle => 'Prescriptions & Medications';

  @override
  String get addMedication => 'Add Medication';

  @override
  String get allergiesTitle => 'Allergies & Intolerances';

  @override
  String get addAllergy => 'Add Allergy';

  @override
  String get documentsTitle => 'Medical Documents & Reports';

  @override
  String get uploadDocument => 'Upload Document';

  @override
  String get patientProfileTitle => 'Patient Demographics Profile';

  @override
  String get noRecordsFound => 'No records found in this category.';

  @override
  String get fhirReadOnlyNotice =>
      'Read-only view. This bundle contains private health information.';

  @override
  String get errorFallback => 'We could not complete this request.';

  @override
  String get errorBadRequest => 'Check your entries and try again.';

  @override
  String get errorUnauthorized =>
      'We could not verify your sign-in. Try again.';

  @override
  String get errorForbidden => 'You do not have access to this action.';

  @override
  String get errorNotFound => 'This item is unavailable.';

  @override
  String get errorMethodNotAllowed => 'This action is unavailable.';

  @override
  String get errorConflict =>
      'We could not complete this request. Review the details and try again.';

  @override
  String get errorUnprocessableEntity => 'Check your entries and try again.';

  @override
  String get errorTooManyRequests => 'Wait a moment before trying again.';

  @override
  String get errorInternalServerError =>
      'Something went wrong. Try again in a moment.';

  @override
  String get errorNotImplemented => 'This action is unavailable.';

  @override
  String get errorBadGateway =>
      'The service is temporarily unavailable. Try again shortly.';

  @override
  String get errorServiceUnavailable =>
      'The service is temporarily unavailable. Try again shortly.';

  @override
  String get errorDatabaseError =>
      'We could not complete this request. Try again later.';

  @override
  String get errorPayloadTooLarge => 'Choose a smaller file and try again.';

  @override
  String get errorPractitionerNotApproved =>
      'Your doctor access is unavailable. Check your application status.';

  @override
  String get errorRejectionReasonRequired =>
      'Enter a reason for rejecting this application.';

  @override
  String get errorUserNotVerified =>
      'The applicant must verify their account before you can approve it.';

  @override
  String get errorInvalidStatusTransition =>
      'This action is not valid for the current status.';

  @override
  String get errorDecisionAlreadyRecorded =>
      'A decision has already been recorded. Refresh to see it.';

  @override
  String get errorRegistrationConflict =>
      'We could not complete registration with these details.';

  @override
  String get errorDuplicateRegistrationNumber =>
      'Check your registration number and try again.';

  @override
  String get errorAccountExists =>
      'We could not complete registration with these details.';

  @override
  String get errorPendingVerification =>
      'Verify your contact details to continue.';

  @override
  String get errorPractitionerRejected =>
      'Your doctor application was rejected. View the decision for details.';

  @override
  String get errorOrganizationPending =>
      'Your clinic or hospital is awaiting approval.';

  @override
  String get errorAccountSuspended =>
      'Your account is suspended. Contact support for help.';

  @override
  String get errorAccountLocked =>
      'Your account is locked. Contact support for help.';

  @override
  String get errorMfaRequired => 'Complete the security check to continue.';

  @override
  String get errorMfaInvalid => 'We could not verify this code. Try again.';

  @override
  String get errorInvalidCredentials =>
      'Check your sign-in details and try again.';

  @override
  String get errorPhoneAlreadyRegistered =>
      'This phone number is already registered. Sign in or reset your password.';

  @override
  String get errorEmailAlreadyRegistered =>
      'This email is already registered. Sign in or reset your password.';

  @override
  String get errorNationalIdAlreadyRegistered =>
      'This CNIC or passport is already registered. Sign in or reset your password.';

  @override
  String get errorProfileIncomplete =>
      'Complete your profile before performing this action.';

  @override
  String get errorContactAlreadyVerified =>
      'This contact value is already verified.';

  @override
  String get errorOtpInvalid => 'Check the verification code and try again.';

  @override
  String get errorOtpExpired => 'This code has expired. Request a new code.';

  @override
  String get errorRateLimited => 'Wait before trying again.';

  @override
  String get errorWrongPortal => 'Use the portal for your account to sign in.';

  @override
  String get applicationStatus => 'Application status';

  @override
  String get signInAgain => 'Back to sign in';

  @override
  String get reviewReady => 'Credentials submitted for review.';

  @override
  String get reviewIncomplete => 'Add the missing credentials.';

  @override
  String get pmdcCredential => 'PMDC certificate';

  @override
  String get degreeCredential => 'Degree';

  @override
  String get cnicCredential => 'CNIC copy';

  @override
  String get chooseClinicalFile => 'Choose file';

  @override
  String get clinicalFileRules => 'PDF, JPEG, or PNG, up to 5 MiB.';

  @override
  String get invalidClinicalFile =>
      'Select a valid PDF, JPEG, or PNG file up to 5 MiB.';

  @override
  String get replaceCredential => 'Replace';

  @override
  String get deleteCredential => 'Delete';

  @override
  String get deleteCredentialTitle => 'Delete this credential?';

  @override
  String get deleteCredentialNotice =>
      'You can submit another copy while the application is pending.';

  @override
  String get resubmitApplication => 'Resubmit application';

  @override
  String get confirmReason => 'Reason';

  @override
  String get unknownStatus => 'Unknown status';

  @override
  String get otpLabel => 'Verification code';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get statusConsentStatusActive => 'Active';

  @override
  String get statusConsentStatusWithdrawn => 'Withdrawn';

  @override
  String get statusConsentStatusExpired => 'Expired';

  @override
  String get statusConsentAccessRead => 'View only';

  @override
  String get statusConsentAccessWrite => 'Edit access';

  @override
  String get statusDoctorVerificationPending => 'Awaiting approval';

  @override
  String get statusDoctorVerificationApproved => 'Approved';

  @override
  String get statusDoctorVerificationRejected => 'Rejected';

  @override
  String get statusClinicHospitalStatusPending => 'Awaiting approval';

  @override
  String get statusClinicHospitalStatusVerified => 'Verified';

  @override
  String get statusClinicHospitalStatusSuspended => 'Suspended';

  @override
  String get statusClinicHospitalStatusRejected => 'Rejected';

  @override
  String get statusUserStatusPendingVerification => 'Awaiting verification';

  @override
  String get statusUserStatusActive => 'Active';

  @override
  String get statusUserStatusSuspended => 'Suspended';

  @override
  String get statusUserStatusLocked => 'Locked';

  @override
  String get statusUserStatusPending => 'Pending';

  @override
  String get statusUserStatusBlocked => 'Blocked';

  @override
  String get statusRecordVerificationUnconfirmed => 'Unconfirmed';

  @override
  String get statusRecordVerificationProvisional => 'Provisional';

  @override
  String get statusRecordVerificationDifferential => 'Possible diagnosis';

  @override
  String get statusRecordVerificationConfirmed => 'Confirmed';

  @override
  String get statusRecordVerificationRefuted => 'Ruled out';

  @override
  String get statusRecordVerificationEnteredInError => 'Entered in error';

  @override
  String get statusAppointmentStatusProposed => 'Proposed';

  @override
  String get statusAppointmentStatusPending => 'Pending';

  @override
  String get statusAppointmentStatusBooked => 'Booked';

  @override
  String get statusAppointmentStatusArrived => 'Arrived';

  @override
  String get statusAppointmentStatusFulfilled => 'Completed';

  @override
  String get statusAppointmentStatusCancelled => 'Cancelled';

  @override
  String get statusAppointmentStatusNoshow => 'Did not attend';

  @override
  String get statusAppointmentStatusEnteredInError => 'Entered in error';

  @override
  String get statusSyncStatusPending => 'Waiting to sync';

  @override
  String get statusSyncStatusProcessing => 'Syncing';

  @override
  String get statusSyncStatusSynced => 'Synced';

  @override
  String get statusSyncStatusFailed => 'Sync failed';

  @override
  String get otpPageTitle => 'Account Verification';

  @override
  String get otpPageHeading => 'Enter 6-Digit Code';

  @override
  String get otpVerify => 'Verify & Activate Account';

  @override
  String get otpIncomplete =>
      'Please enter all 6 digits of the verification code.';

  @override
  String get otpBack => 'Back to Login';

  @override
  String get otpResend => 'Resend Code';

  @override
  String otpResendCountdown(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get wrongPortalMobile =>
      'Use the organization portal at healthdastaan.com or the admin portal at admin.healthdastaan.com, as appropriate for your account.';

  @override
  String get plannedUnavailable => 'Planned – not available yet';

  @override
  String get assessmentNotSaved => 'Not saved';

  @override
  String get mentalHealthPersistence => 'Saving mental health assessments';

  @override
  String get systemNotice => 'System notice';

  @override
  String get loadingContent => 'Loading content';

  @override
  String get switchToLightMode => 'Switch to light theme';

  @override
  String get switchToDarkMode => 'Switch to dark theme';

  @override
  String get openNavigationMenu => 'Open navigation menu';

  @override
  String get assessmentPhq1 => 'Little interest or pleasure in doing things?';

  @override
  String get assessmentPhq2 => 'Feeling down, depressed, or hopeless?';

  @override
  String get assessmentPhq3 =>
      'Trouble falling or staying asleep, or sleeping too much?';

  @override
  String get assessmentPhq4 => 'Feeling tired or having little energy?';

  @override
  String get assessmentPhq5 => 'Poor appetite or overeating?';

  @override
  String get assessmentPhq6 =>
      'Feeling bad about yourself — or that you are a failure or have let yourself or your family down?';

  @override
  String get assessmentPhq7 =>
      'Trouble concentrating on things, such as reading the newspaper or watching television?';

  @override
  String get assessmentPhq8 =>
      'Moving or speaking so slowly that other people could have noticed? Or the opposite — being so fidgety or restless that you have been moving around a lot more than usual?';

  @override
  String get assessmentPhq9 =>
      'Thoughts that you would be better off dead, or of hurting yourself in some way?';

  @override
  String get assessmentGad1 => 'Feeling nervous, anxious, or on edge?';

  @override
  String get assessmentGad2 => 'Not being able to stop or control worrying?';

  @override
  String get assessmentGad3 => 'Worrying too much about different things?';

  @override
  String get assessmentGad4 => 'Trouble relaxing?';

  @override
  String get assessmentGad5 =>
      'Being so restless that it is hard to sit still?';

  @override
  String get assessmentGad6 => 'Becoming easily annoyed or irritable?';

  @override
  String get assessmentGad7 =>
      'Feeling afraid, as if something awful might happen?';

  @override
  String get assessmentFrequency1 => 'Not at all (0)';

  @override
  String get assessmentFrequency2 => 'Several days (1)';

  @override
  String get assessmentFrequency3 => 'More than half the days (2)';

  @override
  String get assessmentFrequency4 => 'Nearly every day (3)';

  @override
  String get mentalCrisisLine => '24/7 Crisis Support Line';

  @override
  String get mentalCrisisAdvice =>
      'Need urgent support? Call Umang Helpline 0800-22444 or 1122.';

  @override
  String get mentalScreeningsTitle =>
      'Affective Wellness & Clinical Screenings';

  @override
  String get mentalScreeningsDescription =>
      'Standardized clinical questionnaires (PHQ-9 & GAD-7) designed to track mood trends and support early intervention.';

  @override
  String get mentalAssessmentTools => 'Clinical Assessment Tools';

  @override
  String get mentalAssessmentSubtitle =>
      'Validated psychological evaluation surveys';

  @override
  String get mentalPhqTitle => 'PHQ-9 Depression Scale';

  @override
  String get mentalGadTitle => 'GAD-7 Anxiety Scale';

  @override
  String get mentalPhqDescription =>
      'Evaluates interest, energy, sleep, and mood severity over the past 2 weeks.';

  @override
  String get mentalGadDescription =>
      'Measures nervousness, worry, restlessness, and anxiety over the past 2 weeks.';

  @override
  String get mentalPhqStart => 'Start PHQ-9 Assessment';

  @override
  String get mentalGadStart => 'Start GAD-7 Assessment';

  @override
  String get mentalPhqAssessment => 'PHQ-9 Assessment';

  @override
  String get mentalGadAssessment => 'GAD-7 Assessment';

  @override
  String get mentalFrequencyPrompt =>
      'Over the last 2 weeks, how often have you been bothered by:';

  @override
  String get mentalBack => 'Back';

  @override
  String get mentalComplete => 'Complete Assessment';

  @override
  String get mentalContinue => 'Continue';

  @override
  String get mentalPhqResults => 'PHQ-9 Screening Results';

  @override
  String get mentalGadResults => 'GAD-7 Screening Results';

  @override
  String get mentalClinicalClassification => 'Clinical Classification:';

  @override
  String get mentalEducationalNote =>
      'Note: This automated screening is an educational self-check and does not replace formal clinical diagnosis by a licensed psychiatrist or psychologist.';

  @override
  String get mentalReturn => 'Return to Portal';

  @override
  String get mentalRetake => 'Retake Assessment';

  @override
  String mentalTotalScore(int score) {
    return 'Total score: $score';
  }

  @override
  String get onboardingRecordTitle => 'Your Health Record, Always With You';

  @override
  String get onboardingRecordDescription =>
      'Keep all your medical history, vitals, and diagnostic lab reports in one secure place.';

  @override
  String get onboardingRecordBadge => 'UNIFIED PHR';

  @override
  String get onboardingConsentTitle => 'Share With Consent';

  @override
  String get onboardingConsentDescription =>
      'Choose who can access your personal health record.';

  @override
  String get onboardingConsentBadge => 'PRIVACY';

  @override
  String get onboardingMentalTitle => 'Mental Health Support';

  @override
  String get onboardingMentalDescription =>
      'Use the available self-assessments. Saving results is planned.';

  @override
  String get onboardingMentalBadge => 'MENTAL HEALTH';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get Started';

  @override
  String get splashInitializing => 'Initializing Secure Keystore...';

  @override
  String get splashChecking => 'Verifying Encryption & Tokens...';

  @override
  String get splashPreparing => 'Preparing Clinical Environment...';

  @override
  String get splashSubtitle => 'Personal health record and mental health';

  @override
  String get auditTitle => 'Access Audit Trail';

  @override
  String get auditAll => 'All Activity';

  @override
  String get auditGranted => 'Granted';

  @override
  String get auditDenied => 'Denied';

  @override
  String get auditEmpty => 'No access activity yet';

  @override
  String get auditEmptyHint =>
      'Access activity will appear here when available.';

  @override
  String get auditConsentGranted => 'Consent granted';

  @override
  String get auditConsentWithdrawn => 'Consent withdrawn';

  @override
  String get auditAccessChecked => 'Access checked';

  @override
  String get auditRecordRead => 'Health record accessed';

  @override
  String get auditOther => 'Access activity';

  @override
  String auditPakistanTime(String date) {
    return '$date PKT';
  }

  @override
  String get drawerEndSession => 'End Session';

  @override
  String get drawerCancel => 'Cancel';

  @override
  String get drawerSignOut => 'Sign Out';

  @override
  String get drawerSignIn => 'Sign In';

  @override
  String get drawerSignOutConfirm =>
      'Are you sure you want to sign out? All cached encrypted session tokens will be purged.';

  @override
  String get drawerGuest => 'GUEST';

  @override
  String get drawerDualRole => 'PATIENT & DOCTOR';

  @override
  String get drawerPractitioner => 'HEALTHCARE PRACTITIONER';

  @override
  String get drawerPatient => 'PATIENT';

  @override
  String get drawerGuestSignIn => 'Sign in for full access';

  @override
  String get drawerConsent => 'Consent & Privacy';

  @override
  String get drawerReceivedConsent => 'Received Patient Consents';

  @override
  String get drawerDoctorCredentials => 'Doctor Credentials';

  @override
  String get drawerPreferences => 'PREFERENCES & SYSTEM';

  @override
  String get mentalPhqLength => '9 Questions • 2 Mins';

  @override
  String get mentalGadLength => '7 Questions • 2 Mins';

  @override
  String get unrecordedBloodType => 'Not recorded';

  @override
  String get healthOverview => 'Health Overview';

  @override
  String get bloodTypeLabel => 'Blood Type';

  @override
  String get activeIdentifiers => 'Active Identifiers';

  @override
  String get recentVitalsEmpty => 'No vitals recorded yet';

  @override
  String get recentVitalsHint => 'Log a vital sign to see it here.';

  @override
  String get homeMorning => 'Good Morning';

  @override
  String get homeAfternoon => 'Good Afternoon';

  @override
  String get homeEvening => 'Good Evening';

  @override
  String get homePatient => 'Patient';

  @override
  String get homePatientProfile => 'Patient Profile';

  @override
  String get homeSubtitle => 'Your health summary & daily wellness portal';

  @override
  String get homeConsentHint =>
      'Inspect records authorized by patients for care coordination';

  @override
  String get viewAll => 'View All';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeQuickActionsHint => 'Key healthcare services & record access';

  @override
  String get homeFindDoctors => 'Find doctors';

  @override
  String get homeWellness => 'Wellness portal';

  @override
  String get homeRecords => 'Health Records';

  @override
  String get homeMyConsent => 'My Consent';

  @override
  String get homePrivacySharing => 'Privacy & Sharing';

  @override
  String get homeRecentActivity => 'Recent Activity';

  @override
  String get homeLatestVitals => 'Latest physiological readings';

  @override
  String get bookFhirTitle => 'FHIR R4 Bundle Export';

  @override
  String get bookClose => 'Close';

  @override
  String get bookAddRecord => 'Add Clinical Record';

  @override
  String get bookVitalExamples =>
      'Heart rate, Blood Pressure, SpO2, Temperature, Glucose';

  @override
  String get bookUploadReport => 'Upload Medical Report';

  @override
  String get bookUploadHint =>
      'Upload lab test PDF, JPEG scan, or clinical report attachment';

  @override
  String get bookRecordDiagnosis => 'Record Diagnosis / Condition';

  @override
  String get bookDiagnosisHint =>
      'View or add diagnostic conditions and clinical status';

  @override
  String get bookEmergencyContacts => 'Emergency Contacts (ICE)';

  @override
  String get bookFhirAction => 'Export FHIR R4 Bundle';

  @override
  String get bookProfileDetails => 'Patient Profile & Identifiers';

  @override
  String get bookOverview => 'Overview';

  @override
  String get bookDiagnoses => 'Diagnoses';

  @override
  String get bookReports => 'Reports';

  @override
  String get bookFullList => 'Full List';

  @override
  String get bookEmptyConditions =>
      'No active conditions or diagnoses recorded.';

  @override
  String get bookFullLibrary => 'Full Library';

  @override
  String get bookEmptyDocuments => 'No clinical documents uploaded yet.';

  @override
  String homeGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String homeIdentifierCount(int count) {
    return '$count Registered';
  }

  @override
  String bookBloodAndIds(String bloodType, int count) {
    return 'Blood type: $bloodType • Identifiers: $count';
  }

  @override
  String get mobileResetAccountPassword => 'Reset Account Password';

  @override
  String get mobileEmailPhoneOrCnic => 'Email, phone or CNIC';

  @override
  String get mobileSendVerificationCode => 'Send Verification Code';

  @override
  String get mobileBackToLogin => 'Back to Login';

  @override
  String get mobileAccountRestricted => 'Account Restricted';

  @override
  String get mobileDismiss => 'Dismiss';

  @override
  String get mobileContactSupport => 'Contact Support';

  @override
  String get mobileWebPortalAccessRequired => 'Web Portal Access Required';

  @override
  String get mobileUnderstood => 'Understood';

  @override
  String get mobileVerifyOtp => 'Verify OTP';

  @override
  String get mobilePassword => 'Password';

  @override
  String get mobileSignIn => 'Sign In';

  @override
  String get mobilePractitionerRegistration => 'Doctor registration';

  @override
  String get mobileLicense => 'License';

  @override
  String get mobileProfile => 'Profile';

  @override
  String get mobileSecurity => 'Security';

  @override
  String get mobileCouncilRegistrationNumberRequired =>
      'Council Registration Number *';

  @override
  String get mobilePractitionerSpecialtyRequired => 'Doctor specialty *';

  @override
  String get mobileAuthority => 'Authority';

  @override
  String get mobileCountry => 'Country';

  @override
  String get mobileNextPractitionerProfile => 'Continue to Doctor profile';

  @override
  String get mobileFirstNameRequired => 'First Name *';

  @override
  String get mobileLastNameRequired => 'Last Name *';

  @override
  String get mobileQualificationsOptional => 'Qualifications (Optional)';

  @override
  String get mobileEGMbbsFcpsCardiology => 'e.g. MBBS, FCPS Cardiology';

  @override
  String get mobileClinicalBioOptional => 'Clinical Bio (Optional)';

  @override
  String get mobileBriefSummaryOfClinicalExpertise =>
      'Brief summary of clinical expertise';

  @override
  String get mobileBack => 'Back';

  @override
  String get mobileNextAccountSecurity => 'Next: Account Security';

  @override
  String get mobileMobilePhone => 'Mobile Phone';

  @override
  String get mobileEmailAddress => 'Email Address';

  @override
  String get mobilePasswordRequired => 'Password *';

  @override
  String get mobileEnterPasswordForYourAccount =>
      'Enter password for your account';

  @override
  String get mobileConfirmPasswordRequired => 'Confirm Password *';

  @override
  String get mobileSubmitDoctorCredentialing => 'Submit Doctor Credentialing';

  @override
  String get mobilePatientRegistration => 'Patient Registration';

  @override
  String get mobilePersonal => 'Personal';

  @override
  String get mobileContact => 'Contact';

  @override
  String get mobileDateOfBirthRequired => 'Date of Birth *';

  @override
  String get mobileGenderRequired => 'Gender *';

  @override
  String get mobileNextContactIdentity => 'Next: Contact & Identity';

  @override
  String get mobileNationalityRequired => 'Nationality *';

  @override
  String get mobileMobilePhoneNumber => 'Mobile Phone Number';

  @override
  String get mobileNextSecurityTerms => 'Next: Security & Terms';

  @override
  String get mobileEnterAccountPassword => 'Enter account password';

  @override
  String get mobileCreatePatientAccount => 'Create Patient Account';

  @override
  String get mobileNewPassword => 'New Password';

  @override
  String get mobileNewPasswordRequired => 'New Password *';

  @override
  String get mobileUpdatePassword => 'Update Password';

  @override
  String
  get mobileRevokingThisConsentPolicyWillImmediatelyTerminatePractitionerAccessAndTriggerThePurgeOfVectorEmbeddingsTiedToThisConsent =>
      'Revoking this consent policy will immediately terminate practitioner access and trigger the purge of vector embeddings tied to this consent.';

  @override
  String get mobileReasonForWithdrawalOptional =>
      'Reason for Withdrawal (Optional)';

  @override
  String get mobileEGConsultationCompleted => 'e.g. Consultation completed';

  @override
  String get mobileKeepActive => 'Keep Active';

  @override
  String get mobileConfirmWithdrawal => 'Confirm Withdrawal';

  @override
  String get mobileConsentPolicyDetail => 'Consent Policy Detail';

  @override
  String get mobileClinicalDataScope => 'Clinical Data Scope';

  @override
  String get mobileMedicalPurpose => 'Medical Purpose';

  @override
  String get mobilePeriodStart => 'Period Start';

  @override
  String get mobilePeriodEnd => 'Period End';

  @override
  String get mobileGrantedAt => 'Granted At';

  @override
  String get mobileBackToConsentsList => 'Back to Consents List';

  @override
  String get mobileEnterOrganizationId => 'Enter Organization ID';

  @override
  String get mobileVerifiedOrganizationUuid => 'Verified Organization UUID';

  @override
  String get mobileCancel => 'Cancel';

  @override
  String get mobileSelect => 'Select';

  @override
  String get mobileSearchByDoctorNameOrSpecialty =>
      'Search by Doctor name or specialty...';

  @override
  String get mobileGrantNewAccessConsent => 'Grant New Access Consent';

  @override
  String get mobileAccessType => 'Access Type';

  @override
  String get mobileAuthorizedPurpose => 'Authorized Purpose';

  @override
  String get mobileConsentExpiryDate => 'Consent Expiry Date';

  @override
  String get mobileConsentAuthorizationNotesOptional =>
      'Consent Authorization Notes (Optional)';

  @override
  String get mobileEGConsentGrantedForOngoingCardiologyConsultation =>
      'e.g. Consent granted for ongoing cardiology consultation.';

  @override
  String get mobileAuthorizeGrantConsent => 'Authorize & Grant Consent';

  @override
  String get mobileConsentPrivacyGovernance => 'Consent & Privacy Governance';

  @override
  String get mobileViewAccessAuditLog => 'View Access Audit Log';

  @override
  String get mobileGrantNewAccess => 'Grant New Access';

  @override
  String get mobileAllConsents => 'All Consents';

  @override
  String get mobileActive => 'Active';

  @override
  String get mobileWithdrawn => 'Withdrawn';

  @override
  String get mobileExpired => 'Expired';

  @override
  String get mobileRevokeAccess => 'Revoke Access';

  @override
  String get mobileEGCareCompleted => 'e.g. Care completed';

  @override
  String get mobileReceivedPatientConsents => 'Received Patient Consents';

  @override
  String get mobileSharedPatients => 'Shared Patients';

  @override
  String get mobileActiveConsents => 'Active Consents';

  @override
  String get mobileAllReceived => 'All Received';

  @override
  String get mobileNoReceivedConsentsFound => 'No Received Consents Found';

  @override
  String
  get mobilePatientsWhoAuthorizeDataAccessWillAppearHereInYourCarePortal =>
      'Patients who authorize data access will appear here in your care portal.';

  @override
  String get mobileNoSharedPatients => 'No Shared Patients';

  @override
  String get mobilePatientsWhoGrantYouActiveClinicalConsentWillAppearHere =>
      'Patients who grant you active clinical consent will appear here.';

  @override
  String get mobileNoConsentedRecords => 'No Consented Records';

  @override
  String get mobileNoClinicalRecordsAreAvailableWithinTheConsentedDataTypes =>
      'No clinical records are available within the consented data types.';

  @override
  String get mobileSearchVerifiedDoctorsByNameOrSpecialty =>
      'Search verified doctors by name or specialty...';

  @override
  String get mobileNoVerifiedDoctorsFound => 'No Verified Doctors Found';

  @override
  String get mobileApprovedPractitionersWillAppearHereOnceVerified =>
      'Approved practitioners will appear here once verified.';

  @override
  String get mobileGrantConsent => 'Grant Consent';

  @override
  String
  get mobileAreYouSureYouWantToEndYourCurrentSessionAllEncryptedTokensWillBeClearedFromThisDevice =>
      'Are you sure you want to end your current session? All encrypted tokens will be cleared from this device.';

  @override
  String get mobileSignOut => 'Sign Out';

  @override
  String get mobilePatientDemographicsCnic => 'Patient Demographics & CNIC';

  @override
  String get mobileManageFullNameBloodTypeAndPakistaniCnicCredentials =>
      'Manage full name, blood type, and Pakistani CNIC credentials';

  @override
  String get mobileManageDataSharingConsentsGivenToDoctorsAndInstitutions =>
      'Manage data sharing consents given to doctors and institutions';

  @override
  String get mobileInspectForensicTransparencyLogOfWhoAccessedYourRecords =>
      'Inspect forensic transparency log of who accessed your records';

  @override
  String get mobileManageEmergencyContactsIncludedInYourFhirProfile =>
      'Manage emergency contacts included in your FHIR profile';

  @override
  String get mobileEndClinicalSessionSignOut =>
      'End Clinical Session (Sign Out)';

  @override
  String get mobileRecordAllergyIntolerance => 'Record Allergy / Intolerance';

  @override
  String get mobileSubstanceEGPenicillin => 'Substance (e.g. Penicillin)';

  @override
  String get mobileSnomedCode => 'SNOMED / Code';

  @override
  String get mobileCategory => 'Category';

  @override
  String get mobileType => 'Type';

  @override
  String get mobileCriticality => 'Criticality';

  @override
  String get mobileSeverity => 'Severity';

  @override
  String get mobileReactionOptional => 'Reaction (optional)';

  @override
  String get mobileSave => 'Save';

  @override
  String get mobileAllergiesIntolerances => 'Allergies & Intolerances';

  @override
  String get mobileAddAllergy => 'Add Allergy';

  @override
  String get mobileNoKnownAllergies => 'No Known Allergies';

  @override
  String get mobileNoActiveClinicalAllergiesOrDrugIntolerancesRecorded =>
      'No active clinical allergies or drug intolerances recorded.';

  @override
  String get mobileConditionsDiagnoses => 'Conditions & Diagnoses';

  @override
  String get mobileConditionNameDiagnosisRequired =>
      'Condition Name / Diagnosis *';

  @override
  String get mobileEGType2DiabetesMellitusEssentialHypertension =>
      'e.g. Type 2 Diabetes Mellitus, Essential Hypertension';

  @override
  String get mobileSnomedCtIcdCode => 'SNOMED CT / ICD Code';

  @override
  String get mobileSaveDiagnosisCondition => 'Save Diagnosis Condition';

  @override
  String get mobileNoDiagnosesRecorded => 'No Diagnoses Recorded';

  @override
  String get mobileNoActiveClinicalConditionsRecordedInYourHealthRecord =>
      'No active clinical conditions recorded in your health record.';

  @override
  String get mobileAddDiagnosis => 'Add Diagnosis';

  @override
  String get mobileFullName => 'Full Name';

  @override
  String get mobileRelationshipEGSpouseParent =>
      'Relationship (e.g. spouse, parent)';

  @override
  String get mobilePhone923001234567 => 'Phone (+923001234567)';

  @override
  String get mobileRemoveEmergencyContact => 'Remove Emergency Contact';

  @override
  String get mobileRemove => 'Remove';

  @override
  String get mobileAddContact => 'Add Contact';

  @override
  String get mobileNoEmergencyContacts => 'No Emergency Contacts';

  @override
  String
  get mobileAddATrustedFamilyMemberOrEmergencyContactForYourIceFhirProfile =>
      'Add a trusted family member or emergency contact for your ICE & FHIR profile.';

  @override
  String get mobileEditContact => 'Edit contact';

  @override
  String get mobileRemoveContact => 'Remove contact';

  @override
  String get mobileMedicalDocumentsReports => 'Medical Documents & Reports';

  @override
  String get mobileNoDocumentsUploaded => 'No Documents Uploaded';

  @override
  String get mobileUploadLabTestPdfsJpegScansOrDischargeSummaries =>
      'Upload lab test PDFs, JPEG scans, or discharge summaries.';

  @override
  String get mobileUploadReport => 'Upload Report';

  @override
  String get mobileDocumentTypeRequired => 'Document Type *';

  @override
  String get mobileDescriptionNotesOptional => 'Description / Notes (Optional)';

  @override
  String get mobileEGCompleteBloodCountCbcFromDiagnosticLab =>
      'e.g. Complete Blood Count (CBC) from Diagnostic Lab';

  @override
  String get mobileUploadDocumentToCloudStorage =>
      'Upload Document to Cloud Storage';

  @override
  String get mobileLogSelfReportedMedication => 'Log Self-Reported Medication';

  @override
  String get mobileMedicationNameEGMetformin500mg =>
      'Medication Name (e.g. Metformin 500mg)';

  @override
  String get mobileRxnormMedicationCode => 'RxNorm / Medication Code';

  @override
  String get mobileDosageScheduleOptional => 'Dosage / Schedule (optional)';

  @override
  String get mobileMyMedications => 'My Medications';

  @override
  String get mobileLogMedication => 'Log Medication';

  @override
  String get mobileNoActiveMedications => 'No Active Medications';

  @override
  String get mobileYourPrescribedMedicationRequestsWillBeDisplayedHere =>
      'Your prescribed medication requests will be displayed here.';

  @override
  String get mobileSystolicRequired => 'Systolic *';

  @override
  String get mobileDiastolicRequired => 'Diastolic *';

  @override
  String get mobileMeasurementValueRequired => 'Measurement Value *';

  @override
  String get mobileSaveVitalReading => 'Save Vital Reading';

  @override
  String get mobileVitalsLabFindings => 'Vitals & Lab Findings';

  @override
  String get mobileAllObservations => 'All Observations';

  @override
  String get mobileVitalSigns => 'Vital Signs';

  @override
  String get mobileLabFindings => 'Lab Findings';

  @override
  String get mobileNoObservationsRecorded => 'No Observations Recorded';

  @override
  String get mobileLogYourFirstHeartRateBloodPressureOrLabFinding =>
      'Log your first heart rate, blood pressure, or lab finding.';

  @override
  String get mobileLogVitalReading => 'Log Vital Reading';

  @override
  String get mobileLogVital => 'Log Vital';

  @override
  String get mobilePatientDemographics => 'Patient Demographics';

  @override
  String get mobileFirstName => 'First Name';

  @override
  String get mobileLastName => 'Last Name';

  @override
  String
  get mobileMobileNumberIsTiedToYourAccountLoginAndCannotBeAlteredFromDemographicRecords =>
      'Mobile number is tied to your account login and cannot be altered from demographic records.';

  @override
  String get mobileGender => 'Gender';

  @override
  String get mobileCnicVerified => 'CNIC Verified';

  @override
  String get mobileSaveProfileChanges => 'Save Profile Changes';

  @override
  String
  get mobileIfThisAccountCanBeRecoveredAVerificationCodeWillArriveThroughItsVerifiedContact =>
      'If this account can be recovered, a verification code will arrive through its verified contact.';

  @override
  String get mobileForgotPassword => 'Forgot Password';

  @override
  String
  get mobileEnterYourRegisteredEmailAddressOrMobileNumberWeWillSendYouA6DigitVerificationCode =>
      'Enter your registered email address or mobile number. We will send you a 6-digit verification code.';

  @override
  String get mobilePleaseContactSupportAtSupportHealthdastaanCom =>
      'Please contact support at support@healthdastaan.com';

  @override
  String get mobileAuthenticationVerifiedWelcomeToHealthdastaan =>
      'Authentication verified. Welcome to HealthDastaan!';

  @override
  String get mobileClinicalAuthentication => 'Clinical Authentication';

  @override
  String get mobileSecureAccessForPatientsAndHealthcarePractitioners =>
      'Secure access for patients and doctors.';

  @override
  String get mobileForgotPasswordQuestion => 'Forgot Password?';

  @override
  String get mobile5ConsecutiveFailedAttemptsLockAccountFor15Minutes =>
      '5 consecutive failed attempts lock account for 15 minutes.';

  @override
  String get mobileRegisterAsPatient => 'Register as Patient';

  @override
  String get mobileRegisterAsDoctor => 'Register as Doctor';

  @override
  String get mobileMedicalLicenseSpecialty => 'Medical License & Specialty';

  @override
  String get mobilePakistan => 'Pakistan';

  @override
  String get mobileUae => 'UAE';

  @override
  String get mobileSaudiArabia => 'Saudi Arabia';

  @override
  String get mobileUk => 'UK';

  @override
  String get mobileUsa => 'USA';

  @override
  String get mobilePersonalProfileQualifications =>
      'Personal Profile & Qualifications';

  @override
  String get mobileSecurityCredentialsTerms => 'Security Credentials & Terms';

  @override
  String
  get mobileICertifyThatMyMedicalRegistrationCredentialsAreActiveAndAccurateUnderPmdcRegulations =>
      'I certify that my medical registration credentials are active and accurate under PMDC regulations.';

  @override
  String get mobilePersonalDetails => 'Personal Details';

  @override
  String get mobileMale => 'Male';

  @override
  String get mobileFemale => 'Female';

  @override
  String get mobileOther => 'Other';

  @override
  String get mobileContactNationalIdentity => 'Contact & National Identity';

  @override
  String
  get mobileIfYouAlreadyHaveAHealthdastaanAccountEnterYourRegisteredEmailPhoneHere =>
      'If you already have a HealthDastaan account, enter your registered Email/Phone here.';

  @override
  String get mobilePakistanPk => 'Pakistan (PK)';

  @override
  String get mobileUnitedArabEmiratesAe => 'United Arab Emirates (AE)';

  @override
  String get mobileSaudiArabiaSa => 'Saudi Arabia (SA)';

  @override
  String get mobileUnitedKingdomGb => 'United Kingdom (GB)';

  @override
  String get mobileUnitedStatesUs => 'United States (US)';

  @override
  String get mobileSecurityConsent => 'Security & Consent';

  @override
  String
  get mobileEnterYourPasswordOrExistingAccountPasswordIfLinkingAnExistingAccount =>
      'Enter your password (or existing account password if linking an existing account).';

  @override
  String
  get mobileIAcknowledgeDataPrivacyTermsAndGrantHealthdastaanPermissionToManageMyClinicalHealthRecord =>
      'I acknowledge data privacy terms and grant HealthDastaan permission to manage my clinical health record.';

  @override
  String get mobilePasswordResetSuccessfullyPleaseLogInWithYourNewCredentials =>
      'Password reset successfully! Please log in with your new credentials.';

  @override
  String get mobileSetNewPassword => 'Set New Password';

  @override
  String get mobileEnterThe6DigitResetCodeSentTo =>
      'Enter the 6-digit reset code sent to:';

  @override
  String get mobileWithdrawConsentAccessQuestion => 'Withdraw Consent Access?';

  @override
  String get mobileConsentPolicyWithdrawnAndVectorEmbeddingsPurged =>
      'Consent policy withdrawn and vector embeddings purged.';

  @override
  String get mobileAuthorizationParameters => 'Authorization Parameters';

  @override
  String get mobileAuthorizationNotes => 'Authorization Notes';

  @override
  String get mobileWithdrawalReason => 'Withdrawal Reason';

  @override
  String get mobileSelectApprovedDoctor => 'Select Approved Doctor';

  @override
  String get mobileNoApprovedPractitionersFound =>
      'No approved practitioners found.';

  @override
  String get mobileConsentPolicyGrantedSuccessfully =>
      'Consent policy granted successfully.';

  @override
  String get mobilePatientPrivacyAuthorization =>
      'Patient Privacy Authorization';

  @override
  String get mobileServerEnforcedAccessBoundaryWithCryptographicAuditing =>
      'Server-enforced access boundary with cryptographic auditing';

  @override
  String get mobileTargetGranteeType => 'Target Grantee Type';

  @override
  String get mobilePractitioner => 'Practitioner';

  @override
  String get mobileInstitutionFacility => 'Institution / Facility';

  @override
  String get mobileAllClinicalRecords => 'All Clinical Records';

  @override
  String get mobileVitalSignsTelemetry => 'Vital Signs & Telemetry';

  @override
  String get mobileDiagnosesActiveConditions => 'Diagnoses & Active Conditions';

  @override
  String get mobileMedications => 'Medications';

  @override
  String get mobileLaboratoryDiagnosticReports =>
      'Laboratory Diagnostic Reports';

  @override
  String get mobileClinicalAttachments => 'Clinical Attachments';

  @override
  String get mobileMentalHealthScreening => 'Mental Health Screening';

  @override
  String get mobileReadOnlyViewRecords => 'Read Only (View Records)';

  @override
  String get mobileWriteSubmitClinicRecords => 'Write (Submit Clinic Records)';

  @override
  String get mobileMedicalTreatment => 'Medical Treatment';

  @override
  String get mobileCareTeamCoordination => 'Care Team Coordination';

  @override
  String get mobileAiDiagnosticRecommendation => 'AI Diagnostic Recommendation';

  @override
  String get mobileEmergencyAccess => 'Emergency Access';

  @override
  String get mobileNoConsentsGrantedYet => 'No Consents Granted Yet';

  @override
  String
  get mobileYouHoldAbsoluteControlOverYourHealthRecordsGrantAccessToTrustedDoctorsOrHealthcareFacilitiesWhenYouNeedMedicalCare =>
      'You hold absolute control over your health records. Grant access to trusted doctors or healthcare facilities when you need medical care.';

  @override
  String get mobileFailedToLoadConsents => 'Failed to load consents';

  @override
  String get mobileRevokeAccessConsentQuestion => 'Revoke Access Consent?';

  @override
  String get mobileAccessConsentRevoked => 'Access consent revoked.';

  @override
  String get mobileLatestVitals => 'Latest Vitals';

  @override
  String get mobileAllergies => 'Allergies';

  @override
  String get mobileActiveConditions => 'Active Conditions';

  @override
  String get mobileNationalIdCnic => 'National ID (CNIC)';

  @override
  String get mobilePractitionerClinicalPortal => 'Practitioner Clinical Portal';

  @override
  String get mobileActivePrivileges => 'Active Privileges';

  @override
  String
  get mobileAccessLongitudinalPatientRecordsElectronicPrescriptionsAndTeleconsultationSessions =>
      'Access longitudinal patient records, electronic prescriptions, and teleconsultation sessions.';

  @override
  String get mobileAreYouAHealthcareProviderQuestion =>
      'Are you a Healthcare Provider?';

  @override
  String
  get mobileLinkYourMedicalLicenseToUnlockDoctorToolsOnYourUnifiedLogin =>
      'Link your medical license to unlock Doctor tools on your unified login.';

  @override
  String get mobileGuestUnauthenticated => 'Guest / Unauthenticated';

  @override
  String get mobileSignInToSyncMedicalRecordsTelemetry =>
      'Sign in to sync medical records & telemetry.';

  @override
  String get mobileThemeAppearance => 'Theme Appearance';

  @override
  String get mobileSelectClinicalVitalityAppearanceMode =>
      'Select Clinical Vitality appearance mode';

  @override
  String get mobileLight => 'Light';

  @override
  String get mobileDark => 'Dark';

  @override
  String get mobileSystem => 'System';

  @override
  String get mobileMedication => 'Medication';

  @override
  String get mobileFood => 'Food';

  @override
  String get mobileEnvironment => 'Environment';

  @override
  String get mobileBiologic => 'Biologic';

  @override
  String get mobileAllergy => 'Allergy';

  @override
  String get mobileIntolerance => 'Intolerance';

  @override
  String get mobileHigh => 'High';

  @override
  String get mobileLow => 'Low';

  @override
  String get mobileUnableToAssess => 'Unable to Assess';

  @override
  String get mobileMild => 'Mild';

  @override
  String get mobileModerate => 'Moderate';

  @override
  String get mobileSevere => 'Severe';

  @override
  String get mobileClinicalConditionAddedSuccessfully =>
      'Clinical condition added successfully!';

  @override
  String get mobileRecordNewConditionDiagnosis =>
      'Record New Condition / Diagnosis';

  @override
  String get mobileDocumentUploadedSuccessfullyToCloudflareR2Storage =>
      'Document uploaded successfully to Cloudflare R2 storage!';

  @override
  String get mobileClinicalFileUpload => 'Clinical File Upload';

  @override
  String
  get mobileMaxFileSize5mbSupportedFormatsPdfPdfJpegPngBinaryMagicBytesAndSha256IntegrityChecksEnforced =>
      'Max file size: 5MB. Supported formats: PDF (%PDF), JPEG, PNG. Binary magic bytes and SHA-256 integrity checks enforced.';

  @override
  String get mobileDocumentInformation => 'Document Information';

  @override
  String get mobileLabReport => 'Lab Report';

  @override
  String get mobilePrescriptionOrder => 'Prescription / Order';

  @override
  String get mobileImagingRadiology => 'Imaging / Radiology';

  @override
  String get mobileDischargeSummary => 'Discharge Summary';

  @override
  String get mobileReferralLetter => 'Referral Letter';

  @override
  String get mobileClinicalNote => 'Clinical Note';

  @override
  String get mobileVaccinationRecord => 'Vaccination Record';

  @override
  String get mobileOtherClinicalRecord => 'Other Clinical Record';

  @override
  String get mobileVitalSignReadingRecordedSuccessfully =>
      'Vital sign reading recorded successfully!';

  @override
  String get mobileSelectVitalSignType => 'Select Vital Sign Type';

  @override
  String get mobileHeartRateBpm => 'Heart Rate (bpm)';

  @override
  String get mobileBloodPressureMmhg => 'Blood Pressure (mmHg)';

  @override
  String get mobileOxygenSaturationSpo2 => 'Oxygen Saturation SpO2 (%)';

  @override
  String get mobileBodyTemperatureC => 'Body Temperature (°C)';

  @override
  String get mobileBloodGlucoseMgDl => 'Blood Glucose (mg/dL)';

  @override
  String get mobileWeightKg => 'Weight (kg)';

  @override
  String get mobileHeightCm => 'Height (cm)';

  @override
  String get mobileMeasurementInput => 'Measurement Input';

  @override
  String get mobileNoChangesDetectedInDemographics =>
      'No changes detected in demographics.';

  @override
  String get mobilePatientProfileUpdatedSuccessfully =>
      'Patient profile updated successfully!';

  @override
  String get mobileClinicalDemographics => 'Clinical Demographics';

  @override
  String get mobileNationalIdentifiersCnic => 'National Identifiers (CNIC)';

  @override
  String get mobilePakistaniCnic => 'PAKISTANI CNIC';

  @override
  String get clinicalInactive => 'Inactive';

  @override
  String get clinicalResolved => 'Resolved';

  @override
  String get clinicalRemission => 'In remission';

  @override
  String get clinicalRecurrence => 'Recurrence';

  @override
  String get clinicalRelapse => 'Relapse';

  @override
  String get clinicalCompleted => 'Completed';

  @override
  String get clinicalStopped => 'Stopped';

  @override
  String get clinicalOnHold => 'On hold';

  @override
  String get clinicalDraft => 'Draft';

  @override
  String get clinicalCancelled => 'Cancelled';

  @override
  String get clinicalEnteredInError => 'Entered in error';

  @override
  String get serviceDevelopment => 'Development';

  @override
  String get serviceStaging => 'Staging';

  @override
  String get serviceProduction => 'Production';

  @override
  String get statusRefreshed => 'System status refreshed.';

  @override
  String get recordPatientSummary => 'Patient Summary';

  @override
  String get recordClearSearch => 'Clear search';

  @override
  String get recordSearchNoResults => 'No results match your search.';

  @override
  String get requiredIdentifier => 'Please enter your email or phone number';

  @override
  String get invalidIdentifier => 'Enter a valid email, phone number or CNIC';

  @override
  String get enterPassword => 'Please enter your password';

  @override
  String get requiredName => 'Please enter both First Name and Last Name.';

  @override
  String get requiredBirthDate => 'Please select your Date of Birth.';

  @override
  String get requiredEmailOrMobile =>
      'Please provide at least an Email address or Mobile number.';

  @override
  String get invalidPakistaniMobile =>
      'Please enter a valid Pakistani mobile number (e.g. 03001234567).';

  @override
  String get invalidEmailAddress => 'Please enter a valid Email address.';

  @override
  String get agreePrivacyTerms =>
      'Please acknowledge clinical data consent and privacy terms to continue.';

  @override
  String get agreeCredentialTerms =>
      'Please acknowledge practitioner credentialing terms to continue.';

  @override
  String get passwordMismatchSentence => 'Passwords do not match.';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get passwordCriteria =>
      'Password must meet all 5 security complexity criteria.';

  @override
  String get requiredResetCode =>
      'Please enter all 6 digits of the reset code.';

  @override
  String get requiredCouncilNumber =>
      'Please enter your Medical Council Registration Number.';

  @override
  String get invalidNumericValue => 'Enter a valid numeric value';

  @override
  String get invalidContactPhone => 'Enter 7 to 15 digits (optional leading +)';

  @override
  String get invalidGrantee => 'Please select a valid grantee';

  @override
  String get mobileYourAccountHasBeenRestrictedByAnAdministrator =>
      'Your account has been restricted by an administrator.';

  @override
  String get mobileSystemAdministrator => 'System Administrator';

  @override
  String get mobileWebPortal => 'Web Portal';

  @override
  String get mobilePasswordMustBeAtLeast8Characters =>
      'Password must be at least 8 characters';

  @override
  String get mobileSelectDob => 'Select DOB';

  @override
  String get mobileNationalIdentityCnic => 'National Identity (CNIC)';

  @override
  String get mobilePassportNumber => 'Passport Number';

  @override
  String get mobilePassportOrIdNumber => 'Passport or ID number';

  @override
  String get mobileHealthcareProvider => 'Healthcare Provider';

  @override
  String get mobileProcessingWithdrawal => 'Processing Withdrawal...';

  @override
  String get mobileRevokeWithdrawConsent => 'Revoke & Withdraw Consent';

  @override
  String get mobileSelectDoctorPractitioner => 'Select Doctor / Practitioner *';

  @override
  String get mobileSelectFacilityInstitution =>
      'Select Facility / Institution *';

  @override
  String get mobilePatientHealthRecordAccess => 'Patient Health Record Access';

  @override
  String get mobileMinimalDepression04 => 'Minimal Depression (0–4)';

  @override
  String get mobileMildDepression59 => 'Mild Depression (5–9)';

  @override
  String get mobileModerateDepression1014 => 'Moderate Depression (10–14)';

  @override
  String get mobileModeratelySevereDepression1519 =>
      'Moderately Severe Depression (15–19)';

  @override
  String get mobileSevereDepression2027 => 'Severe Depression (20–27)';

  @override
  String get mobileMinimalAnxiety04 => 'Minimal Anxiety (0–4)';

  @override
  String get mobileMildAnxiety59 => 'Mild Anxiety (5–9)';

  @override
  String get mobileModerateAnxiety1014 => 'Moderate Anxiety (10–14)';

  @override
  String get mobileSevereAnxiety1521 => 'Severe Anxiety (15–21)';

  @override
  String get mobileCloseForm => 'Close Form';

  @override
  String get mobileConditionNameIsRequired => 'Condition name is required';

  @override
  String get mobileAddEmergencyContact => 'Add Emergency Contact';

  @override
  String get mobileEditEmergencyContact => 'Edit Emergency Contact';

  @override
  String get mobileEnterContactName => 'Enter contact name';

  @override
  String get mobileEnterRelationship => 'Enter relationship';

  @override
  String get mobileUploadedRecently => 'Uploaded recently';

  @override
  String get mobileRecordedRecently => 'Recorded recently';

  @override
  String get mobileMeasurementValueIsRequired =>
      'Measurement value is required';

  @override
  String get mobileEditProfile => 'Edit Profile';

  @override
  String get mobileFirstNameIsRequired => 'First Name is required';

  @override
  String get mobileLastNameIsRequired => 'Last Name is required';

  @override
  String identifierExample(String email, String phone) {
    return '$email or $phone';
  }

  @override
  String exampleIdentifier(String value) {
    return 'e.g. $value';
  }

  @override
  String profileAccountReference(String id) {
    return 'ID: $id';
  }

  @override
  String get profilePrivateAccount => 'Signed-in account';

  @override
  String get sharedPatientScope => 'Consent scope';

  @override
  String sharedPatientAge(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years old',
      one: '$years year old',
    );
    return '$_temp0';
  }

  @override
  String get recordUnknownDescriptor => 'Record details unavailable';

  @override
  String get recordInsuranceCard => 'Insurance card';

  @override
  String get recordHeartRate => 'Heart rate';

  @override
  String get recordBloodPressure => 'Blood pressure';

  @override
  String get recordOxygenSaturation => 'Oxygen saturation (SpO2)';

  @override
  String get recordTemperature => 'Body temperature';

  @override
  String get recordWeight => 'Weight';

  @override
  String get recordHeight => 'Height';

  @override
  String get recordBloodGlucose => 'Blood glucose';

  @override
  String get referenceHeartRate => 'Normal resting range: 60–100 bpm';

  @override
  String get referenceBloodPressure => 'Normal range: below 120 / 80 mmHg';

  @override
  String get referenceOxygen => 'Normal range: 95–100%';

  @override
  String get referenceTemperature => 'Normal range: 36.1–37.2 °C';

  @override
  String get referenceBloodGlucose => 'Reference varies with meal timing';

  @override
  String get auditActorUser => 'User';

  @override
  String get auditActorService => 'System service';

  @override
  String get auditActorOrganization => 'Organization';

  @override
  String auditActorWithRole(String name, String role) {
    return '$name ($role)';
  }

  @override
  String get auditOtherResource => 'Other resource';

  @override
  String get auditResourceIdentifier => 'Patient identifier';

  @override
  String get auditResourceContact => 'Emergency contact';

  @override
  String get auditRecordUpdated => 'Health record updated';

  @override
  String get auditRecordCreated => 'Health record created';

  @override
  String get auditRecordDeleted => 'Health record deleted';

  @override
  String profileFhirReference(String id) {
    return 'FHIR patient ID: $id';
  }

  @override
  String get auditActorApiClient => 'API client';

  @override
  String get conditionStatusActive => 'Active condition';

  @override
  String get passwordStrengthLabel => 'Password strength';

  @override
  String get passwordRequiredHint => 'Password is required';

  @override
  String get passwordMinimumHint =>
      'Password must be at least 8 characters long';

  @override
  String get passwordComplexityHint =>
      'Password must be at least 8 characters long and contain at least one uppercase letter, one lowercase letter, one number, and one special character';

  @override
  String get mobileViewDocument => 'View Document';

  @override
  String get mobileLoadingDocument => 'Loading document...';

  @override
  String get mobileUnsupportedDocumentType => 'Unsupported Document Format';

  @override
  String get mobileOnlyPdfAndImagesCanBeViewedSafely =>
      'Only PDF, JPEG, and PNG documents can be viewed inside the app.';

  @override
  String get mobileMissingDocumentReference =>
      'Document details are unavailable. Please open this file again from your documents list.';

  @override
  String get mobileTapToViewDocument => 'Tap to open securely in viewer';

  @override
  String get bookTimelineTitle => 'Clinical timeline';

  @override
  String get bookTimelineAll => 'All record types';

  @override
  String get bookTimelineEncounter => 'Encounter';

  @override
  String get bookTimelinePrescribed => 'Prescriptions';

  @override
  String get bookTimelineReportedMedication => 'Reported medications';

  @override
  String get bookTimelineSelfReported => 'Self-reported';

  @override
  String get bookTimelineUnknownSource => 'Source not recorded';

  @override
  String get bookTimelineEmpty => 'No records in this timeline.';

  @override
  String get bookTimelinePrevious => 'Previous page';

  @override
  String get bookTimelineNext => 'Next page';

  @override
  String get errorSlotOverlap =>
      'This time slot overlaps with an existing availability slot.';

  @override
  String get errorSlotAlreadyBooked =>
      'This time slot is no longer available. Choose another slot.';

  @override
  String get errorAppointmentNotCancellable =>
      'This appointment can no longer be cancelled.';

  @override
  String get errorAppointmentNotCompletable =>
      'This appointment cannot be completed yet or is no longer active.';

  @override
  String get appointmentsMyTitle => 'My appointments';

  @override
  String get appointmentsUpcomingTab => 'Upcoming';

  @override
  String get appointmentsPastTab => 'Past';

  @override
  String get appointmentsEmptyUpcoming => 'No upcoming appointments';

  @override
  String get appointmentsEmptyUpcomingDesc =>
      'Browse verified doctors to book an appointment slot.';

  @override
  String get appointmentsEmptyPast => 'No past appointments';

  @override
  String get appointmentsEmptyPastDesc =>
      'Completed or cancelled visits will appear here.';

  @override
  String get appointmentsBrowseDoctors => 'Browse doctors';

  @override
  String get appointmentsBookButton => 'Book';

  @override
  String get appointmentsViewProfileBook => 'View profile & slots';

  @override
  String get appointmentsDoctorProfileTitle => 'Doctor profile';

  @override
  String get appointmentsAvailableSlots => 'Available slots (Asia/Karachi)';

  @override
  String get appointmentsNoFreeSlots => 'No free future slots available';

  @override
  String get appointmentsNoFreeSlotsDesc =>
      'Check back later for newly opened consultation times.';

  @override
  String get appointmentsTypeOnline => 'Online';

  @override
  String get appointmentsTypeInPerson => 'In-person';

  @override
  String get appointmentsTypeBoth => 'Online & in-person';

  @override
  String get appointmentsFeeBandDay => 'Day';

  @override
  String get appointmentsFeeBandNight => 'Night';

  @override
  String get appointmentsFeeTbd => 'Fee set by clinic';

  @override
  String get appointmentsDayFeeLabel => 'Day fee (6:00 AM–10:00 PM)';

  @override
  String get appointmentsNightFeeLabel => 'Night fee (10:00 PM–6:00 AM)';

  @override
  String get appointmentsBookSlotTitle => 'Book appointment';

  @override
  String get appointmentsReasonLabel => 'Reason for visit (required)';

  @override
  String get appointmentsReasonHint =>
      'Briefly describe symptoms or follow-up purpose';

  @override
  String get appointmentsReasonRequired =>
      'Enter a reason for the appointment.';

  @override
  String get appointmentsConfirmBookingAction => 'Confirm booking';

  @override
  String get appointmentsConfirmBookingTitle => 'Confirm appointment booking';

  @override
  String appointmentsConfirmBookingDesc(
    String type,
    String doctor,
    String dateTime,
    String fee,
  ) {
    return 'Confirm $type appointment with $doctor on $dateTime ($fee)?';
  }

  @override
  String get appointmentsBookingSuccess => 'Appointment booked.';

  @override
  String get appointmentsCancelAction => 'Cancel appointment';

  @override
  String get appointmentsConfirmCancelTitle => 'Cancel appointment?';

  @override
  String get appointmentsConfirmCancelDesc =>
      'Cancelling releases the consultation slot immediately and cannot be undone.';

  @override
  String get appointmentsCancelReasonRequired =>
      'Enter a reason to cancel this appointment.';

  @override
  String get appointmentsCancelSuccess => 'Appointment cancelled.';

  @override
  String get appointmentsCancelClosedHint =>
      'Cancellation is closed once the start time passes.';

  @override
  String appointmentsReasonPrefix(String reason) {
    return 'Reason: $reason';
  }

  @override
  String appointmentsCancelReasonPrefix(String reason) {
    return 'Cancel reason: $reason';
  }

  @override
  String get appointmentsMeetingLinkLabel => 'Meeting link';

  @override
  String get appointmentsEncounterLinked => 'Clinical encounter recorded';

  @override
  String get doctorScheduleTitle => 'My schedule';

  @override
  String get doctorCreateSlotsSection => 'Add availability slots';

  @override
  String get doctorDateLabel => 'Date (Asia/Karachi)';

  @override
  String get doctorStartTimeLabel => 'Start time (PKT)';

  @override
  String get doctorEndTimeLabel => 'End time (PKT)';

  @override
  String get doctorSlotTypeLabel => 'Consultation type';

  @override
  String get doctorMeetingLinkLabel => 'Online meeting link (optional)';

  @override
  String get doctorMeetingLinkHint => 'https://meet.jit.si/room-name';

  @override
  String get doctorBulkModeSwitch => 'Generate bulk slots';

  @override
  String get doctorSlotDurationLabel => 'Slot interval';

  @override
  String doctorDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String doctorBulkPreviewCount(int count) {
    return '$count slots will be submitted for Asia/Karachi.';
  }

  @override
  String get doctorInvalidTimeRange => 'End time must be after start time.';

  @override
  String get doctorInvalidBulkDuration =>
      'Time window is shorter than the selected slot interval.';

  @override
  String get doctorCreateSlotsButton => 'Save schedule slots';

  @override
  String get doctorSlotsCreatedToast => 'Schedule slots created.';

  @override
  String get doctorUpcomingSlotsHeader => 'My created slots';

  @override
  String get doctorSlotsEmpty => 'No availability slots yet';

  @override
  String get doctorSlotsEmptyDesc =>
      'Create single or bulk time slots above for patients to book.';

  @override
  String get doctorSlotBookedBadge => 'Booked';

  @override
  String get doctorSlotFreeBadge => 'Free';

  @override
  String get doctorDeleteSlotAction => 'Delete slot';

  @override
  String get doctorDeleteSlotTitle => 'Delete availability slot?';

  @override
  String doctorDeleteSlotDesc(String dateTime) {
    return 'Patients will no longer see $dateTime as bookable.';
  }

  @override
  String get doctorSlotDeletedToast => 'Slot deleted.';

  @override
  String get doctorAppointmentsTitle => 'Doctor appointments';

  @override
  String get doctorAppointmentsEmpty => 'No patient appointments found';

  @override
  String get doctorAppointmentsEmptyDesc =>
      'Booked patient consultations will appear here.';

  @override
  String get doctorAppointmentsFilterAll => 'All';

  @override
  String get doctorAppointmentsFilterBooked => 'Booked';

  @override
  String get doctorAppointmentsFilterFulfilled => 'Completed';

  @override
  String get doctorAppointmentsFilterCancelled => 'Cancelled';

  @override
  String get doctorCompleteAction => 'Complete appointment';

  @override
  String get doctorCompleteConfirmTitle => 'Complete appointment?';

  @override
  String get doctorCompleteConfirmDesc =>
      'Marks this consultation completed, records a clinical encounter, and queues FHIR sync.';

  @override
  String get doctorCompleteNotesLabel => 'Consultation notes (optional)';

  @override
  String get doctorCompleteAfterStartHint =>
      'Completion unlocks at the scheduled start time.';

  @override
  String get doctorCompleteSuccess =>
      'Appointment completed and encounter recorded.';

  @override
  String get doctorFeesTitle => 'Consultation fees';

  @override
  String get doctorFeesSubtitle =>
      'Configure Day (6 AM–10 PM) and Night (10 PM–6 AM) PKT fees';

  @override
  String get doctorDayFeeInput => 'Day consultation fee (PKR)';

  @override
  String get doctorNightFeeInput => 'Night consultation fee (PKR, optional)';

  @override
  String get doctorServiceModeLabel => 'Service mode';

  @override
  String get doctorInvalidFeeInput => 'Enter a valid non-negative amount.';

  @override
  String get doctorSaveFeesButton => 'Save consultation fees';

  @override
  String get doctorFeesSavedToast => 'Consultation fees updated.';

  @override
  String get doctorToolsSectionLabel => 'Practitioner workspace';

  @override
  String get c1VerifyPhone => 'Verify phone';

  @override
  String get c1VerifyEmail => 'Verify email';

  @override
  String get c1Verified => 'Verified';

  @override
  String get c1Contacts => 'Verify or change contact details';

  @override
  String get c1UnverifiedContact =>
      'Verify your phone or email from your profile.';

  @override
  String get c1SendCode => 'Send code';

  @override
  String get c1ConfirmCode => 'Confirm code';

  @override
  String get c1NewPhone => 'New phone number';

  @override
  String get c1NewEmail => 'New email address';

  @override
  String get c1RevealCnic => 'Reveal your CNIC';

  @override
  String get c1HideCnic => 'Hide CNIC';

  @override
  String get c1CurrentPassword => 'Current password';

  @override
  String get c1RevealNotice =>
      'Your CNIC will be visible here for up to 30 seconds.';

  @override
  String get c1CompleteProfile => 'Complete your profile';

  @override
  String get c1ContinueLater => 'Continue later';

  @override
  String get c1PendingReview => 'Your profile is pending review.';

  @override
  String get c1ProfileDetails => 'Edit profile details';

  @override
  String get c1Locked => 'Locked after verification';

  @override
  String get c1RequestChange => 'Request change';

  @override
  String get c1ChangeRequests => 'Change requests';

  @override
  String get c1ProfessionalReview =>
      'A professional change sends your profile back to review.';

  @override
  String get c1Reason => 'Reason';

  @override
  String get c1SupportingDocument => 'Supporting document';

  @override
  String get c1History => 'History';

  @override
  String get c1Edited => 'Edited';

  @override
  String get c1CorrectEntry => 'Correct this entry';

  @override
  String get c1RequestCorrection => 'Request a correction';

  @override
  String get c1RemoveNotice =>
      'It will be marked as entered in error, not deleted.';

  @override
  String get c1PayNow => 'Pay now (test mode)';

  @override
  String get c1PayClinic => 'Pay at clinic';

  @override
  String get c1TestMode => 'TEST MODE';

  @override
  String get c1SimulateSuccess => 'Simulate success';

  @override
  String get c1SimulateFailure => 'Simulate failure';

  @override
  String get c1SimulateCancel => 'Simulate cancellation';

  @override
  String get c1PaymentResult => 'Payment result';

  @override
  String get c1PaymentStatus => 'Payment status';

  @override
  String get c1Refunded => 'Refunded';

  @override
  String get c1RefundPending => 'Refund pending';

  @override
  String get c1Paid => 'Paid';

  @override
  String get c1Failed => 'Failed';

  @override
  String get c1Pending => 'Pending';

  @override
  String get c1Cancelled => 'Cancelled';

  @override
  String get c1Approved => 'Approved';

  @override
  String get c1Rejected => 'Rejected';

  @override
  String get c1ErrorReference => 'Error reference';

  @override
  String get c1Unavailable => 'Temporarily unavailable';

  @override
  String get c1Search => 'Search';

  @override
  String get c1NoResults => 'No results';

  @override
  String get c1PmdcHint => 'For example, 12345-P';

  @override
  String get c1Submit => 'Submit';

  @override
  String get c1Year => 'Qualification year';

  @override
  String get c1OtherQualification => 'Other qualification';

  @override
  String get c1NetworkTimeout => 'The request timed out. Please try again.';

  @override
  String get c1ServerUnreachable =>
      'The server could not be reached. Check your connection and try again.';

  @override
  String get c1ContactRequired => 'Enter your phone number and email address.';

  @override
  String get c1Edit => 'Edit';

  @override
  String get c1Remove => 'Remove';

  @override
  String get c1Specialization => 'Specialization';

  @override
  String get c1PracticeAddress => 'Practice address';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get homeFindDoctorsSubtitle => 'Book visits & view slots';

  @override
  String get c1Done => 'Done';

  @override
  String get c1ViewAppointments => 'View my appointments';

  @override
  String get appointmentsCancelRefundHint =>
      'Appointment cancelled. Check Past to see refund details.';

  @override
  String get appointmentsViewPastAction => 'View Past';

  @override
  String get c1PasswordRequired => 'Enter your current password.';

  @override
  String get c1AccountVerifiedSignIn =>
      'Account verified. Sign in to continue.';

  @override
  String get consentDurationSevenDays => '7 days (recommended)';

  @override
  String consentRegistrationPrefix(String registrationNumber) {
    return 'Registration #: $registrationNumber';
  }
}
