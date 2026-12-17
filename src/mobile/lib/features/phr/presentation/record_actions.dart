import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/phr/data/models/record_origin.dart';

final FutureProviderFamily<Object?, String> _recordVersions = FutureProvider
    .autoDispose
    .family(
      (ref, path) => ref.watch(refinementApiProvider).request('$path/history'),
      retry: (_, _) => null,
    );

enum RecordKind {
  observation('observation', 'observations', 'status'),
  condition('condition', 'conditions', 'verificationStatus'),
  allergy('allergy', 'allergies', 'verificationStatus'),
  medication('medication_statement', 'medication-statements', 'status'),
  document('document_reference', 'documents', 'status');

  const RecordKind(this.code, this.resource, this.removalField);
  final String code;
  final String resource;
  final String removalField;
}

class RecordActions extends ConsumerWidget {
  const RecordActions({
    required this.kind,
    required this.id,
    required this.origin,
    required this.onChanged,
    super.key,
    this.value,
    this.numeric = false,
    this.loinc,
    this.unitCode,
    this.bloodPressure,
  });

  final RecordKind kind;
  final String id;
  final RecordOrigin origin;
  final VoidCallback onChanged;
  final String? value;
  final bool numeric;
  final String? loinc;
  final String? unitCode;
  final (double, double)? bloodPressure;

  String get _historyPath => '/phr/records/${kind.code}/$id';

  Future<void> _history(BuildContext context, WidgetRef ref) async {
    final future = ref.read(_recordVersions(_historyPath).future);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.c1History),
        content: FutureBuilder<Object?>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(localizedError(context, snapshot.error!));
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            final versions = snapshot.data;
            if (versions is! List || versions.isEmpty) {
              return Text(context.l10n.c1NoResults);
            }
            return SizedBox(
              width: 320,
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final version
                      in versions.whereType<Map<String, Object?>>())
                    ListTile(
                      title: Text(
                        '${context.l10n.c1Edited} · ${version['version']}',
                      ),
                      subtitle: Text(
                        [
                          if (version['createdAt'] case final String date) date,
                          if (version['reason'] case final String reason)
                            reason,
                          if (version['snapshot']
                              case final Map<String, Object?> previous)
                            for (final field in [
                              'valueNumeric',
                              'valueString',
                              'codeDisplay',
                              'reaction',
                              'dosageText',
                              'description',
                            ])
                              if (previous[field] case final Object value)
                                value.toString(),
                        ].join('\n'),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.mobileCancel),
          ),
        ],
      ),
    );
  }

  Future<void> _change(
    BuildContext context,
    RefinementApi api, {
    required bool owned,
    required bool recent,
    bool remove = false,
  }) async {
    final l10n = context.l10n;
    final title = !owned
        ? l10n.c1RequestCorrection
        : remove
        ? l10n.c1Remove
        : recent
        ? l10n.c1Edit
        : l10n.c1CorrectEntry;
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _RecordMutationDialog(
        title: title,
        value: owned && !remove ? value : null,
        editing: owned && !remove,
        numeric: numeric || bloodPressure != null,
        bloodPressure: bloodPressure,
        removal: remove,
        needsReason: !owned || !recent,
        inputValid: (text) {
          if (!numeric) return text.isNotEmpty;
          final number = double.tryParse(text);
          if (number == null || !number.isFinite) return false;
          if (loinc case final String code when unitCode != null) {
            return RefinementValidation.vital(code, number, unitCode!);
          }
          return true;
        },
        onSubmit: (value, reason, pressure) async {
          if (!owned) {
            await api.request(
              '$_historyPath/correction-requests',
              method: 'POST',
              body: {'reason': reason},
            );
            return;
          }
          final field = switch (kind) {
            RecordKind.observation => numeric ? 'valueNumeric' : 'valueString',
            RecordKind.condition => 'codeDisplay',
            RecordKind.allergy => 'reaction',
            RecordKind.medication => 'dosageText',
            RecordKind.document => 'description',
          };
          await api.request(
            '/phr/${kind.resource}/$id',
            method: 'PATCH',
            body: {
              if (remove)
                kind.removalField: 'entered_in_error'
              else if (pressure != null)
                'components': [
                  {
                    'code': '8480-6',
                    'codeSystem': 'http://loinc.org',
                    'unitCode': 'mm[Hg]',
                    'value': pressure.$1,
                  },
                  {
                    'code': '8462-4',
                    'codeSystem': 'http://loinc.org',
                    'unitCode': 'mm[Hg]',
                    'value': pressure.$2,
                  },
                ]
              else
                field: numeric ? double.parse(value) : value,
              if (reason.isNotEmpty) 'reason': reason,
            },
          );
        },
      ),
    );
    if (changed == true && context.mounted) onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth is! Authenticated || !auth.user.isPatient || id.isEmpty) {
      return const SizedBox.shrink();
    }
    final owned = origin.ownedBy(auth.user.id);
    final recent = origin.withinDefaultEditWindow(DateTime.now());
    final api = ref.watch(refinementApiProvider);
    final l10n = context.l10n;
    final versions = origin.hasPotentialHistory
        ? ref.watch(_recordVersions(_historyPath)).asData?.value
        : null;
    return Wrap(
      children: [
        TextButton(
          onPressed: () => _history(context, ref),
          child: Text(
            versions is List && versions.isNotEmpty
                ? l10n.c1Edited
                : l10n.c1History,
          ),
        ),
        if (!origin.enteredInError && owned) ...[
          if (kind != RecordKind.observation ||
              loinc != '85354-9' ||
              bloodPressure != null)
            TextButton(
              onPressed: () =>
                  _change(context, api, owned: true, recent: recent),
              child: Text(recent ? l10n.c1Edit : l10n.c1CorrectEntry),
            ),
          TextButton(
            onPressed: () => _change(
              context,
              api,
              owned: true,
              recent: recent,
              remove: true,
            ),
            child: Text(l10n.c1Remove),
          ),
        ] else if (!origin.enteredInError && origin.hasAuthor)
          TextButton(
            onPressed: () => _change(context, api, owned: false, recent: false),
            child: Text(l10n.c1RequestCorrection),
          ),
      ],
    );
  }
}

class _RecordMutationDialog extends StatefulWidget {
  const _RecordMutationDialog({
    required this.title,
    required this.value,
    required this.editing,
    required this.numeric,
    required this.bloodPressure,
    required this.removal,
    required this.needsReason,
    required this.inputValid,
    required this.onSubmit,
  });
  final String title;
  final String? value;
  final bool editing;
  final bool numeric;
  final (double, double)? bloodPressure;
  final bool removal;
  final bool needsReason;
  final bool Function(String) inputValid;
  final Future<void> Function(
    String value,
    String reason,
    (double, double)? pressure,
  )
  onSubmit;

  @override
  State<_RecordMutationDialog> createState() => _RecordMutationDialogState();
}

String _formatNumericInput(double? value) {
  if (value == null) return '';
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toString();
}

class _RecordMutationDialogState extends State<_RecordMutationDialog> {
  late final _value = TextEditingController(text: widget.value);
  late final _systolic = TextEditingController(
    text: _formatNumericInput(widget.bloodPressure?.$1),
  );
  late final _diastolic = TextEditingController(
    text: _formatNumericInput(widget.bloodPressure?.$2),
  );
  final _reason = TextEditingController();
  final _form = GlobalKey<FormState>();
  late bool _needsReason = widget.needsReason;
  Object? _error;
  bool _busy = false;

  @override
  void dispose() {
    _value.dispose();
    _systolic.dispose();
    _diastolic.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pressure = widget.editing && widget.bloodPressure != null
          ? (
              double.parse(_systolic.text.trim()),
              double.parse(_diastolic.text.trim()),
            )
          : null;
      await widget.onSubmit(_value.text.trim(), _reason.text.trim(), pressure);
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _needsReason =
            _needsReason ||
            ErrorMapper.fromObject(error).errorCode ==
                'RECORD_AMENDMENT_REASON_REQUIRED';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.removal) Text(l10n.c1RemoveNotice),
            if (widget.editing && widget.bloodPressure != null) ...[
              TextFormField(
                enabled: !_busy,
                controller: _systolic,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autovalidateMode: AutovalidateMode.onUnfocus,
                decoration: InputDecoration(
                  labelText: l10n.mobileSystolicRequired,
                  suffixText: 'mmHg',
                ),
                validator: (value) =>
                    RefinementValidation.vital(
                      '8480-6',
                      double.tryParse(value?.trim() ?? ''),
                      'mm[Hg]',
                    )
                    ? null
                    : localizedErrorCode(context, 'VITAL_VALUE_OUT_OF_RANGE'),
              ),
              TextFormField(
                enabled: !_busy,
                controller: _diastolic,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autovalidateMode: AutovalidateMode.onUnfocus,
                decoration: InputDecoration(
                  labelText: l10n.mobileDiastolicRequired,
                  suffixText: 'mmHg',
                ),
                validator: (value) {
                  final diastolic = double.tryParse(value?.trim() ?? '');
                  if (!RefinementValidation.vital(
                    '8462-4',
                    diastolic,
                    'mm[Hg]',
                  )) {
                    return localizedErrorCode(
                      context,
                      'VITAL_VALUE_OUT_OF_RANGE',
                    );
                  }
                  final systolic = double.tryParse(_systolic.text.trim());
                  return systolic != null && systolic <= diastolic!
                      ? localizedErrorCode(context, 'BLOOD_PRESSURE_INVALID')
                      : null;
                },
              ),
            ] else if (widget.editing)
              TextFormField(
                controller: _value,
                enabled: !_busy,
                autovalidateMode: AutovalidateMode.onUnfocus,
                maxLength: widget.numeric ? 16 : 255,
                keyboardType: widget.numeric
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : null,
                decoration: InputDecoration(labelText: l10n.c1Edit),
                validator: (value) => widget.inputValid(value?.trim() ?? '')
                    ? null
                    : localizedErrorCode(
                        context,
                        widget.numeric
                            ? 'VITAL_VALUE_OUT_OF_RANGE'
                            : 'VALIDATION_FAILED',
                      ),
              ),
            if (_needsReason)
              TextFormField(
                controller: _reason,
                enabled: !_busy,
                autovalidateMode: AutovalidateMode.onUnfocus,
                maxLength: 1000,
                decoration: InputDecoration(labelText: l10n.c1Reason),
                validator: (value) => (value?.trim().length ?? 0) >= 3
                    ? null
                    : localizedErrorCode(
                        context,
                        'RECORD_AMENDMENT_REASON_REQUIRED',
                      ),
              ),
            if (_busy) const LinearProgressIndicator(),
            if (_error case final error?)
              Semantics(
                liveRegion: true,
                child: Text(
                  localizedError(context, error),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.mobileCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(widget.removal ? l10n.c1Remove : l10n.c1Submit),
        ),
      ],
    );
  }
}
