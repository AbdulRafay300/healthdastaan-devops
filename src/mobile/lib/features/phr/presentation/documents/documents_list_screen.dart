import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';
import 'package:healthdastaan/features/phr/presentation/record_actions.dart';

/// Screen displaying list of uploaded clinical document references (lab reports, discharge summaries, etc.).
class DocumentsListScreen extends ConsumerWidget {
  const DocumentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(documentsControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mobileMedicalDocumentsReports),
        actions: [
          IconButton(
            tooltip: 'Upload Document',
            icon: const Icon(Icons.cloud_upload_outlined),
            onPressed: () => context.push('/phr/documents/upload'),
          ),
          const SizedBox(width: DesignTokens.space8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(documentsControllerProvider.notifier).refresh(),
        child: documentsAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(DesignTokens.space20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(documentsControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (paginated) {
            if (paginated.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(DesignTokens.space20),
                children: [
                  AppEmptyState(
                    title: context.l10n.mobileNoDocumentsUploaded,
                    description: context
                        .l10n
                        .mobileUploadLabTestPdfsJpegScansOrDischargeSummaries,
                    icon: Icons.folder_open_rounded,
                    actionLabel: context.l10n.mobileUploadReport,
                    onActionPressed: () =>
                        context.push('/phr/documents/upload'),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(DesignTokens.space16),
              itemCount: paginated.items.length,
              separatorBuilder: (ctx, i) =>
                  const SizedBox(height: DesignTokens.space12),
              itemBuilder: (ctx, index) {
                final doc = paginated.items[index];
                final dateFormatted = doc.uploadedAt != null
                    ? DisplayFormats.pakistanDateTime(
                        DateTime.parse(doc.uploadedAt!),
                        Localizations.localeOf(ctx).languageCode,
                      )
                    : context.l10n.mobileUploadedRecently;

                return AppCard(
                  footer: RecordActions(
                    kind: RecordKind.document,
                    id: doc.id,
                    origin: doc.origin,
                    value: doc.description,
                    onChanged: () => ref
                        .read(documentsControllerProvider.notifier)
                        .refresh(),
                  ),
                  telemetryState: ClinicalTelemetryState.cleared,
                  onTap: () => context.push('/phr/documents/view', extra: doc),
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
                          doc.isPdf
                              ? Icons.picture_as_pdf_rounded
                              : Icons.insert_drive_file_rounded,
                          color: vitality.brandCyan,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.fileName,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${documentLabel(context, doc.docType)} • ${doc.formattedSize}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.outline,
                              ),
                            ),
                            Text(
                              dateFormatted,
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.outline,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.mobileTapToViewDocument,
                              style: textTheme.labelSmall?.copyWith(
                                color: vitality.brandPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: DesignTokens.space8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AppStatusBadge(
                            label: doc.status.toUpperCase(),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: vitality.brandPrimary,
                            semanticLabel: context.l10n.mobileViewDocument,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        onPressed: () => context.push('/phr/documents/upload'),
        icon: const Icon(Icons.cloud_upload_rounded),
        label: Text(
          context.l10n.mobileUploadReport,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
