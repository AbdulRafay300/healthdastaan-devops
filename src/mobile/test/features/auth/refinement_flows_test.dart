import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/router/auth_guard.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/core/widgets/public_feature_gate.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/appointments/presentation/test_payment_sheet.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/auth/presentation/cnic_reveal.dart';
import 'package:healthdastaan/features/auth/presentation/complete_profile_screen.dart';
import 'package:healthdastaan/features/auth/presentation/profile_change_screen.dart';
import 'package:healthdastaan/features/auth/presentation/verify_otp_screen.dart';
import 'package:healthdastaan/features/phr/data/models/record_origin.dart';
import 'package:healthdastaan/features/phr/presentation/record_actions.dart';

class _Auth extends AuthController {
  _Auth(this.initial);
  final AuthState initial;
  final verified = <String>[];

  @override
  AuthState build() => initial;

  void expire() => state = const Unauthenticated();

  @override
  Future<Set<String>?> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
    String channel = 'phone',
  }) async {
    verified.add(channel);
    return {'phone', 'email'}..removeAll(verified);
  }

  @override
  Future<bool> hasApplicationSession() async => false;
}

class _Api extends RefinementApi {
  _Api() : super(Dio());
  final calls = <(String, Map<String, Object?>?)>[];
  static const number = '00000-0000000-1';

  @override
  Future<Object?> request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
  }) async {
    calls.add((path, body));
    return switch (path) {
      '/me/identity/reveal' => {'identityType': 'cnic', 'value': number},
      '/payments' => {'id': 'payment', 'status': 'pending'},
      '/payments/payment/test-result' => {
        'status': switch (body?['outcome']) {
          'success' => 'paid',
          'failure' => 'failed',
          _ => 'cancelled',
        },
      },
      '/features' => [
        {'key': 'payments', 'enabled': false},
      ],
      _ => <Object?>[],
    };
  }
}

const _patient = Authenticated(UserEntity(id: 'patient'));

Widget _build(Widget child, _Auth auth, _Api api) => ProviderScope(
  overrides: [
    authControllerProvider.overrideWith(() => auth),
    refinementApiProvider.overrideWithValue(api),
  ],
  child: MaterialApp(
    navigatorObservers: [identityRouteObserver],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  testWidgets('signup keeps email verification open after the phone succeeds', (
    tester,
  ) async {
    final auth = _Auth(
      const AuthOtpRequired(
        userId: 'challenge',
        identifier: '+923000000000',
        phone: '+923000000000',
        email: 'patient@example.invalid',
      ),
    );
    await tester.pumpWidget(_build(const VerifyOtpScreen(), auth, _Api()));
    expect(find.text('Verify phone'), findsOneWidget);
    expect(find.text('Verify email'), findsOneWidget);
    final phone = find.descendant(
      of: find.byKey(const ValueKey('otp-phone')),
      matching: find.byType(EditableText),
    );
    await tester.enterText(phone, '123456');
    await tester.tap(find.text('Verify & Activate Account').first);
    await tester.pumpAndSettle();
    expect(auth.verified, ['phone']);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.byKey(const ValueKey('otp-email')), findsOneWidget);
  });

  testWidgets(
    'router uses server profile status and explains missing contact',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _Auth(
              const Authenticated(
                UserEntity(
                  id: 'patient',
                  profileStatus: 'incomplete',
                  missingFields: ['verified_email'],
                ),
              ),
            ),
          ),
        ],
      );
      final guard = container.read(authRouterNotifierProvider);
      final router = GoRouter(
        initialLocation: '/home',
        redirect: guard.redirect,
        refreshListenable: guard,
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const Scaffold(body: Text('Home')),
          ),
          GoRoute(
            path: '/profile/complete',
            builder: (_, _) => const CompleteProfileScreen(),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Verify email'), findsOneWidget);
      await tester.tap(find.text('Continue later'));
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
      container.read(profileActionProvider.notifier).missingFields = [
        'verified_phone',
      ];
      await tester.pumpAndSettle();
      expect(find.text('Verify phone'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      router.dispose();
      container.dispose();
    },
  );

  testWidgets(
    'CNIC appears after re-confirmation and disappears on timeout and expiry',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final auth = _Auth(_patient);
      final api = _Api();
      await tester.pumpWidget(
        _build(const CnicRevealDialog(masked: '*****-*******-1'), auth, api),
      );
      expect(find.text(_Api.number), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Reveal your CNIC'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your current password.'), findsOneWidget);
      Future<void> reveal() async {
        await tester.enterText(find.byType(TextField), 'synthetic password');
        await tester.tap(find.widgetWithText(FilledButton, 'Reveal your CNIC'));
        await tester.pumpAndSettle();
        expect(find.text(_Api.number), findsOneWidget);
      }

      await reveal();
      expect(api.calls.single.$1, '/me/identity/reveal');
      await tester.pump(const Duration(seconds: 30));
      expect(find.text(_Api.number), findsNothing);
      await reveal();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(find.text(_Api.number), findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await reveal();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      final route = navigator.push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold()),
      );
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      await route;
      expect(find.text(_Api.number), findsNothing);
      await reveal();
      auth.expire();
      await tester.pumpAndSettle();
      expect(find.text(_Api.number), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'patient records offer edit, older records require a reason, clinician records offer a request',
    (tester) async {
      final now = DateTime.now();
      final api = _Api();
      await tester.pumpWidget(
        _build(
          Scaffold(
            body: Column(
              children: [
                RecordActions(
                  kind: RecordKind.condition,
                  id: 'new',
                  onChanged: () {},
                  origin: RecordOrigin(
                    organizationId: '00000000-0000-4000-8000-000000000001',
                    authorId: 'patient',
                    createdAt: now.subtract(const Duration(minutes: 1)),
                  ),
                ),
                RecordActions(
                  kind: RecordKind.document,
                  id: 'older',
                  onChanged: () {},
                  origin: RecordOrigin(
                    organizationId: '00000000-0000-4000-8000-000000000001',
                    authorId: 'patient',
                    createdAt: now.subtract(const Duration(days: 2)),
                  ),
                ),
                RecordActions(
                  kind: RecordKind.allergy,
                  id: 'clinician',
                  onChanged: () {},
                  origin: const RecordOrigin(
                    organizationId: 'clinic',
                    authorId: 'doctor',
                  ),
                ),
              ],
            ),
          ),
          _Auth(_patient),
          api,
        ),
      );
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Correct this entry'), findsOneWidget);
      await tester.tap(find.text('Request a correction'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'Synthetic amendment request',
      );
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(
        api.calls.single.$1,
        '/phr/records/allergy/clinician/correction-requests',
      );
    },
  );

  testWidgets('locked patient fields link to a change request', (tester) async {
    await tester.pumpWidget(
      _build(const ProfileChangeScreen(), _Auth(_patient), _Api()),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(4));
    expect(find.text('Locked after verification'), findsNWidgets(4));
  });

  for (final (action, outcome, result) in [
    ('Simulate success', 'success', 'Paid'),
    ('Simulate failure', 'failure', 'Failed'),
    ('Simulate cancellation', 'cancel', 'Cancelled'),
  ]) {
    testWidgets('test checkout displays the server result for $outcome', (
      tester,
    ) async {
      final api = _Api();
      final appointment = AppointmentModel.fromJson({
        'id': 'appointment',
        'paymentHoldUntil': DateTime.now()
            .add(const Duration(minutes: 2))
            .toIso8601String(),
      });
      await tester.pumpWidget(
        _build(
          Scaffold(body: TestPaymentSheet(appointment: appointment)),
          _Auth(_patient),
          api,
        ),
      );
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(find.text(result), findsOneWidget);
      expect(find.text('View my appointments'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(api.calls.first.$2?['idempotencyKey'], 'appointment');
      expect(api.calls.last.$2?['outcome'], outcome);
    });
  }

  test('explicitly disabled public payment flag remains false', () async {
    final container = ProviderContainer(
      overrides: [
        refinementApiProvider.overrideWithValue(_Api()),
      ],
    );
    addTearDown(container.dispose);
    expect(await container.read(publicFeaturesProvider.future), {
      'payments': false,
    });
  });

  testWidgets(
    'a disabled feature displays the catalogue message instead of its entry point',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        _build(
          const PublicFeatureGate(
            feature: 'payments',
            child: Text('Protected action'),
          ),
          _Auth(_patient),
          api,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Protected action'), findsNothing);
      expect(find.text('Temporarily unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    },
  );
}
