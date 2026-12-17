import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/presentation/cnic_reveal.dart';
import 'package:healthdastaan/features/auth/presentation/profile_labels.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Consolidated Profile Hub displaying clinical account details, CNIC identity credentials,
/// privacy consent governance links, theme preferences, and session termination.
class ProfileTabScreen extends ConsumerWidget {
  const ProfileTabScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusXLarge),
        ),
        title: Row(
          children: [
            Icon(
              Icons.logout_rounded,
              color: DesignTokens.paletteOf(context)['destructive-fill'],
            ),
            const SizedBox(width: 10),
            Text(context.l10n.mobileSignOut),
          ],
        ),
        content: Text(
          context
              .l10n
              .mobileAreYouSureYouWantToEndYourCurrentSessionAllEncryptedTokensWillBeClearedFromThisDevice,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(context.l10n.mobileCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: DesignTokens.paletteOf(
                context,
              )['destructive-fill'],
              foregroundColor: DesignTokens.paletteOf(
                context,
              )['destructive-foreground'],
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(context.l10n.mobileSignOut),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) {
        context.go('/auth/login');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.openNavigationMenu,
          icon: const Icon(Icons.menu_rounded),
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabProfile),
        actions: [
          IconButton(
            tooltip: isDark
                ? context.l10n.switchToLightMode
                : context.l10n.switchToDarkMode,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark
                  ? DesignTokens.paletteOf(context)['info']!
                  : vitality.brandPrimary,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.space20,
          vertical: DesignTokens.space16,
        ),
        children: [
          // Profile Hero Card
          if (authState is Authenticated) ...[
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(l10n.c1Contacts),
              subtitle: authState.user.unverifiedChannels.isNotEmpty
                  ? Text(l10n.c1UnverifiedContact)
                  : null,
              onTap: () => context.push('/profile/contact-verification'),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.c1ChangeRequests),
              onTap: () => context.push('/profile/change-requests'),
            ),
            if (canRevealCnic &&
                RegExp(
                  r'^[*0-9]{5}-[*]{7}-[0-9*]$',
                ).hasMatch(authState.user.formattedCnic ?? ''))
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: Text(l10n.c1RevealCnic),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      CnicRevealDialog(masked: authState.user.formattedCnic!),
                ),
              ),
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.cleared,
              onTap: () => context.push('/phr/profile'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClinicalAvatarImage(
                        initials: authState.user.initials,
                        size: 60,
                      ),
                      const SizedBox(width: DesignTokens.space16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profileName(context, authState.user),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profileContact(context, authState.user),
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.outline,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (authState.user.isDualRole) ...[
                                  ClinicalStatusChip(
                                    label: context.l10n.drawerDualRole,
                                    type: ClinicalChipType.review,
                                  ),
                                ] else if (authState.user.isPractitioner) ...[
                                  ClinicalStatusChip(
                                    label: context.l10n.drawerPractitioner,
                                    type: ClinicalChipType.normal,
                                  ),
                                ] else ...[
                                  ClinicalStatusChip(
                                    label: context.l10n.drawerPatient,
                                    type: ClinicalChipType.normal,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  if (authState.user.formattedCnic != null) ...[
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.mobileNationalIdCnic,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        Text(
                          authState.user.formattedCnic!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Patient Identity & Consent Management Shortcuts
            ClinicalCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.person_pin_rounded,
                      color: vitality.brandCyan,
                    ),
                    title: Text(
                      context.l10n.mobilePatientDemographicsCnic,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      context
                          .l10n
                          .mobileManageFullNameBloodTypeAndPakistaniCnicCredentials,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/phr/profile'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    minTileHeight: DesignTokens.touchTarget,
                    leading: Icon(
                      Icons.calendar_month_outlined,
                      color: vitality.brandPrimary,
                    ),
                    title: Text(
                      context.l10n.appointmentsMyTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      context.l10n.appointmentsEmptyUpcomingDesc,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/appointments'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.shield_outlined,
                      color: vitality.brandEmerald,
                    ),
                    title: Text(
                      context.l10n.mobileConsentPrivacyGovernance,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      context
                          .l10n
                          .mobileManageDataSharingConsentsGivenToDoctorsAndInstitutions,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/consent'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.history_rounded,
                      color: vitality.brandPrimary,
                    ),
                    title: const Text(
                      'Access Audit Trail',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      context
                          .l10n
                          .mobileInspectForensicTransparencyLogOfWhoAccessedYourRecords,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/consent/access-log'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.contact_emergency_outlined,
                      color: vitality.brandAccent,
                    ),
                    title: const Text(
                      'Emergency Contacts (ICE)',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      context
                          .l10n
                          .mobileManageEmergencyContactsIncludedInYourFhirProfile,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/phr/contacts'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.translate_rounded,
                      color: vitality.brandPrimary,
                    ),
                    title: const Text(
                      'Language / زبان',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      ref.watch(localeProvider).languageCode == 'ur'
                          ? 'اردو (RTL)'
                          : 'English (LTR)',
                    ),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('EN')),
                        ButtonSegment(value: 'ur', label: Text('اردو')),
                      ],
                      selected: {ref.watch(localeProvider).languageCode},
                      onSelectionChanged: (sel) {
                        ref.read(localeProvider.notifier).locale = Locale(
                          sel.first,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Role-Based Expansion: Doctor Portal vs Link Doctor Profile
            if (authState.user.isPractitioner) ...[
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.cleared,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          color: vitality.brandEmerald,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          context.l10n.mobilePractitionerClinicalPortal,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.space8,
                            vertical: DesignTokens.space4,
                          ),
                          decoration: BoxDecoration(
                            color: vitality.brandEmerald.withAlpha(30),
                            borderRadius: BorderRadius.circular(
                              DesignTokens.radiusSmall,
                            ),
                          ),
                          child: Text(
                            context.l10n.mobileActivePrivileges,
                            style: TextStyle(
                              fontSize: DesignTokens.captionSize,
                              fontWeight: FontWeight.w700,
                              color: vitality.brandEmerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.space8),
                    Text(
                      context
                          .l10n
                          .mobileAccessLongitudinalPatientRecordsElectronicPrescriptionsAndTeleconsultationSessions,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                    const Divider(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      minTileHeight: DesignTokens.touchTarget,
                      leading: Icon(
                        Icons.payments_outlined,
                        color: vitality.brandPrimary,
                      ),
                      title: Text(
                        context.l10n.doctorFeesTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(context.l10n.doctorFeesSubtitle),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/doctor/fees'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      minTileHeight: DesignTokens.touchTarget,
                      leading: Icon(
                        Icons.edit_calendar_outlined,
                        color: vitality.brandCyan,
                      ),
                      title: Text(
                        context.l10n.doctorScheduleTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/doctor/schedule'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      minTileHeight: DesignTokens.touchTarget,
                      leading: Icon(
                        Icons.event_note_outlined,
                        color: vitality.brandEmerald,
                      ),
                      title: Text(
                        context.l10n.doctorAppointmentsTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/doctor/appointments'),
                    ),
                  ],
                ),
              ),
            ] else ...[
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                onTap: () => context.push('/auth/register-practitioner'),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(DesignTokens.space8),
                      decoration: BoxDecoration(
                        color: vitality.brandPrimary.withAlpha(25),
                        borderRadius: BorderRadius.circular(
                          DesignTokens.radiusMedium,
                        ),
                      ),
                      child: Icon(
                        Icons.medical_services_outlined,
                        color: vitality.brandPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context
                                .l10n
                                .mobileAreYouAHealthcareProviderQuestion,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            context
                                .l10n
                                .mobileLinkYourMedicalLicenseToUnlockDoctorToolsOnYourUnifiedLogin,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          ] else ...[
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.monitoring,
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 32,
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(width: DesignTokens.space16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.mobileGuestUnauthenticated,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context
                              .l10n
                              .mobileSignInToSyncMedicalRecordsTelemetry,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.space16,
                        vertical: DesignTokens.space8,
                      ),
                      minimumSize: const Size(80, 36),
                    ),
                    onPressed: () => context.push('/auth/login'),
                    child: Text(context.l10n.mobileSignIn),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: DesignTokens.space16),

          // Theme Mode Selector Card
          ClinicalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.mobileThemeAppearance,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: DesignTokens.space4),
                Text(
                  context.l10n.mobileSelectClinicalVitalityAppearanceMode,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
                const SizedBox(height: DesignTokens.space12),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(context.l10n.mobileLight),
                      icon: const Icon(Icons.light_mode_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(context.l10n.mobileDark),
                      icon: const Icon(Icons.dark_mode_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(context.l10n.mobileSystem),
                      icon: const Icon(Icons.auto_mode_rounded, size: 18),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selectedSet) {
                    ref
                        .read(themeModeProvider.notifier)
                        .setTheme(selectedSet.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.space16),

          // System Status & Gateway Telemetry
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.monitoring,
            onTap: () => context.push('/status'),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(DesignTokens.space8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(
                      DesignTokens.radiusMedium,
                    ),
                  ),
                  child: Icon(
                    Icons.monitor_heart_outlined,
                    color: vitality.brandCyan,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.systemStatusTitle,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${config.environment.displayName} • ${config.apiBaseUrl}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),

          // Logout Button if Authenticated
          if (authState is Authenticated) ...[
            const SizedBox(height: DesignTokens.space24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                side: BorderSide(color: colorScheme.error.withAlpha(128)),
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.space12,
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                context.l10n.mobileEndClinicalSessionSignOut,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: () => _confirmLogout(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}
