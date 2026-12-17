import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/features/appointments/data/appointments_repository_impl.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/data/models/practitioner_me_model.dart';
import 'package:healthdastaan/features/appointments/domain/appointments_repository.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_appointments_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_detail_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_fees_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_schedule_screen.dart';
import 'package:healthdastaan/features/appointments/presentation/my_appointments_screen.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentsRepository extends Mock
    implements AppointmentsRepository {}

void main() {
  late MockAppointmentsRepository mockRepo;

  const sampleDoctor = DirectoryPractitionerModel(
    id: 'doc-1',
    fullName: 'Dr. Ayesha Khan',
    category: 'psychiatrist',
    qualification: 'MBBS, FCPS',
    bio: 'Consultant psychiatrist',
    serviceMode: 'both',
    feeAmount: 1500,
    feeNightAmount: 2500,
    feeCurrency: 'PKR',
  );

  final futureStartDay = DateTime.now().toUtc().add(const Duration(days: 2));
  final sampleDaySlot = AvailabilitySlotModel(
    id: 'slot-day-1',
    organizationId: 'org-1',
    organizationName: 'Care Clinic',
    organizationCity: 'Islamabad',
    practitionerRoleId: 'role-1',
    startTime: DateTime.utc(
      futureStartDay.year,
      futureStartDay.month,
      futureStartDay.day,
      5,
    ), // 10:00 AM PKT
    endTime: DateTime.utc(
      futureStartDay.year,
      futureStartDay.month,
      futureStartDay.day,
      5,
      30,
    ),
    slotType: 'in_person',
    isBooked: false,
    feeAmount: 1500,
    feeBand: 'day',
  );

  final sampleNightSlot = AvailabilitySlotModel(
    id: 'slot-night-1',
    organizationId: 'org-1',
    organizationName: 'Care Clinic',
    organizationCity: 'Islamabad',
    practitionerRoleId: 'role-1',
    startTime: DateTime.utc(
      futureStartDay.year,
      futureStartDay.month,
      futureStartDay.day,
      17,
    ), // 10:00 PM PKT
    endTime: DateTime.utc(
      futureStartDay.year,
      futureStartDay.month,
      futureStartDay.day,
      17,
      30,
    ),
    slotType: 'online',
    isBooked: false,
    feeAmount: 2500,
    feeBand: 'night',
  );

  final futureBookedAppt = AppointmentModel(
    id: 'appt-1',
    organizationId: 'org-1',
    organizationName: 'Care Clinic',
    patientId: 'pat-1',
    patient: const AppointmentPatientSummary(
      id: 'pat-1',
      givenName: 'Ali',
      familyName: 'Raza',
      gender: 'male',
    ),
    practitionerRoleId: 'role-1',
    practitioner: const AppointmentPractitionerSummary(
      id: 'doc-1',
      givenName: 'Dr. Ayesha',
      familyName: 'Khan',
      category: 'psychiatrist',
    ),
    slotId: 'slot-day-1',
    status: 'booked',
    appointmentType: 'in_person',
    reason: 'Follow-up consultation',
    startTime: DateTime.now().toUtc().add(const Duration(days: 1)),
    endTime: DateTime.now().toUtc().add(const Duration(days: 1, minutes: 30)),
    feeAmount: 1500,
    feeBand: 'day',
  );

  final startedBookedAppt = AppointmentModel(
    id: 'appt-started',
    organizationId: 'org-1',
    organizationName: 'Care Clinic',
    patientId: 'pat-1',
    patient: const AppointmentPatientSummary(
      id: 'pat-1',
      givenName: 'Ali',
      familyName: 'Raza',
      gender: 'male',
    ),
    practitionerRoleId: 'role-1',
    practitioner: const AppointmentPractitionerSummary(
      id: 'doc-1',
      givenName: 'Dr. Ayesha',
      familyName: 'Khan',
      category: 'psychiatrist',
    ),
    slotId: 'slot-day-2',
    status: 'booked',
    appointmentType: 'online',
    reason: 'Online sleep consult',
    startTime: DateTime.now().toUtc().subtract(const Duration(minutes: 10)),
    endTime: DateTime.now().toUtc().add(const Duration(minutes: 20)),
    feeAmount: 2500,
    feeBand: 'night',
  );

  setUp(() {
    mockRepo = MockAppointmentsRepository();
    when(
      () => mockRepo.getDirectoryPractitionerById(any()),
    ).thenAnswer((_) async => sampleDoctor);
    when(
      () => mockRepo.getPublicDoctorSlots(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => [sampleDaySlot, sampleNightSlot]);
    when(
      () => mockRepo.getMyPatientAppointments(
        status: any(named: 'status'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => [futureBookedAppt]);
    when(
      () => mockRepo.getMyDoctorSlots(
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => [sampleDaySlot]);
    when(
      () => mockRepo.getMyDoctorAppointments(
        status: any(named: 'status'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => [startedBookedAppt, futureBookedAppt]);
    when(() => mockRepo.getMyPractitionerProfile()).thenAnswer(
      (_) async => const PractitionerMeModel(
        id: 'doc-1',
        givenName: 'Ayesha',
        familyName: 'Khan',
        category: 'psychiatrist',
        verificationStatus: 'approved',
        serviceMode: 'both',
        feeAmount: 1500,
        feeNightAmount: 2500,
      ),
    );
  });

  Widget wrapScreen(Widget child, {Locale locale = const Locale('en')}) {
    return ProviderScope(
      overrides: [appointmentsRepositoryProvider.overrideWithValue(mockRepo)],
      child: MaterialApp(
        locale: locale,
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  group('Patient Booking & My Appointments Widget Tests', () {
    testWidgets(
      'DoctorDetailScreen shows grouped slots, day/night labels, Rs 1,500, requires reason & confirms booking',
      (
        tester,
      ) async {
        when(
          () => mockRepo.bookAppointment(
            slotId: any(named: 'slotId'),
            reason: any(named: 'reason'),
            paymentMethod: 'pay_at_clinic',
          ),
        ).thenAnswer((_) async => futureBookedAppt);

        await tester.pumpWidget(
          wrapScreen(
            const DoctorDetailScreen(
              practitionerId: 'doc-1',
              initialDoctor: sampleDoctor,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Dr. Ayesha Khan'), findsOneWidget);
        expect(find.text('Rs 1,500'), findsWidgets);
        expect(find.text('Day'), findsWidgets);
        expect(find.text('Night'), findsWidgets);
        expect(find.text('In-person'), findsWidgets);
        expect(find.text('Online'), findsWidgets);

        // Tap Book on the first free slot
        await tester.tap(find.text('Book').first);
        await tester.pumpAndSettle();

        // Submitting empty reason shows validation error
        await tester.tap(find.text('Pay at clinic'));
        await tester.pumpAndSettle();
        expect(
          find.text('Enter a reason for the appointment.'),
          findsOneWidget,
        );

        // Enter reason and open confirmation dialog
        await tester.enterText(
          find.byType(TextFormField).first,
          'Migraine follow-up',
        );
        await tester.tap(find.text('Pay at clinic'));
        await tester.pumpAndSettle();

        // Confirmation dialog asks before booking
        expect(find.text('Confirm appointment booking'), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, 'Confirm booking'),
          ),
        );
        await tester.pumpAndSettle();

        verify(
          () => mockRepo.bookAppointment(
            slotId: 'slot-day-1',
            reason: 'Migraine follow-up',
            paymentMethod: 'pay_at_clinic',
          ),
        ).called(1);
        expect(find.text('Appointment booked.'), findsOneWidget);
      },
    );

    testWidgets(
      'DoctorDetailScreen shows localized SLOT_ALREADY_BOOKED error when slot is claimed in a race',
      (
        tester,
      ) async {
        when(
          () => mockRepo.bookAppointment(
            slotId: any(named: 'slotId'),
            reason: any(named: 'reason'),
            paymentMethod: 'pay_at_clinic',
          ),
        ).thenThrow(
          const ApiException(
            message: 'Already booked',
            statusCode: 409,
            errorCode: 'SLOT_ALREADY_BOOKED',
          ),
        );

        await tester.pumpWidget(
          wrapScreen(
            const DoctorDetailScreen(
              practitionerId: 'doc-1',
              initialDoctor: sampleDoctor,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Book').first);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).first,
          'Routine checkup',
        );
        await tester.tap(find.text('Pay at clinic'));
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, 'Confirm booking'),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(
              'This time slot is no longer available. Choose another slot.',
            ),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'MyAppointmentsScreen renders StatusChip, upcoming/past tabs, and cancels with required reason',
      (
        tester,
      ) async {
        when(
          () => mockRepo.cancelAppointment(
            appointmentId: any(named: 'appointmentId'),
            reason: any(named: 'reason'),
          ),
        ).thenAnswer(
          (_) async => AppointmentModel(
            id: futureBookedAppt.id,
            organizationId: futureBookedAppt.organizationId,
            patientId: futureBookedAppt.patientId,
            practitionerRoleId: futureBookedAppt.practitionerRoleId,
            practitioner: futureBookedAppt.practitioner,
            status: 'cancelled',
            appointmentType: 'in_person',
            startTime: futureBookedAppt.startTime,
            endTime: futureBookedAppt.endTime,
            cancelReason: 'Travel conflict',
          ),
        );

        await tester.pumpWidget(wrapScreen(const MyAppointmentsScreen()));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(AppStatusChip),
            matching: find.text('Booked'),
          ),
          findsOneWidget,
        );
        expect(find.text('Day • Rs 1,500'), findsOneWidget);

        await tester.tap(find.text('Cancel appointment'));
        await tester.pumpAndSettle();

        expect(find.text('Cancel appointment?'), findsOneWidget);

        // Submit blank reason -> validation blocks
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, 'Cancel appointment'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          ),
          findsOneWidget,
        );
        verifyNever(
          () => mockRepo.cancelAppointment(
            appointmentId: any(named: 'appointmentId'),
            reason: any(named: 'reason'),
          ),
        );

        // Enter cancel reason & confirm
        await tester.enterText(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          ),
          'Travel conflict',
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, 'Cancel appointment'),
          ),
        );
        await tester.pumpAndSettle();

        verify(
          () => mockRepo.cancelAppointment(
            appointmentId: 'appt-1',
            reason: 'Travel conflict',
          ),
        ).called(1);
        expect(
          find.text('Appointment cancelled. Check Past to see refund details.'),
          findsOneWidget,
        );
        expect(find.text('View Past'), findsOneWidget);
      },
    );

    testWidgets(
      'Urdu RTL renders localized labels, StatusChip, and 1,500 روپے format',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          wrapScreen(const MyAppointmentsScreen(), locale: const Locale('ur')),
        );
        await tester.pumpAndSettle();

        expect(
          Directionality.of(tester.element(find.byType(MyAppointmentsScreen))),
          TextDirection.rtl,
        );
        expect(find.text('میری اپائنٹمنٹس'), findsOneWidget);
        expect(find.text('دن • 1,500 روپے'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppStatusChip),
            matching: find.text('وقت طے ہے'),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('Doctor Schedule & Appointments Widget Tests', () {
    testWidgets(
      'DoctorScheduleScreen submits bulk slots and maps SLOT_OVERLAP inline',
      (
        tester,
      ) async {
        when(() => mockRepo.createDoctorSlots(any())).thenThrow(
          const ApiException(
            message: 'Overlap',
            statusCode: 409,
            errorCode: 'SLOT_OVERLAP',
          ),
        );

        await tester.pumpWidget(wrapScreen(const DoctorScheduleScreen()));
        await tester.pumpAndSettle();

        // Default 09:00 AM - 12:00 PM at 30 min = 6 slots preview
        expect(
          find.text('6 slots will be submitted for Asia/Karachi.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Save schedule slots'));
        await tester.pumpAndSettle();

        verify(() => mockRepo.createDoctorSlots(any())).called(1);
        expect(
          find.text(
            'This time slot overlaps with an existing availability slot.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DoctorAppointmentsScreen enables Complete after startTime and completes with notes',
      (
        tester,
      ) async {
        when(
          () => mockRepo.completeAppointment(
            appointmentId: any(named: 'appointmentId'),
            notes: any(named: 'notes'),
          ),
        ).thenAnswer(
          (_) async => AppointmentModel(
            id: startedBookedAppt.id,
            organizationId: startedBookedAppt.organizationId,
            patientId: startedBookedAppt.patientId,
            patient: startedBookedAppt.patient,
            practitionerRoleId: startedBookedAppt.practitionerRoleId,
            status: 'fulfilled',
            appointmentType: 'online',
            startTime: startedBookedAppt.startTime,
            endTime: startedBookedAppt.endTime,
            encounterId: 'enc-99',
          ),
        );

        await tester.pumpWidget(wrapScreen(const DoctorAppointmentsScreen()));
        await tester.pumpAndSettle();

        // Only the started appointment shows Complete action; future one shows hint
        expect(find.text('Complete appointment'), findsOneWidget);
        expect(
          find.text('Completion unlocks at the scheduled start time.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Complete appointment'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          ),
          'Follow-up complete',
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, 'Complete appointment'),
          ),
        );
        await tester.pumpAndSettle();

        verify(
          () => mockRepo.completeAppointment(
            appointmentId: 'appt-started',
            notes: 'Follow-up complete',
          ),
        ).called(1);
        expect(
          find.text('Appointment completed and encounter recorded.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DoctorFeesScreen loads and updates day and night consultation fees',
      (
        tester,
      ) async {
        when(
          () => mockRepo.updateMyPractitionerFees(
            feeAmount: any(named: 'feeAmount'),
            feeNightAmount: any(named: 'feeNightAmount'),
            serviceMode: any(named: 'serviceMode'),
            feeCurrency: any(named: 'feeCurrency'),
          ),
        ).thenAnswer(
          (_) async => const PractitionerMeModel(
            id: 'doc-1',
            givenName: 'Ayesha',
            familyName: 'Khan',
            category: 'psychiatrist',
            verificationStatus: 'approved',
            serviceMode: 'both',
            feeAmount: 1800,
            feeNightAmount: 2800,
          ),
        );

        await tester.pumpWidget(wrapScreen(const DoctorFeesScreen()));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(0), '1800');
        await tester.enterText(find.byType(TextFormField).at(1), '2800');
        await tester.tap(find.text('Save consultation fees'));
        await tester.pumpAndSettle();

        verify(
          () => mockRepo.updateMyPractitionerFees(
            feeAmount: 1800,
            feeNightAmount: 2800,
            serviceMode: 'both',
          ),
        ).called(1);
        expect(find.text('Consultation fees updated.'), findsOneWidget);
      },
    );
  });
}
