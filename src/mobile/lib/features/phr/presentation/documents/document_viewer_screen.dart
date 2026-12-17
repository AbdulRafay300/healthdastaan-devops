import 'dart:async' show unawaited;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/l10n/record_labels.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/phr/data/models/document_reference_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:pdfrx/pdfrx.dart';

/// Optional builder hook allowing widget tests to stub PDF rendering cleanly.
typedef PdfDataWidgetBuilder = Widget Function(
  BuildContext context,
  Uint8List bytes,
  String sourceName,
);

/// In-memory authenticated document viewer supporting PDF, JPEG, and PNG files.
/// Never writes decrypted PHI bytes to temporary or shared device storage.
class DocumentViewerScreen extends ConsumerStatefulWidget {
  const DocumentViewerScreen({
    this.document,
    this.pdfBuilder,
    super.key,
  });

  final DocumentReferenceModel? document;
  final PdfDataWidgetBuilder? pdfBuilder;

  @override
  ConsumerState<DocumentViewerScreen> createState() =>
      _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends ConsumerState<DocumentViewerScreen> {
  DocumentDownloadPayload? _payload;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDocument());
  }

  bool _isAllowedDocument(DocumentReferenceModel doc) {
    final mime = doc.contentType.toLowerCase().trim();
    if (mime.contains('svg')) return false;
    return doc.isPdf || doc.isImage;
  }

  Future<void> _loadDocument() async {
    final doc = widget.document;
    if (doc == null || doc.id.isEmpty) {
      setState(() {
        _loading = false;
        _error = StateError('missing-document');
      });
      return;
    }
    if (!_isAllowedDocument(doc)) {
      setState(() {
        _loading = false;
        _payload = null;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repo = ref.read(phrRepositoryProvider);
      final downloaded = await repo.downloadDocument(
        doc.id,
        downloadUrl: doc.downloadUrl,
      );
      if (!mounted) return;
      setState(() {
        _payload = downloaded;
        _loading = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _error = err;
        _loading = false;
      });
    }
  }

  Widget _defaultPdfBuilder(
    BuildContext context,
    Uint8List bytes,
    String sourceName,
  ) {
    return PdfViewer.data(
      bytes,
      sourceName: sourceName,
      params: PdfViewerParams(
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          doc?.fileName ?? context.l10n.mobileViewDocument,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (doc != null)
            IconButton(
              tooltip: context.l10n.retry,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _loadDocument,
            ),
        ],
      ),
      body: _buildBody(context, doc, vitality, textTheme),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DocumentReferenceModel? doc,
    ClinicalVitalityColors vitality,
    TextTheme textTheme,
  ) {
    if (doc == null || doc.id.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: AppEmptyState(
          title: context.l10n.mobileViewDocument,
          description: context.l10n.mobileMissingDocumentReference,
          icon: Icons.description_outlined,
        ),
      );
    }

    if (!_isAllowedDocument(doc)) {
      return Padding(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: AppEmptyState(
          title: context.l10n.mobileUnsupportedDocumentType,
          description: context.l10n.mobileOnlyPdfAndImagesCanBeViewedSafely,
          icon: Icons.block_rounded,
        ),
      );
    }

    if (_loading) {
      return Column(
        children: [
          LinearProgressIndicator(color: vitality.brandPrimary),
          Padding(
            padding: const EdgeInsets.all(DesignTokens.space16),
            child: Text(
              context.l10n.mobileLoadingDocument,
              style: textTheme.bodyMedium,
            ),
          ),
          const Expanded(child: ClinicalListShimmer()),
        ],
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: AppErrorState(
          errorMessage: localizedError(context, _error!),
          onRetry: _loadDocument,
        ),
      );
    }

    final payload = _payload;
    if (payload == null || payload.bytes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: AppErrorState(
          errorMessage: context.l10n.unexpectedError,
          onRetry: _loadDocument,
        ),
      );
    }

    final resolvedMime = payload.contentType.toLowerCase();
    final isPdf = resolvedMime.contains('pdf') || (doc.isPdf && !resolvedMime.startsWith('image/'));

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.space16,
            vertical: DesignTokens.space8,
          ),
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Text(
            '${documentLabel(context, doc.docType)} • ${doc.formattedSize}',
            style: textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: isPdf
              ? (widget.pdfBuilder ?? _defaultPdfBuilder)(
                  context,
                  payload.bytes,
                  doc.fileName,
                )
              : InteractiveViewer(
                  maxScale: 5,
                  child: Center(
                    child: Image.memory(
                      payload.bytes,
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, err, _) => Padding(
                        padding: const EdgeInsets.all(DesignTokens.space20),
                        child: AppErrorState(
                          errorMessage: context.l10n.unexpectedError,
                          onRetry: _loadDocument,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
