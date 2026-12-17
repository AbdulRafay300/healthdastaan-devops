import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/presentation/profile_labels.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';

/// Human-Centered HCI Patient Home Dashboard.
/// Streamlined visual hierarchy, 4 prioritized quick actions, concise health overview,
/// and recent clinical telemetry summary.
class HomeTabScreen extends ConsumerWidget {
  const HomeTabScreen({super.key});

  String _getGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour < 12) return context.l10n.homeMorning;
    if (hour < 17) return context.l10n.homeAfternoon;
    return context.l10n.homeEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final authState = ref.watch(authControllerProvider);
    final profileAsync = ref.watch(patientProfileControllerProvider);
    final observationsAsync = ref.watch(observationsControllerProvider);

    final patientName = authState is Authenticated
        ? authState.user.givenName ?? profileName(context, authState.user)
        : context.l10n.homePatient;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.openNavigationMenu,
          icon: const Icon(Icons.menu_rounded),
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          children: [
            ExcludeSemantics(
              child: AppAssets.logoWidget(isDark: isDark, height: 26),
            ),
            const SizedBox(width: DesignTokens.space8),
            Text(
              l10n.appTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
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
          IconButton(
            tooltip: context.l10n.homePatientProfile,
            icon: const Icon(Icons.person_pin_rounded),
            onPressed: () => context.push('/profile'),
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(patientProfileControllerProvider.notifier).refresh(),
            ref.read(observationsControllerProvider.notifier).refresh(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.space20,
            vertical: DesignTokens.space16,
          ),
          children: [
            if (authState is Authenticated &&
                (authState.user.profileStatus == 'incomplete' ||
                    authState.user.profileStatus == 'pending_review'))
              Card(
                child: ListTile(
                  title: Text(
                    authState.user.profileStatus == 'incomplete'
                        ? l10n.c1CompleteProfile
                        : l10n.c1PendingReview,
                  ),
                  onTap: () => context.push('/profile/complete'),
                ),
              ),
            if (authState is Authenticated &&
                authState.user.unverifiedChannels.isNotEmpty)
              Card(
                child: ListTile(
                  title: Text(l10n.c1UnverifiedContact),
                  onTap: () => context.push('/profile/contact-verification'),
                ),
              ),
            // A. HEADER: Personalized Greeting Banner
            AppCard(
              telemetryState: ClinicalTelemetryState.cleared,
              padding: const EdgeInsets.all(DesignTokens.space20),
              child: Row(
                children: [
                  ClinicalAvatarImage(
                    initials: authState is Authenticated
                        ? authState.user.initials
                        : 'P',
                    size: 52,
                  ),
                  const SizedBox(width: DesignTokens.space16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.homeGreeting(
                            _getGreeting(context),
                            patientName,
                          ),
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.homeSubtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignTokens.space20),

            // Practitioner Care Portal Banner
            if (authState is Authenticated &&
                authState.user.isPractitioner) ...[
              AppCard(
                telemetryState: ClinicalTelemetryState.monitoring,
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
                        Icons.shield_outlined,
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
                            context.l10n.drawerReceivedConsent,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.l10n.homeConsentHint,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/consent/received'),
                      child: Text(context.l10n.viewAll),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space20),
            ],

            // B. HEALTH OVERVIEW: Concise Patient Profile & Latest Vitals Summary
            AppSectionHeader(title: context.l10n.healthOverview),
            profileAsync.when(
              loading: () => const ClinicalCardShimmer(),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () => ref
                    .read(patientProfileControllerProvider.notifier)
                    .refresh(),
              ),
              data: (profile) => AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.bloodTypeLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          profile.bloodType ?? context.l10n.unrecordedBloodType,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: vitality.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24, child: VerticalDivider()),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.activeIdentifiers,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.homeIdentifierCount(
                            profile.identifiers.length,
                          ),
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: DesignTokens.space24),

            // C. QUICK ACTIONS: Exactly 4 Prioritized Action Cards
            AppSectionHeader(
              title: context.l10n.homeQuickActions,
              subtitle: context.l10n.homeQuickActionsHint,
            ),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _QuickActionCard(
                  icon: Icons.calendar_month_rounded,
                  iconColor: vitality.brandPrimary,
                  title: context.l10n.homeFindDoctors,
                  subtitle: context.l10n.homeFindDoctorsSubtitle,
                  onTap: () => context.push('/doctors'),
                ),
                _QuickActionCard(
                  icon: Icons.psychology_rounded,
                  iconColor: vitality.brandCyan,
                  title: context.l10n.tabMentalHealth,
                  subtitle: context.l10n.homeWellness,
                  onTap: () => context.push('/mental-health'),
                ),
                _QuickActionCard(
                  icon: Icons.folder_shared_rounded,
                  iconColor: vitality.brandEmerald,
                  title: context.l10n.homeRecords,
                  subtitle: context.l10n.tabBookOfLife,
                  onTap: () => context.push('/book-of-life'),
                ),
                _QuickActionCard(
                  icon: Icons.shield_rounded,
                  iconColor: vitality.brandAccent,
                  title: context.l10n.homeMyConsent,
                  subtitle: context.l10n.homePrivacySharing,
                  onTap: () => context.push('/consent'),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space24),

            // D. RECENT ACTIVITY: Max 2 Recent Vitals / Observations
            AppSectionHeader(
              title: context.l10n.homeRecentActivity,
              subtitle: context.l10n.homeLatestVitals,
              actionLabel: context.l10n.viewAll,
              onActionPressed: () => context.push('/phr/observations'),
            ),
            observationsAsync.when(
              loading: () => const ClinicalListShimmer(itemCount: 2),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(observationsControllerProvider.notifier).refresh(),
              ),
              data: (paginated) {
                if (paginated.items.isEmpty) {
                  return AppEmptyState(
                    title: context.l10n.recentVitalsEmpty,
                    description: context.l10n.recentVitalsHint,
                    icon: Icons.favorite_border_rounded,
                    actionLabel: context.l10n.addVital,
                    onActionPressed: () =>
                        context.push('/phr/observations/add'),
                  );
                }

                final recentItems = paginated.items.take(2).toList();
                return Column(
                  children: recentItems.map((obs) {
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: DesignTokens.space8,
                      ),
                      child: AppCard(
                        child: ListTile(
                          title: Text(
                            observationLabel(
                              context,
                              obs.code,
                              obs.codeDisplay,
                            ),
                          ),
                          subtitle: Text(
                            [
                              obs.formattedValue,
                              obs.formattedUnit,
                            ].where((value) => value.isNotEmpty).join(' '),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: DesignTokens.space24),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(DesignTokens.space12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(DesignTokens.space8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.outline,
              fontSize: DesignTokens.captionSize,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
