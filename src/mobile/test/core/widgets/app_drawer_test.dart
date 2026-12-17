import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_drawer.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';

class FakeAuthController extends AuthController {
  @override
  AuthState build() => const Authenticated(
        UserEntity(
          id: 'u-1',
          email: 'fatima@healthdastaan.com',
          roles: ['patient', 'practitioner'],
          givenName: 'Fatima',
          familyName: 'Zahra',
        ),
      );
}

void main() {
  Widget createWidgetUnderTest() {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
            appBar: AppBar(title: const Text('Home')),
            drawer: const AppDrawer(),
          ),
        ),
        GoRoute(
          path: '/book-of-life',
          builder: (context, state) => const Scaffold(body: Text('Book of Life Screen')),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(FakeAuthController.new),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets('renders AppDrawer header with user name, email, and dual role badge', (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    // Open drawer
    tester.firstState<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('Fatima Zahra'), findsOneWidget);
    expect(find.text('fatima@healthdastaan.com'), findsOneWidget);
    expect(find.text('PATIENT & DOCTOR'), findsOneWidget);
    expect(find.text('HealthDastaan v1.0.0'), findsOneWidget);
  });
}
