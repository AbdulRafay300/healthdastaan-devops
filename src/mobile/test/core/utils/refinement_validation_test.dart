import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/l10n/contract_errors.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/features/auth/presentation/practitioner_reference_fields.dart';

void main() {
  test('contact and identity formats match the published contract', () {
    for (final phone in ['0300-0000000', '03000000000', '+923000000000']) {
      expect(RefinementValidation.phone(phone), '+923000000000');
    }
    expect(RefinementValidation.phone('+15550000000'), isNull);
    expect(
      RefinementValidation.email(' Patient@Example.invalid '),
      'patient@example.invalid',
    );
    expect(RefinementValidation.email('a' * 240 + '@example.invalid'), isNull);
    expect(RefinementValidation.email('invalid'), isNull);
    expect(RefinementValidation.cnic('00000-0000000-1'), '0000000000001');
    expect(RefinementValidation.cnic('0000000000001'), '0000000000001');
    expect(RefinementValidation.cnic('00000-00000001'), isNull);
    expect(RefinementValidation.passport(' ab0001 '), 'AB0001');
    expect(RefinementValidation.passport('A12'), isNull);
    expect(RefinementValidation.passport('ABC0123456'), isNull);
    expect(RefinementValidation.passport('ABC-001'), isNull);
  });

  test('names, birth dates, PMDC, fees and qualification years', () {
    expect(RefinementValidation.name('علی خان'), isTrue);
    expect(RefinementValidation.name("Anne-Marie D'Arcy"), isTrue);
    expect(RefinementValidation.name('A'), isFalse);
    expect(RefinementValidation.name('Ali2'), isFalse);
    expect(RefinementValidation.name('a' * 101), isFalse);
    final now = DateTime(2026, 12, 12);
    expect(RefinementValidation.birthDate(now, now), isTrue);
    expect(RefinementValidation.birthDate(DateTime(1906, 12, 12), now), isTrue);
    expect(
      RefinementValidation.birthDate(DateTime(1906, 12, 11), now),
      isFalse,
    );
    expect(
      RefinementValidation.birthDate(DateTime(2026, 12, 13), now),
      isFalse,
    );
    expect(RefinementValidation.pmdc(' 12345-p '), isTrue);
    expect(RefinementValidation.pmdc('12345678-P'), isFalse);
    expect(RefinementValidation.pmdc('12345-123'), isFalse);
    expect(RefinementValidation.fee('0'), isTrue);
    expect(RefinementValidation.fee('50000'), isTrue);
    for (final fee in ['50001', '100.5', '-1', 'PKR 20', 'NaN']) {
      expect(RefinementValidation.fee(fee), isFalse);
    }
    expect(
      RefinementValidation.qualificationYear(2016, DateTime(2000), 2026),
      isTrue,
    );
    expect(
      RefinementValidation.qualificationYear(2015, DateTime(2000), 2026),
      isFalse,
    );
    expect(
      RefinementValidation.qualificationYear(2027, DateTime(2000), 2026),
      isFalse,
    );
    expect(RefinementValidation.qualificationYear(2020, null, 2026), isFalse);
  });

  test('every vital range includes boundaries and only the published unit', () {
    const rules = [
      ('8480-6', 50.0, 260.0, 'mm[Hg]'),
      ('8462-4', 30.0, 160.0, 'mm[Hg]'),
      ('8867-4', 25.0, 250.0, '/min'),
      ('8310-5', 30.0, 45.0, 'Cel'),
      ('8310-5', 86.0, 113.0, '[degF]'),
      ('59408-5', 50.0, 100.0, '%'),
      ('2339-0', 20.0, 600.0, 'mg/dL'),
      ('29463-7', 0.5, 400.0, 'kg'),
      ('8302-2', 30.0, 250.0, 'cm'),
    ];
    for (final (code, min, max, unit) in rules) {
      expect(RefinementValidation.vital(code, min, unit), isTrue);
      expect(RefinementValidation.vital(code, max, unit), isTrue);
      expect(RefinementValidation.vital(code, min - 0.1, unit), isFalse);
      expect(RefinementValidation.vital(code, max + 0.1, unit), isFalse);
      expect(RefinementValidation.vital(code, min, 'invalid'), isFalse);
      expect(RefinementValidation.vital(code, double.nan, unit), isFalse);
    }
    expect(RefinementValidation.bloodPressure(120, 80), isTrue);
    expect(RefinementValidation.bloodPressure(80, 80), isFalse);
    final birth = DateTime(2000);
    final now = DateTime(2026, 12, 12);
    expect(RefinementValidation.measurementTime(birth, now, birth), isTrue);
    expect(
      RefinementValidation.measurementTime(DateTime(1999), now, birth),
      isFalse,
    );
    expect(
      RefinementValidation.measurementTime(DateTime(2027), now, birth),
      isFalse,
    );
  });

  test(
    'reference choices intersect active options and explicit category relationships',
    () {
      const references = PractitionerReferences(
        [
          {
            'code': 'example_category',
            'qualifications': [
              {'qualificationCode': 'OTHER'},
            ],
            'specializations': [
              {'specializationCode': 'allowed'},
            ],
          },
        ],
        [
          (code: 'OTHER', display: 'Other'),
          (code: 'unmapped', display: 'Unmapped'),
        ],
        [
          (code: 'allowed', display: 'Allowed'),
          (code: 'unmapped', display: 'Unmapped'),
        ],
      );
      expect(
        references
            .compatible('example_category', qualification: true)
            .single
            .code,
        'OTHER',
      );
      expect(
        references
            .compatible('example_category', qualification: false)
            .single
            .code,
        'allowed',
      );
      expect(references.compatible('unknown', qualification: false), isEmpty);
      expect(
        PractitionerReferences.options([
          {'active': false, 'code': 'inactive', 'display': 'Inactive'},
        ]),
        isEmpty,
      );
    },
  );

  test('all 96 published error codes provide English and Urdu', () {
    expect(contractErrorMessages, hasLength(96));
    for (final (english, urdu) in contractErrorMessages.values) {
      expect(english.trim(), isNotEmpty);
      expect(urdu.trim(), isNotEmpty);
    }
  });
}
