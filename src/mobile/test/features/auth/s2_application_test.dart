import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/core/widgets/clinical_file_picker.dart';
import 'package:healthdastaan/features/auth/data/practitioner_application_client.dart';
import 'package:healthdastaan/features/auth/presentation/awaiting_approval_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockStorage extends Mock implements SecureStorage {}

class _MockApplicationClient extends Mock
    implements PractitionerApplicationClient {}

void main() {
  test(
    'limited bearer rejects unapproved operations before reading storage',
    () async {
      final dio = _MockDio();
      final secure = _MockStorage();
      final client = PractitionerApplicationClient(
        dio,
        TokenStorage(secure),
        Uri.parse('https://example.test/v1'),
      );
      for (final (method, path) in [
        ('GET', '/v1/phr/observations'),
        ('GET', '/v1/shared/patients'),
        ('GET', '/v1/practitioners/me'),
        ('POST', '/v1/auth/logout'),
        ('GET', '/v1/practitioners/me/credentials'),
        ('POST', '/v1/practitioners/me/application'),
        ('DELETE', '/v1/practitioners/me/credentials/not-a-uuid'),
        ('POST', '/v1/practitioners/me/credentials?target=other'),
        ('GET', 'https://example.test/v1/practitioners/me/application'),
      ]) {
        await expectLater(
          client.request(method, path),
          throwsA(isA<ForbiddenException>()),
        );
      }
      verifyZeroInteractions(secure);
      verifyZeroInteractions(dio);
    },
  );

  test('sends the separate bearer only to the configured gateway', () async {
    final secure = _MockStorage();
    when(
      () => secure.read(key: 'hd_application_token'),
    ).thenAnswer((_) async => 'fixture-limited');
    final options = <RequestOptions>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            options.add(request);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                statusCode: 200,
                data: {'data': <String, dynamic>{}},
              ),
            );
          },
        ),
      );
    addTearDown(dio.close);
    final client = PractitionerApplicationClient(
      dio,
      TokenStorage(secure),
      Uri.parse('https://example.test/v1'),
    );
    const credential = '00000000-0000-4000-8000-000000000000';
    for (final (method, path) in [
      ('GET', '/v1/practitioners/me/application'),
      ('POST', '/v1/practitioners/me/credentials'),
      ('DELETE', '/v1/practitioners/me/credentials/$credential'),
      ('POST', '/v1/practitioners/me/application/resubmit'),
    ]) {
      await client.request(method, path);
      expect(options.last.method, method);
      expect(options.last.uri.toString(), 'https://example.test$path');
      expect(options.last.headers['Authorization'], 'Bearer fixture-limited');
      expect(options.last.followRedirects, isFalse);
    }
    expect(options, hasLength(4));
    verifyNever(() => secure.read(key: 'hd_access_token'));
  });
  test('credential file rejects an invalid signature and unsupported type', () {
    final pdf = Uint8List.fromList([37, 80, 68, 70, 45]);
    expect(
      ClinicalFile.validated('credential.pdf', pdf).mimeType,
      'application/pdf',
    );
    expect(
      () => ClinicalFile.validated('credential.png', pdf),
      throwsA(isA<ApiException>()),
    );
    expect(
      () => ClinicalFile.validated('credential.svg', pdf),
      throwsA(isA<ApiException>()),
    );
    expect(
      () => ClinicalFile.validated('credential.pdf', Uint8List(0)),
      throwsA(isA<ApiException>()),
    );
  });

  testWidgets('shows application loading and pending credential controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final client = _MockApplicationClient();
    final result = Completer<Map<String, dynamic>>();
    when(
      () => client.request('GET', '/v1/practitioners/me/application'),
    ).thenAnswer((_) => result.future);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          practitionerApplicationClientProvider.overrideWithValue(client),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AwaitingApprovalScreen(),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    result.complete({
      'verificationStatus': 'pending',
      'credentials': [
        {
          'id': 'local-test',
          'docType': 'degree',
          'fileName': 'degree.pdf',
          'status': 'pending',
        },
      ],
    });
    await tester.pumpAndSettle();
    expect(find.text('degree.pdf'), findsOneWidget);
    expect(find.byTooltip('Replace'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
  });
}
