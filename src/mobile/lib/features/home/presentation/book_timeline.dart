import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/models/timeline_item_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';

final FutureProviderFamily<
  PhrPaginatedList<TimelineItemModel>,
  ({String? type, int page})
>
patientTimelineProvider = FutureProvider.autoDispose
    .family<PhrPaginatedList<TimelineItemModel>, ({String? type, int page})>((
      ref,
      query,
    ) {
      return ref
          .watch(phrRepositoryProvider)
          .getTimeline(
            type: query.type,
            page: query.page,
          );
    });

class BookTimeline extends ConsumerStatefulWidget {
  const BookTimeline({super.key});

  @override
  ConsumerState<BookTimeline> createState() => _BookTimelineState();
}

class _BookTimelineState extends ConsumerState<BookTimeline> {
  String _type = '';
  int _page = 1;
  bool _openingDocument = false;

  Future<void> _showRecord(
    TimelineItemModel item,
    String category,
    String subtitle,
  ) async {
    if (item.recordType == 'document') {
      if (_openingDocument) return;
      _openingDocument = true;
      try {
        final document = await ref
            .read(phrRepositoryProvider)
            .getDocument(item.recordId);
        if (mounted) {
          await context.push('/phr/documents/view', extra: document);
        }
      } on Object catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizedError(context, error))),
          );
        }
      } finally {
        _openingDocument = false;
      }
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.title ?? category),
        content: Text(
          [
            subtitle,
            if (item.summary != null) item.summary!,
            if (item.status != null) item.status!.replaceAll('_', ' '),
            if (item.verificationStatus != null)
              item.verificationStatus!.replaceAll('_', ' '),
          ].join('\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.bookClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories = {
      '': l10n.bookTimelineAll,
      'encounter': l10n.bookTimelineEncounter,
      'observation': l10n.vitalsTitle,
      'condition': l10n.conditionsTitle,
      'medication_request': l10n.bookTimelinePrescribed,
      'medication_statement': l10n.bookTimelineReportedMedication,
      'allergy': l10n.allergiesTitle,
      'document': l10n.documentsTitle,
    };
    final timeline = patientTimelineProvider((
      type: _type.isEmpty ? null : _type,
      page: _page,
    ));
    final dateFormats = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.bookTimelineTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        DropdownButton<String>(
          value: _type,
          isExpanded: true,
          items: [
            for (final category in categories.entries)
              DropdownMenuItem(
                value: category.key,
                child: Text(category.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (type) {
            if (type == null) return;
            setState(() {
              _type = type;
              _page = 1;
            });
          },
        ),
        ref
            .watch(timeline)
            .when(
              loading: () => const ClinicalListShimmer(itemCount: 3),
              error: (error, _) => AppErrorState(
                errorMessage: localizedError(context, error),
                onRetry: () => ref.invalidate(timeline),
              ),
              data: (result) => Column(
                children: [
                  if (result.items.isEmpty) Text(l10n.bookTimelineEmpty),
                  for (final item in result.items)
                    Builder(
                      builder: (context) {
                        final category =
                            categories[item.recordType] ??
                            l10n.bookTimelineTitle;
                        final localTime = item.timestamp.toLocal();
                        final source = item.isSelfReported
                            ? l10n.bookTimelineSelfReported
                            : item.sourceLabel ??
                                  l10n.bookTimelineUnknownSource;
                        final subtitle = [
                          category,
                          dateFormats.formatMediumDate(localTime),
                          source,
                        ].join(' • ');
                        return AppCard(
                          child: ListTile(
                            title: Text(item.title ?? category),
                            subtitle: Text(subtitle),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => unawaited(
                              _showRecord(item, category, subtitle),
                            ),
                          ),
                        );
                      },
                    ),
                  if (_page > 1 || result.meta.totalPages > _page)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: l10n.bookTimelinePrevious,
                          onPressed: _page > 1
                              ? () => setState(() => _page--)
                              : null,
                          icon: const BackButtonIcon(),
                        ),
                        IconButton(
                          tooltip: l10n.bookTimelineNext,
                          onPressed: result.meta.totalPages > _page
                              ? () => setState(() => _page++)
                              : null,
                          icon: const Icon(Icons.arrow_forward),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        const SizedBox(height: DesignTokens.space20),
      ],
    );
  }
}
