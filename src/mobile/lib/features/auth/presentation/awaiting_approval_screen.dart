import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/core/widgets/clinical_file_picker.dart';
import 'package:healthdastaan/features/auth/data/practitioner_application_client.dart';

class AwaitingApprovalScreen extends ConsumerStatefulWidget {
  const AwaitingApprovalScreen({super.key});

  @override
  ConsumerState<AwaitingApprovalScreen> createState() =>
      _AwaitingApprovalScreenState();
}

class _AwaitingApprovalScreenState
    extends ConsumerState<AwaitingApprovalScreen> {
  Map<String, dynamic>? _application;
  Object? _error;
  bool _fileError = false;
  bool _busy = true;
  String? _uploading;
  double? _progress;

  PractitionerApplicationRepository get _repository =>
      ref.read(practitionerApplicationRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_run(_load));
  }

  Future<void> _load() async {
    final application = await _repository.status();
    if (mounted) setState(() => _application = application);
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _fileError = false;
    });
    try {
      await action();
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _uploading = null;
          _progress = null;
        });
      }
    }
  }

  Future<void> _pick(String kind, String? replaceId) => _run(() async {
    ClinicalFile? file;
    try {
      file = await ClinicalFile.pick();
    } on Object {
      if (mounted) setState(() => _fileError = true);
      return;
    }
    if (!mounted || file == null) return;
    setState(() {
      _uploading = kind;
      _progress = -1;
    });
    await _repository.upload(
      kind,
      file,
      onProgress: (sent, total) {
        if (mounted && total > 0) setState(() => _progress = sent / total);
      },
    );
    if (!mounted) return;
    // Refresh even when deletion fails so the new upload stays visible.
    try {
      if (replaceId != null) {
        await _repository.delete(replaceId);
      }
    } finally {
      if (mounted) await _load();
    }
  });

  Future<void> _delete(String id) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteCredentialTitle,
      consequence: l10n.deleteCredentialNotice,
      action: l10n.deleteCredential,
    );
    if (!mounted || confirmed == null || _busy) return;
    await _run(() async {
      await _repository.delete(id);
      if (mounted) await _load();
    });
  }

  Future<void> _resubmit() => _run(() async {
    await _repository.resubmit();
    if (mounted) await _load();
  });

  Future<void> _leave() async {
    await _repository.leave();
    if (mounted) context.go('/auth/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = _application?['verificationStatus'] as String? ?? '';
    final reason = _application?['rejectionReason'] as String?;
    final rawCredentials = _application?['credentials'];
    final credentials = rawCredentials is List
        ? rawCredentials.whereType<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];
    final editable = !_busy && (status == 'pending' || status == 'rejected');
    final kinds = {
      'pmdc_license': l10n.pmdcCredential,
      'degree': l10n.degreeCredential,
      'national_id': l10n.cnicCredential,
    };
    String canonicalType(Object? type) => switch (type) {
      'cnic_front' || 'cnic_back' => 'national_id',
      'license' => 'pmdc_license',
      final String value => value,
      _ => '',
    };
    final complete = kinds.keys.every(
      (kind) => credentials.any(
        (item) =>
            canonicalType(item['docType']) == kind &&
            (item['status'] == 'pending' || item['status'] == 'approved'),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.applicationStatus)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            if (!_busy) await _run(_load);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(DesignTokens.spacing['4']!),
            children: [
              if (_busy && _application == null)
                AppLoadingState(label: l10n.applicationStatus),
              if (_fileError) Text(l10n.invalidClinicalFile),
              if (_error case final error?)
                AppErrorState(
                  errorMessage: localizedError(context, error),
                  onRetry: () {
                    if (!_busy) unawaited(_run(_load));
                  },
                ),
              if (_application != null) ...[
                AppStatusChip(
                  domain: StatusDomain.doctorVerification,
                  value: status,
                ),
                if (status == 'rejected' && reason?.isNotEmpty == true)
                  Text(reason!),
                if (status == 'pending')
                  Text(complete ? l10n.reviewReady : l10n.reviewIncomplete),
                for (final kind in kinds.entries)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppFileUpload(
                          label: kind.value,
                          progress: _uploading == kind.key ? _progress : null,
                          onPick: editable ? () => _pick(kind.key, null) : null,
                        ),
                        for (final item in credentials.where(
                          (item) => canonicalType(item['docType']) == kind.key,
                        ))
                          ListTile(
                            title: Text(
                              item['fileName'] as String? ?? kind.value,
                            ),
                            subtitle: AppStatusChip(
                              domain: StatusDomain.doctorVerification,
                              value: item['status'] as String? ?? '',
                            ),
                            trailing:
                                editable &&
                                    item['status'] == 'pending' &&
                                    item['id'] is String
                                ? Wrap(
                                    children: [
                                      IconButton(
                                        tooltip: l10n.replaceCredential,
                                        icon: const Icon(Icons.swap_horiz),
                                        onPressed: () => _pick(
                                          kind.key,
                                          item['id'] as String,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.deleteCredential,
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () =>
                                            _delete(item['id'] as String),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ),
                if (status == 'rejected')
                  AppPrimaryButton(
                    onPressed:
                        editable &&
                            credentials.any(
                              (item) => item['status'] == 'pending',
                            )
                        ? _resubmit
                        : null,
                    label: l10n.resubmitApplication,
                  ),
              ],
              TextButton(
                onPressed: _busy ? null : _leave,
                child: Text(l10n.signInAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
