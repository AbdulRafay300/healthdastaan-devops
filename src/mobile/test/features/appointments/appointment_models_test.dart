import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/data/models/availability_slot_model.dart';
import 'package:healthdastaan/features/appointments/data/models/practitioner_me_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
  });

  group('M7-2 Appointments Contract & Domain Model Tests', () {
    test('DirectoryPractitionerModel parses day and night fees', () {
      final doc = DirectoryPractitionerModel.fromJson(const <String, dynamic>{
        'id': '99999999-9999-4999-8999-999999999999',
        'givenName': 'Ayesha',
        'familyName': 'Khan',
        'category': 'psychiatrist',
        'qualification': 'MBBS, FCPS',
        'serviceMode': 'both',
        'feeAmount': 1500,
        'feeNightAmount': 2500,
        'feeCurrency': 'PKR',
      });

      expect(doc.fullName, 'Ayesha Khan');
      expect(doc.feeAmount, 1500.0);
      expect(doc.feeNightAmount, 2500.0);
      expect(doc.feeCurrency, 'PKR');
      expect(doc.serviceMode, 'both');
    });

    test('AvailabilitySlotModel parses GET /directory/practitioners/:id/slots payload', () {
      final slot = AvailabilitySlotModel.fromJson(const <String, dynamic>{
        'id': 'aaaaaaaa-1111-4111-8111-aaaaaaaaaaaa',
        'organizationId': 'bbbbbbbb-1111-4111-8111-bbbbbbbbbbbb',
        'organizationName': 'Karachi Wellness Clinic',
        'organizationCity': 'Karachi',
        'practitionerRoleId': 'cccccccc-1111-4111-8111-cccccccccccc',
        'startTime': '2026-12-10T17:00:00.000Z', // 22:00 PKT (Night)
        'endTime': '2026-12-10T17:30:00.000Z',
        'slotType': 'online',
        'isBooked': false,
        'feeAmount': 1500,
        'feeBand': 'night',
      });

      expect(slot.isOnline, isTrue);
      expect(slot.isNightBand, isTrue);
      expect(slot.isBooked, isFalse);
      expect(slot.feeAmount, 1500.0);
      expect(slot.feeBand, 'night');
      expect(slot.organizationName, 'Karachi Wellness Clinic');
    });

    test('AppointmentModel parses POST /appointments and POST /complete responses', () {
      final booked = AppointmentModel.fromJson(const <String, dynamic>{
        'id': 'dddddddd-1111-4111-8111-dddddddddddd',
        'organizationId': 'bbbbbbbb-1111-4111-8111-bbbbbbbbbbbb',
        'organizationName': 'Karachi Wellness Clinic',
        'patientId': 'eeeeeeee-1111-4111-8111-eeeeeeeeeeee',
        'practitionerRoleId': 'cccccccc-1111-4111-8111-cccccccccccc',
        'practitioner': <String, dynamic>{
          'id': '99999999-9999-4999-8999-999999999999',
          'givenName': 'Ayesha',
          'familyName': 'Khan',
          'category': 'psychiatrist',
          'qualification': 'MBBS, FCPS',
        },
        'slotId': 'aaaaaaaa-1111-4111-8111-aaaaaaaaaaaa',
        'status': 'booked',
        'appointmentType': 'online',
        'reason': 'Sleep and anxiety review',
        'startTime': '2026-12-15T10:00:00.000Z',
        'endTime': '2026-12-15T10:30:00.000Z',
        'meetingLink': 'https://meet.jit.si/healthdastaan-room-1',
        'feeAmount': 1500,
        'feeCurrency': 'PKR',
        'feeBand': 'day',
      });

      expect(booked.status, 'booked');
      expect(booked.isOnline, isTrue);
      expect(booked.isNightBand, isFalse);
      expect(booked.feeAmount, 1500.0);
      expect(booked.practitioner?.displayName, 'Ayesha Khan');
      expect(booked.canCancelAt(DateTime.utc(2026, 12, 15, 9, 59)), isTrue);
      expect(booked.canCancelAt(DateTime.utc(2026, 12, 15, 10)), isFalse);
      expect(booked.canCompleteAt(DateTime.utc(2026, 12, 15, 9, 59)), isFalse);
      expect(booked.canCompleteAt(DateTime.utc(2026, 12, 15, 10)), isTrue);

      final fulfilled = AppointmentModel.fromJson(const <String, dynamic>{
        'id': 'dddddddd-1111-4111-8111-dddddddddddd',
        'organizationId': 'bbbbbbbb-1111-4111-8111-bbbbbbbbbbbb',
        'patientId': 'eeeeeeee-1111-4111-8111-eeeeeeeeeeee',
        'patient': <String, dynamic>{
          'id': 'eeeeeeee-1111-4111-8111-eeeeeeeeeeee',
          'givenName': 'Ali',
          'familyName': 'Raza',
          'gender': 'male',
        },
        'practitionerRoleId': 'cccccccc-1111-4111-8111-cccccccccccc',
        'status': 'fulfilled',
        'appointmentType': 'in_person',
        'startTime': '2026-12-15T10:00:00.000Z',
        'endTime': '2026-12-15T10:30:00.000Z',
        'encounter': <String, dynamic>{
          'id': 'ffffffff-1111-4111-8111-ffffffffffff',
          'status': 'finished',
          'encounterClass': 'ambulatory',
        },
      });

      expect(fulfilled.status, 'fulfilled');
      expect(fulfilled.patient?.displayName, 'Ali Raza');
      expect(fulfilled.encounterId, 'ffffffff-1111-4111-8111-ffffffffffff');
      expect(fulfilled.isUpcomingAt(DateTime.utc(2026, 12, 15, 10)), isFalse);
      expect(fulfilled.canCancelAt(DateTime.utc(2026, 12, 15, 9)), isFalse);
    });

    test('PractitionerMeModel parses nested active role day and night fees', () {
      final me = PractitionerMeModel.fromJson(const <String, dynamic>{
        'id': '99999999-9999-4999-8999-999999999999',
        'givenName': 'Ayesha',
        'familyName': 'Khan',
        'category': 'psychiatrist',
        'verificationStatus': 'approved',
        'roles': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'role-1',
            'organizationId': 'org-1',
            'isActive': true,
            'serviceMode': 'both',
            'feeAmount': '1500.00',
            'feeNightAmount': '2500.00',
            'feeCurrency': 'PKR',
          },
        ],
      });

      expect(me.feeAmount, 1500.0);
      expect(me.feeNightAmount, 2500.0);
      expect(me.serviceMode, 'both');
      expect(me.feeCurrency, 'PKR');
    });

    test('CreateSlotInput.generateBulkPkt splits window into contiguous 30-minute UTC slots from Asia/Karachi', () {
      final generated = CreateSlotInput.generateBulkPkt(
        year: 2026,
        month: 12,
        day: 10,
        startHour: 21,
        startMinute: 30,
        endHour: 23,
        endMinute: 0,
        intervalMinutes: 30,
        slotType: 'online',
        meetingLink: 'https://meet.jit.si/test-room',
      );

      expect(generated.length, 3);
      // 21:30 PKT == 16:30 UTC
      expect(generated[0].startTime, DateTime.utc(2026, 12, 10, 16, 30));
      expect(generated[0].endTime, DateTime.utc(2026, 12, 10, 17));
      // 22:00 PKT == 17:00 UTC
      expect(generated[1].startTime, DateTime.utc(2026, 12, 10, 17));
      expect(generated[1].endTime, DateTime.utc(2026, 12, 10, 17, 30));
      // 22:30 PKT == 17:30 UTC
      expect(generated[2].startTime, DateTime.utc(2026, 12, 10, 17, 30));
      expect(generated[2].endTime, DateTime.utc(2026, 12, 10, 18));
      expect(generated[0].toJson()['meetingLink'], 'https://meet.jit.si/test-room');
    });

    test('DisplayFormats formats PKR currency and Asia/Karachi day boundaries', () {
      expect(DisplayFormats.currencyAmount(1500, 'en'), 'Rs 1,500');
      expect(DisplayFormats.currencyAmount(1500, 'ur'), '1,500 روپے');

      // 2026-12-10T19:30:00Z is 2026-12-11 00:30 AM PKT
      final lateUtc = DateTime.utc(2026, 12, 10, 19, 30);
      expect(DisplayFormats.pakistanDayKey(lateUtc), '2026-12-11');
      expect(DisplayFormats.pakistanTime(lateUtc, 'en'), '12:30 AM');
    });

    test('Urdu appointment ranges preserve clock order and the PKT label', () {
      final start = DateTime.utc(2026, 12, 10, 16, 30);
      final end = DateTime.utc(2026, 12, 10, 17);

      expect(
        DisplayFormats.pakistanTimeRange(start, end, 'ur'),
        '\u20669:30 PM – 10:00 PM (PKT)\u2069',
      );
      expect(
        DisplayFormats.pakistanTimeRange(start, end, 'en'),
        '9:30 PM – 10:00 PM (PKT)',
      );
      expect(
        DisplayFormats.pakistanDateTime(start, 'ur', includeTimezone: true),
        '${DisplayFormats.pakistanDayHeader(start, 'ur')}، \u20669:30 PM PKT\u2069',
      );
    });
  });
}
