import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/router/auth_guard.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _tracked = <String>{};

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final requiredFields = ref.watch(profileActionProvider);
    final l10n = context.l10n;
    if (auth is! Authenticated) return const SizedBox.shrink();

    final fields = <String>{
      ...auth.user.missingFields,
      ...?requiredFields,
    };
    _tracked.addAll(fields);
    final details = {
      'full_name': (l10n.mobileFullName, '/phr/profile'),
      'date_of_birth': (l10n.mobileDateOfBirthRequired, '/phr/profile'),
      'sex': (l10n.mobileGender, '/phr/profile'),
      'nationality': (l10n.mobileNationalityRequired, '/phr/profile'),
      'national_id': (l10n.mobileNationalIdCnic, '/phr/profile'),
      'verified_phone': (l10n.c1VerifyPhone, '/profile/contact-verification'),
      'verified_email': (l10n.c1VerifyEmail, '/profile/contact-verification'),
      'category': (l10n.mobileCategory, '/profile/change-requests'),
      'registration_authority': (
        l10n.mobileCouncilRegistrationNumberRequired,
        '/profile/change-requests',
      ),
      'registration_number': (
        l10n.mobileCouncilRegistrationNumberRequired,
        '/profile/change-requests',
      ),
      'qualification': (
        l10n.mobilePersonalProfileQualifications,
        '/profile/change-requests',
      ),
      'specialization': (l10n.c1Specialization, '/profile/change-requests'),
      'practice_address': (l10n.c1PracticeAddress, null),
      'fee': (l10n.doctorFeesTitle, '/doctor/fees'),
      'credential_documents': (l10n.documentsTitle, null),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.c1CompleteProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_tracked.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(
                value: (_tracked.length - fields.length) / _tracked.length,
                semanticsLabel: l10n.c1CompleteProfile,
              ),
            ),
          if (auth.user.profileStatus == 'pending_review')
            Text(l10n.c1PendingReview),
          for (final field in fields)
            ListTile(
              leading: const Icon(Icons.radio_button_unchecked),
              title: Text(details[field]?.$1 ?? field.replaceAll('_', ' ')),
              onTap: switch (details[field]?.$2) {
                final String path => () async {
                  await context.push(path);
                  if (context.mounted) {
                    await ref
                        .read(authControllerProvider.notifier)
                        .refreshProfile();
                    if (context.mounted) {
                      ref.read(profileActionProvider.notifier).clear();
                    }
                  }
                },
                _ => null,
              },
            ),
          FilledButton(
            onPressed: () {
              ref.read(authRouterNotifierProvider).continueLater();
              context.go('/home');
            },
            child: Text(l10n.c1ContinueLater),
          ),
        ],
      ),
    );
  }
}
