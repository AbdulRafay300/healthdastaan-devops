import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/contract_errors.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/data/models/application_session_response.dart';

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final fixture = readJson('test/fixtures/s2_3_contract.json');

  test('decodes the limited login responses described by 50f4488', () {
    final variants = (fixture['login403'] as List).cast<Map<String, dynamic>>();
    for (final variant in variants) {
      final properties = variant['properties'] as Map<String, dynamic>;
      final code =
          (((properties['errorCode'] as Map<String, dynamic>)['enum']) as List)
              .single;
      final status =
          (((properties['practitionerStatus'] as Map<String, dynamic>)['enum'])
                  as List)
              .single;
      final json = <String, dynamic>{
        'statusCode': 403,
        'errorCode': code,
        'message': 'Untrusted message',
        'requestId': 'test',
        'applicationToken': 'fixture-credential',
        'practitionerStatus': status,
      };
      expect(ApplicationSessionResponse.fromLogin(403, json)?.status, status);
      expect(ApplicationSessionResponse.fromLogin(401, json), isNull);
      expect(
        ApplicationSessionResponse.fromLogin(403, {
          ...json,
          'refreshToken': 'invalid',
        }),
        isNull,
      );
    }
  });

  test(
    'ordinary OTP and malformed restricted OTP do not open an application',
    () {
      final variants = (fixture['verifyOtp200'] as List)
          .cast<Map<String, dynamic>>();
      expect(
        variants.last['required'],
        containsAll(['applicationToken', 'practitionerStatus']),
      );
      const ordinary = {'message': 'Verified', 'userId': 'fixture-user'};
      expect(ApplicationSessionResponse.fromOtp(ordinary), isNull);
      expect(
        ApplicationSessionResponse.fromOtp({
          ...ordinary,
          'applicationToken': 'fixture-credential',
          'practitionerStatus': 'pending',
        })?.status,
        'pending',
      );
    },
  );

  test('the allergy and vital fields match the request contract', () {
    final allergy =
        (fixture['allergy'] as Map<String, dynamic>)['properties']
            as Map<String, dynamic>;
    expect(allergy.keys, containsAll(['category', 'type', 'criticality']));
    final observation =
        (fixture['observation'] as Map<String, dynamic>)['properties']
            as Map<String, dynamic>;
    expect(
      (observation['codeSystem'] as Map<String, dynamic>)['enum'],
      contains('http://loinc.org'),
    );
    expect(
      (observation['unitCode'] as Map<String, dynamic>)['enum'],
      containsAll([
        '/min',
        'mm[Hg]',
        'Cel',
        'kg',
        'cm',
        'mg/dL',
        '%',
      ]),
    );
    expect(observation.containsKey('organizationId'), isFalse);
  });

  test(
    'every current error code has a message in both catalogue languages',
    () {
      const registry = '../healthdastaanbackend/docs/03-api/error-codes.json';
      final codes = File(registry).existsSync()
          ? (readJson(registry)['codes'] as List)
                .cast<Map<String, dynamic>>()
                .map(
                  (item) => item['code'] as String,
                )
          : (fixture['errorCodes'] as List).cast<String>();
      for (final code in codes) {
        final copy = contractErrorMessages[code];
        expect(copy, isNotNull, reason: code);
        expect(copy!.$1, isNotEmpty, reason: 'en/$code');
        expect(copy.$2, isNotEmpty, reason: 'ur/$code');
      }
    },
  );

  testWidgets('maps backend code in Urdu and hides the raw error message', (
    tester,
  ) async {
    late String expected;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ur'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            expected = context.l10n.errorOtpInvalid;
            return Text(
              localizedError(
                context,
                const ApiException(
                  message: 'Raw server diagnostic',
                  errorCode: 'OTP_INVALID',
                ),
              ),
            );
          },
        ),
      ),
    );
    expect(find.text(expected), findsOneWidget);
    expect(find.text('Raw server diagnostic'), findsNothing);
  });
}
