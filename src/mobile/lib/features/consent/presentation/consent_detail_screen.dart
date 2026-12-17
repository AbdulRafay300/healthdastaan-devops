import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/my_consents_controller.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/presentation/consent_labels.dart';

/// Screen inspecting full details of a specific consent policy with revocation controls.
class ConsentDetailScreen extends ConsumerStatefulWidget {
  const ConsentDetailScreen({
    required this.consent,
    super.key,
  });

  final ConsentModel consent;

  @override
  ConsumerState<ConsentDetailScreen> createState() =>
      _ConsentDetailScreenState();
}

class _ConsentDetailScreenState extends ConsumerState<ConsentDetailScreen> {
  late ConsentModel _currentConsent;
  bool _isWithdrawing = false;

  @override
  void initState() {
    super.initState();
    _currentConsent = widget.consent;
  }

  Future<void> _showWithdrawDialog() async {
    setState(() => _isWithdrawing = true);
    ConsentModel? updated;
    final confirmed = await showAppConfirmDialog(
      context,
      title: context.l10n.mobileWithdrawConsentAccessQuestion,
      consequence: context
          .l10n
          .mobileRevokingThisConsentPolicyWillImmediatelyTerminatePractitionerAccessAndTriggerThePurgeOfVectorEmbeddingsTiedToThisConsent,
      action: context.l10n.mobileConfirmWithdrawal,
      requiresReason: true,
      onConfirmed: (reason) async {
        updated = await ref
            .read(myConsentsControllerProvider.notifier)
            .withdrawConsent(_currentConsent.id, withdrawnReason: reason);
      },
    );
    if (!mounted) return;
    setState(() {
      _isWithdrawing = false;
      if (updated case final result?) _currentConsent = result;
    });
    if (confirmed != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mobileAccessConsentRevoked)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    ClinicalTelemetryState telemetryState;
    if (_currentConsent.isActive) {
      telemetryState = ClinicalTelemetryState.cleared;
    } else if (_currentConsent.isWithdrawn) {
      telemetryState = ClinicalTelemetryState.monitoring;
    } else {
      telemetryState = ClinicalTelemetryState.attention;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileConsentPolicyDetail),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.space20),
        children: [
          // Header Policy Card
          ClinicalCard(
            telemetryState: telemetryState,
            padding: const EdgeInsets.all(DesignTokens.space20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _currentConsent.grantee?.displayName ??
                            context.l10n.mobileHealthcareProvider,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    AppStatusChip(
                      domain: StatusDomain.consentStatus,
                      value: _currentConsent.status,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  consentGranteeLabel(context, _currentConsent.granteeType),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
                if (_currentConsent.grantee?.registrationNumber != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.consentRegistrationPrefix(
                      _currentConsent.grantee!.registrationNumber!,
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.space20),

          // Policy Parameters Section
          Text(
            context.l10n.mobileAuthorizationParameters,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ClinicalCard(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.folder_special_outlined,
                  label: context.l10n.mobileClinicalDataScope,
                  value: consentScopeLabel(context, _currentConsent.dataType),
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.verified_outlined,
                  label: context.l10n.mobileMedicalPurpose,
                  value: consentPurposeLabel(context, _currentConsent.purpose),
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.event_available_outlined,
                  label: context.l10n.mobilePeriodStart,
                  value: DisplayFormats.date(
                    _currentConsent.periodStart,
                    Localizations.localeOf(context).languageCode,
                  ),
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.event_busy_outlined,
                  label: context.l10n.mobilePeriodEnd,
                  value: DisplayFormats.date(
                    _currentConsent.periodEnd,
                    Localizations.localeOf(context).languageCode,
                  ),
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.access_time_outlined,
                  label: context.l10n.mobileGrantedAt,
                  value: DisplayFormats.date(
                    _currentConsent.grantedAt,
                    Localizations.localeOf(context).languageCode,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.space20),

          // Notes & Reason Section
          if (_currentConsent.notes != null &&
              _currentConsent.notes!.isNotEmpty) ...[
            Text(
              context.l10n.mobileAuthorizationNotes,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: DesignTokens.space8),
            ClinicalCard(
              child: Text(_currentConsent.notes!, style: textTheme.bodyMedium),
            ),
            const SizedBox(height: DesignTokens.space20),
          ],

          if (_currentConsent.isWithdrawn &&
              _currentConsent.withdrawnReason != null) ...[
            Text(
              context.l10n.mobileWithdrawalReason,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: DesignTokens.space8),
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.attention,
              child: Text(
                _currentConsent.withdrawnReason!,
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
              ),
            ),
            const SizedBox(height: DesignTokens.space20),
          ],

          // Action Button (Withdraw if Active)
          if (_currentConsent.isActive) ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: DesignTokens.paletteOf(
                  context,
                )['destructive-fill'],
                foregroundColor: DesignTokens.paletteOf(
                  context,
                )['destructive-foreground'],
                minimumSize: const Size(double.infinity, 50),
              ),
              icon: _isWithdrawing
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: DesignTokens.paletteOf(
                          context,
                        )['destructive-foreground'],
                      ),
                    )
                  : const Icon(Icons.block_rounded),
              label: Text(
                _isWithdrawing
                    ? context.l10n.mobileProcessingWithdrawal
                    : context.l10n.mobileRevokeWithdrawConsent,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: _isWithdrawing ? null : _showWithdrawDialog,
            ),
          ] else ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(context.l10n.mobileBackToConsentsList),
              onPressed: () => context.pop(),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 22, color: colorScheme.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.outline,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
