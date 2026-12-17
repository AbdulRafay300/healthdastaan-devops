import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';
import 'package:healthdastaan/features/consent/presentation/consent_labels.dart';

/// Doctor's Shared Patients list using GET /v1/shared/patients (UC-08).
class SharedPatientsScreen extends ConsumerWidget {
  const SharedPatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sharedAsync = ref.watch(sharedPatientsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.mobileSharedPatients)),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(sharedPatientsControllerProvider.notifier).refresh(),
        child: sharedAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(DesignTokens.space20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () => ref
                    .read(sharedPatientsControllerProvider.notifier)
                    .refresh(),
              ),
            ],
          ),
          data: (patients) {
            if (patients.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(DesignTokens.space20),
                children: [
                  AppEmptyState(
                    title: context.l10n.mobileNoSharedPatients,
                    description: context
                        .l10n
                        .mobilePatientsWhoGrantYouActiveClinicalConsentWillAppearHere,
                    icon: Icons.people_outline_rounded,
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(DesignTokens.space16),
              itemCount: patients.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: DesignTokens.space12),
              itemBuilder: (ctx, idx) {
                final patient = patients[idx];
                final gender = genderLabel(ctx, patient.gender);
                final age = patient.age;
                return AppCard(
                  onTap: () => context.push(
                    Uri(
                      path: '/shared/patient-summary',
                      queryParameters: {
                        'patientId': patient.patientId,
                        'name': patient.displayName,
                      },
                    ).toString(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person_rounded, size: 28),
                          const SizedBox(width: DesignTokens.space12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  patient.displayName,
                                  style: Theme.of(ctx).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (gender != null)
                                  Text(
                                    gender,
                                    style: Theme.of(ctx).textTheme.bodySmall,
                                  ),
                                if (age != null)
                                  Text(
                                    ctx.l10n.sharedPatientAge(age),
                                    style: Theme.of(ctx).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                      if (patient.consents.isNotEmpty) ...[
                        const SizedBox(height: DesignTokens.space8),
                        AppSectionHeader(title: ctx.l10n.sharedPatientScope),
                        for (final consent in patient.consents)
                          Wrap(
                            spacing: DesignTokens.space8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(consentScopeLabel(ctx, consent.dataType)),
                              AppStatusChip(
                                domain: StatusDomain.consentAccess,
                                value: consent.accessType,
                              ),
                            ],
                          ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
