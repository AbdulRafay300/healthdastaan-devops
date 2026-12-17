import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/phr/data/models/document_reference_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';
import 'package:healthdastaan/features/phr/presentation/documents/document_viewer_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockPhrRepository extends Mock implements PhrRepository {}

// Valid 1x1 transparent PNG bytes for in-memory image rendering test.
final Uint8List _valid1x1Png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  late _MockPhrRepository mockRepo;

  setUp(() {
    mockRepo = _MockPhrRepository();
  });

  Widget wrapViewer(Widget child) {
    return ProviderScope(
      overrides: [phrRepositoryProvider.overrideWithValue(mockRepo)],
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  testWidgets('renders PDF binary bytes in memory using pdfBuilder hook', (
    tester,
  ) async {
    const doc = DocumentReferenceModel(
      id: 'doc-pdf-1',
      docType: 'lab_report',
      status: 'current',
      fileName: 'cbc_report.pdf',
      contentType: 'application/pdf',
      sizeBytes: 2048,
      downloadUrl: '/v1/phr/documents/doc-pdf-1/download',
    );
    final pdfBytes = Uint8List.fromList(utf8.encode('%PDF-1.5\nhello'));

    when(
      () => mockRepo.downloadDocument(
        'doc-pdf-1',
        downloadUrl: '/v1/phr/documents/doc-pdf-1/download',
      ),
    ).thenAnswer(
      (_) async => DocumentDownloadPayload(
        bytes: pdfBytes,
        contentType: 'application/pdf',
        fileName: 'cbc_report.pdf',
      ),
    );

    await tester.pumpWidget(
      wrapViewer(
        DocumentViewerScreen(
          document: doc,
          pdfBuilder: (ctx, bytes, sourceName) => Text(
            'PDF:${bytes.length}:$sourceName',
            key: const Key('pdf_rendered'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pdf_rendered')), findsOneWidget);
    expect(find.textContaining('PDF:${pdfBytes.length}:cbc_report.pdf'), findsOneWidget);
  });

  testWidgets('renders JPEG/PNG image bytes in InteractiveViewer + Image.memory', (
    tester,
  ) async {
    const doc = DocumentReferenceModel(
      id: 'doc-img-1',
      docType: 'imaging',
      status: 'current',
      fileName: 'xray.png',
      contentType: 'image/png',
      sizeBytes: 128,
    );

    when(
      () => mockRepo.downloadDocument('doc-img-1'),
    ).thenAnswer(
      (_) async => DocumentDownloadPayload(
        bytes: _valid1x1Png,
        contentType: 'image/png',
        fileName: 'xray.png',
      ),
    );

    await tester.pumpWidget(wrapViewer(const DocumentViewerScreen(document: doc)));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('shows localized error state on 403/503 and retries successfully', (
    tester,
  ) async {
    const doc = DocumentReferenceModel(
      id: 'doc-err-1',
      docType: 'lab_report',
      status: 'current',
      fileName: 'denied.pdf',
      contentType: 'application/pdf',
      sizeBytes: 1024,
    );

    var attempts = 0;
    when(
      () => mockRepo.downloadDocument('doc-err-1'),
    ).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) {
        throw const ForbiddenException(
          message: 'Consent required',
        );
      }
      return DocumentDownloadPayload(
        bytes: Uint8List.fromList(utf8.encode('%PDF-1.5\nok')),
        contentType: 'application/pdf',
        fileName: 'denied.pdf',
      );
    });

    await tester.pumpWidget(
      wrapViewer(
        DocumentViewerScreen(
          document: doc,
          pdfBuilder: (_, _, _) => const Text('Recovered PDF'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Recovered PDF'), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('blocks unsupported/SVG document types safely without network fetch', (
    tester,
  ) async {
    const svgDoc = DocumentReferenceModel(
      id: 'doc-svg-1',
      docType: 'other',
      status: 'current',
      fileName: 'xss.svg',
      contentType: 'image/svg+xml',
      sizeBytes: 512,
    );

    await tester.pumpWidget(wrapViewer(const DocumentViewerScreen(document: svgDoc)));
    await tester.pumpAndSettle();

    expect(find.text('Unsupported Document Format'), findsOneWidget);
    verifyNever(() => mockRepo.downloadDocument(any(), downloadUrl: any(named: 'downloadUrl')));
  });
}
