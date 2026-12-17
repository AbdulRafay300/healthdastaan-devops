import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/config/app_environment.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/features/appointments/data/appointments_repository_impl.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/domain/appointments_repository.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_detail_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/my_appointments_screen.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/data/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/auth/presentation/complete_profile_screen.dart';
import 'package:healthdastaan/features/auth/presentation/login_screen.dart';
import 'package:healthdastaan/features/auth/presentation/profile_change_screen.dart';
import 'package:healthdastaan/features/auth/presentation/register_practitioner_screen.dart';
import 'package:healthdastaan/features/auth/presentation/verify_otp_screen.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:healthdastaan/features/consent/data/models/shared_patient_model.dart';
import 'package:healthdastaan/features/consent/domain/consent_repository.dart';
import 'package:healthdastaan/features/consent/presentation/grant_consent_screen.dart';
import 'package:healthdastaan/features/consent/presentation/my_consents_screen.dart';
import 'package:healthdastaan/features/consent/presentation/shared_patients_screen.dart';
import 'package:healthdastaan/features/home/presentation/profile_tab_screen.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';
import 'package:healthdastaan/features/phr/presentation/observations/add_observation_screen.dart';
import 'package:healthdastaan/features/phr/presentation/observations/observations_list_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPhrRepository extends Mock implements PhrRepository {}

class _MockConsentRepository extends Mock implements ConsentRepository {}

class _MockAppointmentsRepository extends Mock
    implements AppointmentsRepository {}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initial);
  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _MockRefinementApi extends RefinementApi {
  _MockRefinementApi() : super(Dio());

  @override
  Future<Object?> request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
  }) async {
    return switch (path) {
      '/features' => [
        {'key': 'appointments', 'enabled': true},
        {'key': 'payments', 'enabled': true},
      ],
      '/reference/practitioner-categories' => [
        {'code': 'medical_doctor', 'display': 'Medical Doctor'},
      ],
      '/reference/qualifications' => [
        {'code': 'MBBS', 'display': 'MBBS'},
      ],
      '/reference/specializations' => [
        {'code': 'GENERAL', 'display': 'General Medicine'},
      ],
      '/me/profile-change-requests' => <Object?>[
        {
          'id': 'req-1',
          'field': 'identity_number',
          'status': 'pending',
          'reason': 'Updated CNIC typo',
          'createdAt': '2026-12-13T10:00:00Z',
        },
      ],
      _ => <Object?>[],
    };
  }
}

double _channelLuminance(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _relativeLuminance(Color color) {
  final r = _channelLuminance(color.r);
  final g = _channelLuminance(color.g);
  final b = _channelLuminance(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = _relativeLuminance(fg);
  final l2 = _relativeLuminance(bg);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

const _captureStage = String.fromEnvironment('U1_CAPTURE_STAGE');
const _captureDirEnv = String.fromEnvironment('U1_CAPTURE_DIR');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockAuthRepository mockAuthRepo;
  late _MockPhrRepository mockPhrRepo;
  late _MockConsentRepository mockConsentRepo;
  late _MockAppointmentsRepository mockApptRepo;
  late _MockRefinementApi mockRefinementApi;

  const sampleUser = UserEntity(
    id: 'user-1',
    email: 'ayesha@example.com',
    phoneNumber: '+923001234567',
    givenName: 'Ayesha',
    familyName: 'Khan',
    activeRole: 'patient',
    missingFields: ['date_of_birth', 'national_id'],
  );

  const sampleDoctor = DirectoryPractitionerModel(
    id: 'doc-1',
    fullName: 'Dr. Nadia Hussain',
    category: 'medical_doctor',
    qualification: 'MBBS, FCPS',
    bio: 'Consultant General Physician',
    serviceMode: 'both',
    feeAmount: 1500,
    feeNightAmount: 2500,
    feeCurrency: 'PKR',
  );

  setUpAll(() async {
    await (FontLoader(
      DesignTokens.latinFont,
    )..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'))).load();
    await (FontLoader(
      DesignTokens.urduFont,
    )..addFont(rootBundle.load('assets/fonts/NotoNastaliqUrdu-Regular.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    mockAuthRepo = _MockAuthRepository();
    mockPhrRepo = _MockPhrRepository();
    mockConsentRepo = _MockConsentRepository();
    mockApptRepo = _MockAppointmentsRepository();
    mockRefinementApi = _MockRefinementApi();

    when(() => mockAuthRepo.getCurrentUser()).thenAnswer((_) async => null);
    when(
      () => mockPhrRepo.getObservations(
        category: any(named: 'category'),
        code: any(named: 'code'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const PhrPaginatedList<ObservationModel>(
        items: [
          ObservationModel(
            id: 'obs-1',
            category: 'vital_signs',
            code: '8867-4',
            codeDisplay: 'Heart rate',
            valueNumeric: 72,
            unit: 'bpm',
            effectiveTime: '2026-12-14T10:30:00Z',
          ),
        ],
        meta: PhrMeta(page: 1, limit: 20, total: 1, totalPages: 1),
      ),
    );
    when(
      () => mockConsentRepo.getMyConsents(
        status: any(named: 'status'),
        granteeType: any(named: 'granteeType'),
        dataType: any(named: 'dataType'),
        purpose: any(named: 'purpose'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const ConsentPaginatedList<ConsentModel>(
        items: [
          ConsentModel(
            id: 'c-1',
            patientId: 'p-1',
            granteeType: 'practitioner',
            granteeId: 'doc-1',
            dataType: 'all',
            purpose: 'treatment',
            status: 'active',
            periodStart: '2026-12-01T00:00:00.000Z',
            periodEnd: '2027-03-01T00:00:00.000Z',
          ),
        ],
        meta: ConsentMeta(page: 1, limit: 20, total: 1, totalPages: 1),
      ),
    );
    when(
      () => mockConsentRepo.getSharedPatients(),
    ).thenAnswer(
      (_) async => const [
        SharedPatientModel(
          patientId: 'p-1',
          displayName: 'Ayesha Khan',
          gender: 'female',
          age: 34,
          consents: [
            SharedConsentScopeModel(
              dataType: 'observation',
              accessType: 'read',
              purpose: 'treatment',
              periodEnd: '2027-01-05T12:00:00Z',
            ),
          ],
        ),
      ],
    );
    when(
      () => mockApptRepo.getDirectoryPractitionerById(any()),
    ).thenAnswer((_) async => sampleDoctor);
    when(
      () => mockApptRepo.getPublicDoctorSlots(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => [
        AvailabilitySlotModel(
          id: 'slot-1',
          organizationId: 'org-1',
          organizationName: 'Care Clinic',
          organizationCity: 'Islamabad',
          practitionerRoleId: 'role-1',
          startTime: DateTime.utc(2027, 1, 15, 5),
          endTime: DateTime.utc(2027, 1, 15, 5, 30),
          slotType: 'in_person',
          isBooked: false,
          feeAmount: 1500,
          feeBand: 'day',
        ),
      ],
    );
    when(
      () => mockApptRepo.getMyPatientAppointments(
        status: any(named: 'status'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => [
        AppointmentModel(
          id: 'appt-1',
          organizationId: 'org-1',
          organizationName: 'Care Clinic',
          patientId: 'p-1',
          practitionerRoleId: 'role-1',
          practitioner: const AppointmentPractitionerSummary(
            id: 'doc-1',
            givenName: 'Dr. Nadia',
            familyName: 'Hussain',
            category: 'medical_doctor',
          ),
          slotId: 'slot-1',
          status: 'booked',
          appointmentType: 'in_person',
          reason: 'Follow-up checkup',
          startTime: DateTime.utc(2027, 1, 15, 5),
          endTime: DateTime.utc(2027, 1, 15, 5, 30),
          feeAmount: 1500,
          feeBand: 'day',
          paymentStatus: 'pending',
        ),
      ],
    );
  });

  test('all DesignTokens color pairs meet WCAG 2.2 AA contrast thresholds', () {
    final checks = <(String, String, double)>[
      ('text-primary', 'background', 4.5),
      ('text-primary', 'surface', 4.5),
      ('text-primary', 'surface-muted', 4.5),
      ('text-secondary', 'background', 4.5),
      ('text-secondary', 'surface', 4.5),
      ('text-secondary', 'surface-muted', 4.5),
      ('text-disabled', 'background', 4.5),
      ('text-disabled', 'surface', 4.5),
      ('text-disabled', 'surface-muted', 4.5),
      ('primary', 'background', 4.5),
      ('primary', 'surface', 4.5),
      ('secondary', 'background', 4.5),
      ('secondary', 'surface', 4.5),
      ('primary-foreground', 'primary', 4.5),
      ('primary', 'surface-muted', 4.5),
      ('text-primary', 'accent', 4.5),
      ('secondary-foreground', 'secondary', 4.5),
      ('accent-foreground', 'accent', 4.5),
      ('destructive-foreground', 'destructive-fill', 4.5),
      ('success', 'success-background', 4.5),
      ('warning', 'warning-background', 4.5),
      ('danger', 'danger-background', 4.5),
      ('info', 'info-background', 4.5),
      ('border', 'background', 3.0),
      ('border', 'surface', 3.0),
      ('focus-ring', 'background', 3.0),
      ('focus-ring', 'surface', 3.0),
    ];

    for (final (themeName, palette) in [
      ('light', DesignTokens.light),
      ('dark', DesignTokens.dark),
    ]) {
      for (final (fgKey, bgKey, minRatio) in checks) {
        final ratio = _contrastRatio(palette[fgKey]!, palette[bgKey]!);
        expect(
          ratio,
          greaterThanOrEqualTo(minRatio),
          reason: '$themeName: $fgKey on $bgKey was ${ratio.toStringAsFixed(2)}:1',
        );
      }
    }
  });

  final screenCases = <(String, AuthState, Widget Function())>[
    ('login', const Unauthenticated(), () => const LoginScreen()),
    (
      'register-practitioner',
      const Unauthenticated(),
      () => const RegisterPractitionerScreen(),
    ),
    (
      'verify-otp',
      const AuthOtpRequired(
        userId: 'u-1',
        identifier: '+923001234567',
        phone: '+923001234567',
        email: 'ayesha@example.com',
      ),
      () => const VerifyOtpScreen(userId: 'u-1', identifier: '+923001234567'),
    ),
    (
      'complete-profile',
      const Authenticated(sampleUser),
      () => const CompleteProfileScreen(),
    ),
    (
      'profile-tab',
      const Authenticated(sampleUser),
      () => const ProfileTabScreen(),
    ),
    (
      'observations-list',
      const Authenticated(sampleUser),
      () => const ObservationsListScreen(),
    ),
    (
      'add-observation',
      const Authenticated(sampleUser),
      () => const AddObservationScreen(),
    ),
    (
      'grant-consent',
      const Authenticated(sampleUser),
      () => const GrantConsentScreen(),
    ),
    (
      'my-consents',
      const Authenticated(sampleUser),
      () => const MyConsentsScreen(),
    ),
    (
      'shared-patients',
      const Authenticated(sampleUser),
      () => const SharedPatientsScreen(),
    ),
    (
      'doctor-detail',
      const Authenticated(sampleUser),
      () => const DoctorDetailScreen(
        practitionerId: 'doc-1',
        initialDoctor: sampleDoctor,
      ),
    ),
    (
      'my-appointments',
      const Authenticated(sampleUser),
      () => const MyAppointmentsScreen(),
    ),
    (
      'profile-change',
      const Authenticated(sampleUser),
      () => const ProfileChangeScreen(),
    ),
  ];

  for (final localeCode in ['en', 'ur']) {
    for (final brightness in Brightness.values) {
      for (final (screenName, authState, builder) in screenCases) {
        testWidgets(
          'key screen $screenName (${localeCode}_${brightness.name})',
          (tester) async {
            await tester.binding.setSurfaceSize(const Size(410, 870));
            addTearDown(() => tester.binding.setSurfaceSize(null));

            final captureKey = GlobalKey();
            final locale = Locale(localeCode);
            final theme = brightness == Brightness.light
                ? AppTheme.lightTheme(locale: locale)
                : AppTheme.darkTheme(locale: locale);

            final router = GoRouter(
              initialLocation: '/screen',
              routes: [
                GoRoute(
                  path: '/screen',
                  builder: (_, _) => builder(),
                ),
              ],
            );

            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  appConfigProvider.overrideWithValue(
                    const AppConfig(
                      environment: AppEnvironment.dev,
                      apiBaseUrl: 'https://test.example.test/v1',
                      appName: 'HealthDastaan',
                    ),
                  ),
                  authControllerProvider.overrideWith(
                    () => _FakeAuthController(authState),
                  ),
                  authRepositoryProvider.overrideWithValue(mockAuthRepo),
                  phrRepositoryProvider.overrideWithValue(mockPhrRepo),
                  consentRepositoryProvider.overrideWithValue(mockConsentRepo),
                  appointmentsRepositoryProvider.overrideWithValue(
                    mockApptRepo,
                  ),
                  refinementApiProvider.overrideWithValue(mockRefinementApi),
                ],
                child: RepaintBoundary(
                  key: captureKey,
                  child: MaterialApp.router(
                    theme: theme,
                    locale: locale,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    routerConfig: router,
                  ),
                ),
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            if (_captureStage == 'before') {
              tester.takeException(); // Record baseline overflow before fix
            } else {
              expect(tester.takeException(), isNull);
              for (final fab in tester.widgetList<FloatingActionButton>(
                find.byType(FloatingActionButton),
              )) {
                final fg = fab.foregroundColor ?? theme.colorScheme.onPrimary;
                final bg = fab.backgroundColor ?? theme.colorScheme.primary;
                expect(
                  _contrastRatio(fg, bg),
                  greaterThanOrEqualTo(4.5),
                  reason: '$screenName (${brightness.name}) FAB contrast',
                );
              }
              for (final element in find
                  .byWidgetPredicate(
                    (w) =>
                        w is ElevatedButton ||
                        w is FilledButton ||
                        w is OutlinedButton,
                  )
                  .evaluate()) {
                final size = element.size;
                if (size != null && size.height > 0) {
                  expect(
                    size.height,
                    greaterThanOrEqualTo(44),
                    reason: '$screenName button height >= 44dp',
                  );
                }
              }
            }

            if (_captureStage.isNotEmpty) {
              final targetDir = _captureDirEnv.isNotEmpty
                  ? _captureDirEnv
                  : '${Directory.current.path}/../healthdastaanbackend/docs/05-quality/reports/ui-review/u1';
              Directory(targetDir).createSync(recursive: true);
              final bytes = await tester.runAsync(() async {
                final boundary =
                    captureKey.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary;
                final img = await boundary.toImage(pixelRatio: 2);
                final data = await img.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                return data!.buffer.asUint8List();
              });
              File(
                '$targetDir/mobile-$_captureStage-$screenName-$localeCode-${brightness.name}.png',
              ).writeAsBytesSync(bytes!);
            }
          },
        );
      }
    }
  }
}
