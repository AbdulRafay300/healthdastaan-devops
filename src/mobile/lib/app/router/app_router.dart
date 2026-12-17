import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/router/auth_guard.dart';
import 'package:healthdastaan/core/widgets/public_feature_gate.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_appointments_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_detail_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_fees_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_schedule_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/my_appointments_screen.dart';
import 'package:healthdastaan/features/auth/presentation/awaiting_approval_screen.dart';
import 'package:healthdastaan/features/auth/presentation/cnic_reveal.dart';
import 'package:healthdastaan/features/auth/presentation/complete_profile_screen.dart';
import 'package:healthdastaan/features/auth/presentation/contact_verification_screen.dart';
import 'package:healthdastaan/features/auth/presentation/forgot_password_screen.dart';
import 'package:healthdastaan/features/auth/presentation/login_screen.dart';
import 'package:healthdastaan/features/auth/presentation/profile_change_screen.dart';
import 'package:healthdastaan/features/auth/presentation/register_practitioner_screen.dart';
import 'package:healthdastaan/features/auth/presentation/register_screen.dart';
import 'package:healthdastaan/features/auth/presentation/reset_password_screen.dart';
import 'package:healthdastaan/features/auth/presentation/verify_otp_screen.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:healthdastaan/features/consent/presentation/access_log_screen.dart';
import 'package:healthdastaan/features/consent/presentation/consent_detail_screen.dart';
import 'package:healthdastaan/features/consent/presentation/grant_consent_screen.dart';
import 'package:healthdastaan/features/consent/presentation/my_consents_screen.dart';
import 'package:healthdastaan/features/consent/presentation/received_consents_screen.dart';
import 'package:healthdastaan/features/consent/presentation/shared_patient_summary_screen.dart';
import 'package:healthdastaan/features/consent/presentation/shared_patients_screen.dart';
import 'package:healthdastaan/features/home/presentation/book_of_life_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/doctors_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
import 'package:healthdastaan/features/home/presentation/home_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/mental_health_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/profile_tab_screen.dart';
import 'package:healthdastaan/features/onboarding/presentation/onboarding_screen.dart';
import 'package:healthdastaan/features/onboarding/presentation/splash_screen.dart';
import 'package:healthdastaan/features/phr/data/models/document_reference_model.dart';
import 'package:healthdastaan/features/phr/presentation/allergies/allergies_list_screen.dart';
import 'package:healthdastaan/features/phr/presentation/conditions/conditions_list_screen.dart';
import 'package:healthdastaan/features/phr/presentation/contacts/emergency_contacts_screen.dart';
import 'package:healthdastaan/features/phr/presentation/documents/document_viewer_screen.dart';
import 'package:healthdastaan/features/phr/presentation/documents/documents_list_screen.dart';
import 'package:healthdastaan/features/phr/presentation/documents/upload_document_screen.dart';
import 'package:healthdastaan/features/phr/presentation/medications/medications_list_screen.dart';
import 'package:healthdastaan/features/phr/presentation/observations/add_observation_screen.dart';
import 'package:healthdastaan/features/phr/presentation/observations/observations_list_screen.dart';
import 'package:healthdastaan/features/phr/presentation/profile/patient_profile_screen.dart';
import 'package:healthdastaan/features/status/presentation/status_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'rootNav');

/// Provider for application routing managed by GoRouter with Auth Guard redirection.
final routerProvider = Provider<GoRouter>((ref) {
  final authRouterNotifier = ref.watch(authRouterNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    observers: [identityRouteObserver],
    initialLocation: '/splash',
    refreshListenable: authRouterNotifier,
    redirect: authRouterNotifier.redirect,
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/book-of-life',
                name: 'bookOfLife',
                builder: (context, state) => const BookOfLifeTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mental-health',
                name: 'mentalHealth',
                builder: (context, state) => const MentalHealthTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/doctors',
                name: 'doctors',
                builder: (context, state) => const DoctorsTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileTabScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile/complete',
        builder: (context, state) => const CompleteProfileScreen(),
      ),
      GoRoute(
        path: '/profile/contact-verification',
        builder: (context, state) => const ContactVerificationScreen(),
      ),
      GoRoute(
        path: '/profile/change-requests',
        builder: (context, state) => const ProfileChangeScreen(),
      ),
      GoRoute(
        path: '/status',
        name: 'status',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StatusScreen(),
      ),
      GoRoute(
        path: '/doctors/:id',
        name: 'doctorDetail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final extra = state.extra;
          return DoctorDetailScreen(
            practitionerId: id,
            initialDoctor: extra is DirectoryPractitionerModel ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/appointments',
        name: 'myAppointments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MyAppointmentsScreen(),
      ),
      GoRoute(
        path: '/doctor/schedule',
        name: 'doctorSchedule',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DoctorScheduleScreen(),
      ),
      GoRoute(
        path: '/doctor/appointments',
        name: 'doctorAppointments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DoctorAppointmentsScreen(),
      ),
      GoRoute(
        path: '/doctor/fees',
        name: 'doctorFees',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DoctorFeesScreen(),
      ),
      GoRoute(
        path: '/phr/profile',
        name: 'phrProfile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PatientProfileScreen(),
      ),
      GoRoute(
        path: '/phr/observations',
        name: 'phrObservations',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ObservationsListScreen(),
      ),
      GoRoute(
        path: '/phr/observations/add',
        name: 'phrAddObservation',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddObservationScreen(),
      ),
      GoRoute(
        path: '/phr/conditions',
        name: 'phrConditions',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ConditionsListScreen(),
      ),
      GoRoute(
        path: '/phr/medications',
        name: 'phrMedications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MedicationsListScreen(),
      ),
      GoRoute(
        path: '/phr/allergies',
        name: 'phrAllergies',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AllergiesListScreen(),
      ),
      GoRoute(
        path: '/phr/documents',
        name: 'phrDocuments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DocumentsListScreen(),
      ),
      GoRoute(
        path: '/phr/documents/upload',
        name: 'phrUploadDocument',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PublicFeatureGate(
          feature: 'phr.document_upload',
          child: UploadDocumentScreen(),
        ),
      ),
      GoRoute(
        path: '/phr/documents/view',
        name: 'phrViewDocument',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          return DocumentViewerScreen(
            document: extra is DocumentReferenceModel ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/consent',
        name: 'consentList',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MyConsentsScreen(),
      ),
      GoRoute(
        path: '/consent/received',
        name: 'receivedConsents',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReceivedConsentsScreen(),
      ),
      GoRoute(
        path: '/consent/grant',
        name: 'grantConsent',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PublicFeatureGate(
          feature: 'consents.grant',
          child: GrantConsentScreen(),
        ),
      ),
      GoRoute(
        path: '/phr/contacts',
        name: 'phrContacts',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EmergencyContactsScreen(),
      ),
      GoRoute(
        path: '/shared/patients',
        name: 'sharedPatients',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SharedPatientsScreen(),
      ),
      GoRoute(
        path: '/shared/patient-summary',
        name: 'sharedPatientSummary',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => SharedPatientSummaryScreen(
          patientId: state.uri.queryParameters['patientId'] ?? '',
          patientName: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        path: '/auth/awaiting-approval',
        name: 'awaitingApproval',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AwaitingApprovalScreen(),
      ),
      GoRoute(
        path: '/consent/detail',
        name: 'consentDetail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is ConsentModel) {
            return ConsentDetailScreen(consent: extra);
          }
          return const MyConsentsScreen();
        },
      ),
      GoRoute(
        path: '/consent/access-log',
        name: 'accessLog',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AccessLogScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        name: 'login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PublicFeatureGate(
          feature: 'auth.login',
          child: LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/auth/register',
        name: 'register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PublicFeatureGate(
          feature: 'auth.register.patient',
          child: RegisterScreen(),
        ),
      ),
      GoRoute(
        path: '/auth/register-practitioner',
        name: 'registerPractitioner',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PublicFeatureGate(
          feature: 'auth.register.practitioner',
          child: RegisterPractitionerScreen(),
        ),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgotPassword',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final identifier = state.extra is String
              ? state.extra! as String
              : null;
          return PublicFeatureGate(
            feature: 'auth.forgot_password',
            child: ForgotPasswordScreen(initialIdentifier: identifier),
          );
        },
      ),
      GoRoute(
        path: '/auth/reset-password',
        name: 'resetPassword',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final userId = state.uri.queryParameters['userId'];
          final identifier = state.extra is String
              ? state.extra! as String
              : null;
          return ResetPasswordScreen(
            userId: userId,
            identifier: identifier,
          );
        },
      ),
      GoRoute(
        path: '/auth/verify-otp',
        name: 'verifyOtp',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final userId = state.uri.queryParameters['userId'];
          final identifier = state.extra is String
              ? state.extra! as String
              : null;
          return VerifyOtpScreen(
            userId: userId,
            identifier: identifier,
          );
        },
      ),
    ],
  );
});
