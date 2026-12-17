import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/auth/presentation/profile_labels.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/presentation/audit_labels.dart';

void main() {
  testWidgets('maps known Urdu labels and retains unknown clinical displays', (
    tester,
  ) async {
    late BuildContext screen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ur'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            screen = context;
            return const SizedBox();
          },
        ),
      ),
    );
    final l10n = screen.l10n;
    expect(
      l10n.identifierExample('x@example.com', '+923001234567'),
      contains('یا'),
    );
    expect(
      observationLabel(screen, '8867-4', 'Heart rate'),
      l10n.recordHeartRate,
    );
    expect(
      observationLabel(screen, 'custom', 'Recorded by clinic'),
      'Recorded by clinic',
    );
    expect(documentLabel(screen, 'lab_report'), l10n.mobileLabReport);
    expect(genderLabel(screen, 'female'), l10n.mobileFemale);
    expect(l10n.sharedPatientAge(2), contains('2'));
    expect(
      profileName(
        screen,
        const UserEntity(id: 'fixture', phoneNumber: '+923001234567'),
      ),
      '+92 3XX XXXXX67',
    );
    expect(
      auditActionLabel(screen, 'PHR_OBSERVATION_CREATE'),
      l10n.auditRecordCreated,
    );
    expect(
      auditResourceLabel(screen, 'Observation'),
      l10n.mobileVitalsLabFindings,
    );
    final audit = AccessLogModel.fromJson(const {
      'actorUser': {'fullName': 'Fixture', 'role': 'practitioner'},
    });
    expect(
      auditActorLabel(screen, audit),
      l10n.auditActorWithRole('Fixture', l10n.mobilePractitioner),
    );
  });
}
