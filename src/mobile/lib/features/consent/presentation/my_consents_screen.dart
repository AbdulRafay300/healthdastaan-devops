import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/my_consents_controller.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/presentation/consent_labels.dart';

/// Screen listing all consents granted by the authenticated patient.
class MyConsentsScreen extends ConsumerStatefulWidget {
  const MyConsentsScreen({super.key});

  @override
  ConsumerState<MyConsentsScreen> createState() => _MyConsentsScreenState();
}

class _MyConsentsScreenState extends ConsumerState<MyConsentsScreen> {
  String? _selectedStatus; // null = all, 'active', 'withdrawn', 'expired'

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final consentsAsync = ref.watch(myConsentsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileConsentPrivacyGovernance),
        actions: [
          IconButton(
            tooltip: context.l10n.mobileViewAccessAuditLog,
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/consent/access-log'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: const Icon(Icons.add_moderator_rounded),
        label: Text(
          context.l10n.mobileGrantNewAccess,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        onPressed: () => context.push('/consent/grant'),
      ),
      body: Column(
        children: [
          // Filter Chips Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space16,
              vertical: DesignTokens.space12,
            ),
            color: colorScheme.surfaceContainerLow,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: context.l10n.mobileAllConsents,
                    isSelected: _selectedStatus == null,
                    onSelected: () {
                      setState(() => _selectedStatus = null);
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .filterByStatus(null),
                      );
                    },
                  ),
                  const SizedBox(width: DesignTokens.space8),
                  _FilterChip(
                    label: context.l10n.mobileActive,
                    isSelected: _selectedStatus == 'active',
                    onSelected: () {
                      setState(() => _selectedStatus = 'active');
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .filterByStatus('active'),
                      );
                    },
                  ),
                  const SizedBox(width: DesignTokens.space8),
                  _FilterChip(
                    label: context.l10n.mobileWithdrawn,
                    isSelected: _selectedStatus == 'withdrawn',
                    onSelected: () {
                      setState(() => _selectedStatus = 'withdrawn');
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .filterByStatus('withdrawn'),
                      );
                    },
                  ),
                  const SizedBox(width: DesignTokens.space8),
                  _FilterChip(
                    label: context.l10n.mobileExpired,
                    isSelected: _selectedStatus == 'expired',
                    onSelected: () {
                      setState(() => _selectedStatus = 'expired');
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .filterByStatus('expired'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Main Consents List
          Expanded(
            child: consentsAsync.when(
              data: (paginatedList) {
                if (paginatedList.items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(myConsentsControllerProvider.notifier)
                        .refresh(),
                    child: ListView(
                      padding: const EdgeInsets.all(DesignTokens.space32),
                      children: [
                        const SizedBox(height: 40),
                        AppEmptyState(
                          icon: Icons.shield_outlined,
                          title: context.l10n.mobileNoConsentsGrantedYet,
                          description: context
                              .l10n
                              .mobileYouHoldAbsoluteControlOverYourHealthRecordsGrantAccessToTrustedDoctorsOrHealthcareFacilitiesWhenYouNeedMedicalCare,
                          actionLabel: _selectedStatus != null
                              ? context.l10n.clearFilters
                              : context.l10n.mobileGrantNewAccess,
                          onActionPressed: _selectedStatus != null
                              ? () {
                                  setState(() => _selectedStatus = null);
                                  unawaited(
                                    ref
                                        .read(
                                          myConsentsControllerProvider.notifier,
                                        )
                                        .filterByStatus(null),
                                  );
                                }
                              : () => context.push('/consent/grant'),
                        ),
                      ],
                    ),
                  );
                }

                return NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .loadNextPage(),
                      );
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => ref
                        .read(myConsentsControllerProvider.notifier)
                        .refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(DesignTokens.space16),
                      itemCount: paginatedList.items.length,
                      itemBuilder: (context, index) {
                        final consent = paginatedList.items[index];
                        return _ConsentCard(
                          consent: consent,
                          onTap: () =>
                              context.push('/consent/detail', extra: consent),
                        );
                      },
                    ),
                  ),
                );
              },
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => RefreshIndicator(
                onRefresh: () =>
                    ref.read(myConsentsControllerProvider.notifier).refresh(),
                child: ListView(
                  padding: const EdgeInsets.all(DesignTokens.space24),
                  children: [
                    const SizedBox(height: 40),
                    AppErrorState(
                      errorMessage: localizedError(context, err),
                      onRetry: () => ref
                          .read(myConsentsControllerProvider.notifier)
                          .refresh(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: vitality.brandPrimary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected
            ? vitality.brandPrimary
            : Theme.of(context).colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class _ConsentCard extends ConsumerWidget {
  const _ConsentCard({
    required this.consent,
    required this.onTap,
  });

  final ConsentModel consent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    ClinicalTelemetryState telemetryState;
    if (consent.isActive) {
      telemetryState = ClinicalTelemetryState.cleared;
    } else if (consent.isWithdrawn) {
      telemetryState = ClinicalTelemetryState.monitoring;
    } else {
      telemetryState = ClinicalTelemetryState.attention;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.space12),
      child: ClinicalCard(
        telemetryState: telemetryState,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DesignTokens.radiusLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      consent.grantee?.displayName ??
                          context.l10n.mobileHealthcareProvider,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppStatusChip(
                    domain: StatusDomain.consentStatus,
                    value: consent.status,
                  ),
                ],
              ),
              const SizedBox(height: DesignTokens.space8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.space8,
                      vertical: DesignTokens.space4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusSmall,
                      ),
                    ),
                    child: Text(
                      consentGranteeLabel(context, consent.granteeType),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.space8,
                      vertical: DesignTokens.space4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusSmall,
                      ),
                    ),
                    child: Text(
                      consentScopeLabel(context, consent.dataType),
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AppStatusChip(
                    domain: StatusDomain.consentAccess,
                    value: consent.accessType,
                  ),
                ],
              ),
              const SizedBox(height: DesignTokens.space12),
              Wrap(
                spacing: DesignTokens.space12,
                runSpacing: DesignTokens.space4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.health_and_safety_outlined,
                        size: 16,
                        color: colorScheme.outline,
                      ),
                      const SizedBox(width: DesignTokens.space4),
                      Text(
                        consentPurposeLabel(context, consent.purpose),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 16,
                        color: colorScheme.outline,
                      ),
                      const SizedBox(width: DesignTokens.space4),
                      Text(
                        '${context.l10n.mobilePeriodEnd} · ${DisplayFormats.date(consent.periodEnd, Localizations.localeOf(context).languageCode)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (consent.isActive) ...[
                const Divider(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.space12,
                        vertical: DesignTokens.space4,
                      ),
                      minimumSize: const Size(100, DesignTokens.touchTarget),
                    ),
                    icon: const Icon(Icons.block_rounded, size: 16),
                    label: Text(
                      context.l10n.mobileRevokeAccess,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onPressed: () => _confirmQuickRevoke(context, ref),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmQuickRevoke(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: context.l10n.mobileWithdrawConsentAccessQuestion,
      consequence: context
          .l10n
          .mobileRevokingThisConsentPolicyWillImmediatelyTerminatePractitionerAccessAndTriggerThePurgeOfVectorEmbeddingsTiedToThisConsent,
      action: context.l10n.mobileConfirmWithdrawal,
      requiresReason: true,
      onConfirmed: (reason) async {
        await ref
            .read(myConsentsControllerProvider.notifier)
            .withdrawConsent(consent.id, withdrawnReason: reason);
      },
    );
    if (confirmed != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mobileAccessConsentRevoked)),
      );
    }
  }
}
