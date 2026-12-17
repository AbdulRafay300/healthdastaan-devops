import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/presentation/practitioner_reference_fields.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';

final FutureProvider<Object?> _profileChangesProvider =
    FutureProvider.autoDispose(
      (ref) => ref
          .watch(refinementApiProvider)
          .request('/me/profile-change-requests'),
    );

final FutureProvider<Object?> _credentialsProvider = FutureProvider.autoDispose(
  (ref) async {
    final result = await ref
        .watch(refinementApiProvider)
        .request('/practitioners/me/application');
    return result is Map ? result['credentials'] : null;
  },
);

class ProfileChangeScreen extends ConsumerWidget {
  const ProfileChangeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final requests = ref.watch(_profileChangesProvider);
    final professional =
        auth is Authenticated &&
        (auth.user.activeRole ?? auth.user.role) == 'practitioner';
    final fields = professional
        ? {
            'category': l10n.mobileCategory,
            'registration_authority':
                l10n.mobileCouncilRegistrationNumberRequired,
            'registration_number': l10n.mobileCouncilRegistrationNumberRequired,
            'qualifications': l10n.mobilePersonalProfileQualifications,
            'specializations': l10n.c1Specialization,
          }
        : {
            'full_name': l10n.mobileFullName,
            'identity_number': l10n.mobileNationalIdCnic,
            'date_of_birth': l10n.mobileDateOfBirthRequired,
            'sex': l10n.mobileGender,
          };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.c1ChangeRequests)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (professional) Text(l10n.c1ProfessionalReview),
          for (final item in fields.entries)
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(item.value),
              subtitle: Text(l10n.c1Locked),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final created = await showDialog<bool>(
                  context: context,
                  builder: (_) => _ProfileChangeDialog(
                    field: item.key,
                    label: item.value,
                    professional: professional,
                  ),
                );
                if (context.mounted && created == true) {
                  ref.invalidate(_profileChangesProvider);
                }
              },
            ),
          requests.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => ListTile(
              title: Text(localizedError(context, error)),
              trailing: IconButton(
                tooltip: l10n.retry,
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(_profileChangesProvider),
              ),
            ),
            data: (result) => Column(
              children: [
                if (result is! List || result.isEmpty) Text(l10n.c1NoResults),
                if (result is List)
                  for (final request
                      in result.whereType<Map<String, Object?>>())
                    ListTile(
                      title: Text(
                        fields[request['field']] ?? l10n.c1RequestChange,
                      ),
                      subtitle: Text(switch (request['status']) {
                        'approved' => l10n.c1Approved,
                        'rejected' => l10n.c1Rejected,
                        'cancelled' => l10n.c1Cancelled,
                        _ => l10n.c1Pending,
                      }),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileChangeDialog extends ConsumerStatefulWidget {
  const _ProfileChangeDialog({
    required this.field,
    required this.label,
    required this.professional,
  });
  final String field;
  final String label;
  final bool professional;

  @override
  ConsumerState<_ProfileChangeDialog> createState() =>
      _ProfileChangeDialogState();
}

class _ProfileChangeDialogState extends ConsumerState<_ProfileChangeDialog> {
  final _value = TextEditingController();
  final _familyName = TextEditingController();
  final _reason = TextEditingController();
  String? _support;
  Object? _error;
  String? _validationCode;
  String? _selection;
  bool _busy = false;

  @override
  void dispose() {
    _value.dispose();
    _familyName.dispose();
    _reason.dispose();
    super.dispose();
  }

  Object? _requestedValue() {
    final input = _value.text.trim();
    final cnic = RefinementValidation.cnic(input);
    return switch (widget.field) {
      'full_name'
          when RefinementValidation.name(input) &&
              RefinementValidation.name(_familyName.text) =>
        {'givenName': input, 'familyName': _familyName.text.trim()},
      'identity_number' when cnic != null => {'idType': 'cnic', 'value': cnic},
      'date_of_birth' when _selection != null => _selection,
      'sex' || 'category' when _selection != null => _selection,
      'qualifications' ||
      'specializations' when _selection != null => [_selection],
      'registration_authority' ||
      'registration_number' when input.isNotEmpty => input,
      _ => null,
    };
  }

  Future<void> _submit() async {
    final value = _requestedValue();
    final reason = _reason.text.trim();
    if (value == null || reason.length < 3) {
      setState(
        () => _validationCode = switch (widget.field) {
          'full_name' when value == null => 'NAME_INVALID',
          'identity_number' when value == null => 'CNIC_INVALID',
          _ => 'VALIDATION_FAILED',
        },
      );
      return;
    }
    setState(() {
      _error = null;
      _validationCode = null;
      _busy = true;
    });
    try {
      await ref
          .read(refinementApiProvider)
          .request(
            '/me/profile-change-requests',
            method: 'POST',
            body: {
              'field': widget.field,
              'newValue': value,
              'reason': reason,
              if (_support != null) 'supportingDocumentId': _support,
            },
          );
      _value.clear();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final references = widget.professional
        ? ref.watch(practitionerReferencesProvider).asData?.value
        : null;
    final credentialRows = widget.professional
        ? ref.watch(_credentialsProvider).asData?.value
        : null;
    final documents = widget.professional
        ? null
        : ref.watch(documentsControllerProvider).asData?.value;
    final support = <ReferenceItem>[
      if (documents != null)
        for (final doc in documents.items)
          (code: doc.id, display: doc.fileName),
      if (credentialRows is List)
        for (final item in credentialRows.whereType<Map<String, Object?>>())
          if (item['id'] case final String id)
            (
              code: id,
              display:
                  (item['fileName'] ??
                          item['type'] ??
                          l10n.c1SupportingDocument)
                      .toString(),
            ),
    ];
    final identity = widget.field == 'identity_number';
    final options = switch (widget.field) {
      'category' when references != null => PractitionerReferences.options(
        references.categories,
      ),
      'qualifications' when references != null =>
        references.qualifications
            .where((option) => option.code.toUpperCase() != 'OTHER')
            .toList(),
      'specializations' when references != null => references.specializations,
      'sex' => [
        (code: 'female', display: l10n.mobileFemale),
        (code: 'male', display: l10n.mobileMale),
        (code: 'other', display: l10n.mobileOther),
      ],
      _ => const <ReferenceItem>[],
    };
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.c1RequestChange),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.field == 'date_of_birth')
            ListTile(
              title: Text(widget.label),
              subtitle: _selection == null ? null : Text(_selection!),
              onTap: _busy
                  ? null
                  : () async {
                      final now = DateTime.now();
                      final birth = await showDatePicker(
                        context: context,
                        firstDate: DateTime(now.year - 120, now.month, now.day),
                        lastDate: now,
                        initialDate: DateTime(now.year - 25),
                      );
                      if (mounted && birth != null) {
                        setState(
                          () => _selection = birth
                              .toIso8601String()
                              .split('T')
                              .first,
                        );
                      }
                    },
            )
          else if ([
            'category',
            'qualifications',
            'specializations',
            'sex',
          ].contains(widget.field))
            ReferencePicker(
              label: widget.label,
              options: _busy ? const [] : options,
              value: _selection,
              onChanged: (value) => setState(() => _selection = value),
            )
          else
            TextField(
              controller: _value,
              enabled: !_busy,
              maxLength: 100,
              autocorrect: !identity,
              enableSuggestions: !identity,
              obscureText: identity,
              enableInteractiveSelection: !identity,
              keyboardType: identity ? TextInputType.number : null,
              decoration: InputDecoration(
                labelText: widget.field == 'full_name'
                    ? l10n.mobileFirstNameRequired
                    : widget.label,
              ),
            ),
          if (widget.field == 'full_name')
            TextField(
              controller: _familyName,
              enabled: !_busy,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: l10n.mobileLastNameRequired,
              ),
            ),
          TextField(
            controller: _reason,
            enabled: !_busy,
            maxLength: 1000,
            decoration: InputDecoration(labelText: l10n.c1Reason),
          ),
          ReferencePicker(
            label: l10n.c1SupportingDocument,
            options: _busy ? const [] : support,
            value: _support,
            onChanged: (value) => setState(() => _support = value),
          ),
          if (_validationCode case final code?)
            Text(localizedErrorCode(context, code)),
          if (_error case final error?)
            Semantics(
              liveRegion: true,
              child: Text(localizedError(context, error)),
            ),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.mobileCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(l10n.c1Submit),
        ),
      ],
    );
  }
}
