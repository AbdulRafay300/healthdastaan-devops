import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/access_log_controller.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/presentation/audit_labels.dart';

/// Screen displaying the patient's append-only forensic access audit log.
class AccessLogScreen extends ConsumerStatefulWidget {
  const AccessLogScreen({super.key});

  @override
  ConsumerState<AccessLogScreen> createState() => _AccessLogScreenState();
}

class _AccessLogScreenState extends ConsumerState<AccessLogScreen> {
  String? _selectedOutcome; // null = all, 'granted', 'denied'

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final logsAsync = ref.watch(accessLogControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.auditTitle),
      ),
      body: Column(
        children: [
          // Filter Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space16,
              vertical: DesignTokens.space12,
            ),
            color: colorScheme.surfaceContainerLow,
            child: Wrap(
              spacing: DesignTokens.space8,
              children: [
                FilterChip(
                  label: Text(l10n.auditAll),
                  selected: _selectedOutcome == null,
                  onSelected: (_) {
                    setState(() => _selectedOutcome = null);
                    unawaited(
                      ref
                          .read(accessLogControllerProvider.notifier)
                          .filterByOutcome(null),
                    );
                  },
                ),
                FilterChip(
                  label: Text(l10n.auditGranted),
                  selected: _selectedOutcome == 'granted',
                  onSelected: (_) {
                    setState(() => _selectedOutcome = 'granted');
                    unawaited(
                      ref
                          .read(accessLogControllerProvider.notifier)
                          .filterByOutcome('granted'),
                    );
                  },
                ),
                FilterChip(
                  label: Text(l10n.auditDenied),
                  selected: _selectedOutcome == 'denied',
                  onSelected: (_) {
                    setState(() => _selectedOutcome = 'denied');
                    unawaited(
                      ref
                          .read(accessLogControllerProvider.notifier)
                          .filterByOutcome('denied'),
                    );
                  },
                ),
              ],
            ),
          ),

          // Main Access Log List
          Expanded(
            child: logsAsync.when(
              data: (paginatedList) {
                if (paginatedList.items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(accessLogControllerProvider.notifier)
                        .refresh(),
                    child: ListView(
                      padding: const EdgeInsets.all(DesignTokens.space32),
                      children: [
                        AppEmptyState(
                          title: l10n.auditEmpty,
                          description: l10n.auditEmptyHint,
                          icon: Icons.rule_folder_outlined,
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
                            .read(accessLogControllerProvider.notifier)
                            .loadNextPage(),
                      );
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => ref
                        .read(accessLogControllerProvider.notifier)
                        .refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(DesignTokens.space16),
                      itemCount: paginatedList.items.length,
                      itemBuilder: (context, index) {
                        final log = paginatedList.items[index];
                        return _AccessLogCard(log: log);
                      },
                    ),
                  ),
                );
              },
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => ListView(
                padding: const EdgeInsets.all(DesignTokens.space16),
                children: [
                  AppErrorState(
                    errorMessage: localizedError(context, err),
                    onRetry: () => ref
                        .read(accessLogControllerProvider.notifier)
                        .refresh(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessLogCard extends StatelessWidget {
  const _AccessLogCard({required this.log});

  final AccessLogModel log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final time = DateTime.tryParse(log.recordedAt);
    final title = auditActionLabel(context, log.actionCode);

    final isGranted = log.isGranted;
    final chipType = isGranted
        ? ClinicalChipType.normal
        : ClinicalChipType.urgent;
    final telemetryState = isGranted
        ? ClinicalTelemetryState.cleared
        : ClinicalTelemetryState.attention;

    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.space12),
      child: ClinicalCard(
        telemetryState: telemetryState,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ClinicalStatusChip(
                  label: isGranted
                      ? l10n.auditGranted
                      : log.isDenied
                      ? l10n.auditDenied
                      : l10n.statusUnknown,
                  type: chipType,
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space8),
            Text(
              auditActorLabel(context, log),
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: DesignTokens.space4),
            Text(auditResourceLabel(context, log.resourceType)),
            if (time != null)
              Text(
                l10n.auditPakistanTime(
                  DisplayFormats.pakistanDateTime(
                    time,
                    Localizations.localeOf(context).languageCode,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
