import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_file_picker.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';

/// Screen for selecting and uploading medical documents (PDF/JPEG/PNG) to Cloudflare R2 / backend storage.
class UploadDocumentScreen extends ConsumerStatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  ConsumerState<UploadDocumentScreen> createState() =>
      _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends ConsumerState<UploadDocumentScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedDocType = 'lab_report';
  final _descriptionController = TextEditingController();
  ClinicalFile? _file;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleUpload() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final file = _file;
    if (file == null) {
      setState(() => _errorMessage = context.l10n.invalidClinicalFile);
      return;
    }
    setState(() => _isLoading = true);

    try {
      await ref
          .read(documentsControllerProvider.notifier)
          .uploadDocument(
            bytes: file.bytes,
            fileName: file.name,
            docType: _selectedDocType,
            description: _descriptionController.text.trim().isNotEmpty
                ? _descriptionController.text.trim()
                : null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(context)['success'],
            behavior: SnackBarBehavior.floating,
            content: Text(
              context
                  .l10n
                  .mobileDocumentUploadedSuccessfullyToCloudflareR2Storage,
            ),
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickFile() async {
    setState(() => _isLoading = true);
    try {
      final file = await ClinicalFile.pick();
      if (mounted && file != null) {
        setState(() {
          _file = file;
          _errorMessage = null;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _errorMessage = context.l10n.invalidClinicalFile);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Medical Report'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                padding: const EdgeInsets.all(DesignTokens.space20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          color: vitality.brandCyan,
                          size: 28,
                        ),
                        const SizedBox(width: DesignTokens.space12),
                        Text(
                          context.l10n.mobileClinicalFileUpload,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context
                          .l10n
                          .mobileMaxFileSize5mbSupportedFormatsPdfPdfJpegPngBinaryMagicBytesAndSha256IntegrityChecksEnforced,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space16),

              if (_errorMessage != null) ...[
                AppErrorState(
                  errorMessage: _errorMessage!,
                  onRetry: () => setState(() => _errorMessage = null),
                ),
                const SizedBox(height: DesignTokens.space16),
              ],

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.mobileDocumentInformation,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space16),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedDocType,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.mobileDocumentTypeRequired,
                        prefixIcon: const Icon(Icons.folder_open_rounded),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'lab_report',
                          child: Text(context.l10n.mobileLabReport),
                        ),
                        DropdownMenuItem(
                          value: 'prescription',
                          child: Text(context.l10n.mobilePrescriptionOrder),
                        ),
                        DropdownMenuItem(
                          value: 'imaging_report',
                          child: Text(context.l10n.mobileImagingRadiology),
                        ),
                        DropdownMenuItem(
                          value: 'discharge_summary',
                          child: Text(context.l10n.mobileDischargeSummary),
                        ),
                        DropdownMenuItem(
                          value: 'referral_letter',
                          child: Text(context.l10n.mobileReferralLetter),
                        ),
                        DropdownMenuItem(
                          value: 'clinical_note',
                          child: Text(context.l10n.mobileClinicalNote),
                        ),
                        DropdownMenuItem(
                          value: 'vaccination_card',
                          child: Text(context.l10n.mobileVaccinationRecord),
                        ),
                        DropdownMenuItem(
                          value: 'other',
                          child: Text(context.l10n.mobileOtherClinicalRecord),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedDocType = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    AppFileUpload(
                      label: context.l10n.chooseClinicalFile,
                      name: _file?.name,
                      progress: _isLoading ? -1 : null,
                      onPick: _isLoading ? null : _pickFile,
                      onRemove: _isLoading || _file == null
                          ? null
                          : () => setState(() => _file = null),
                    ),
                    const SizedBox(height: 14),

                    AppTextField(
                      controller: _descriptionController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: context.l10n.mobileDescriptionNotesOptional,
                        hintText: context
                            .l10n
                            .mobileEGCompleteBloodCountCbcFromDiagnosticLab,
                        prefixIcon: const Icon(Icons.notes_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space24),
              AppPrimaryButton(
                onPressed: _isLoading ? null : _handleUpload,
                isLoading: _isLoading,
                label: context.l10n.mobileUploadDocumentToCloudStorage,
                icon: Icons.cloud_upload_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
