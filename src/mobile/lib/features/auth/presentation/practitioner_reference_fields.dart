import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';

typedef ReferenceItem = ({String code, String display});

class PractitionerReferences {
  const PractitionerReferences(
    this.categories,
    this.qualifications,
    this.specializations,
  );

  final List<Map<String, dynamic>> categories;
  final List<ReferenceItem> qualifications;
  final List<ReferenceItem> specializations;

  static List<ReferenceItem> options(Iterable<Map<String, dynamic>> items) => [
    for (final item in items)
      if (item['active'] != false &&
          item['code'] is String &&
          item['display'] is String)
        (code: item['code'] as String, display: item['display'] as String),
  ];

  List<ReferenceItem> compatible(
    String? category, {
    required bool qualification,
  }) {
    final item = categories
        .where((option) => option['code'] == category)
        .firstOrNull;
    final mappings =
        item?[qualification ? 'qualifications' : 'specializations'];
    if (mappings is! List) return const [];
    final key = qualification ? 'qualificationCode' : 'specializationCode';
    final accepted = mappings
        .whereType<Map<String, Object?>>()
        .map((map) => map[key])
        .toSet();
    return (qualification ? qualifications : specializations)
        .where((option) => accepted.contains(option.code))
        .toList();
  }
}

final practitionerReferencesProvider = FutureProvider<PractitionerReferences>((
  ref,
) async {
  final api = ref.watch(refinementApiProvider);
  final data = await Future.wait([
    api.request('/reference/practitioner-categories'),
    api.request('/reference/qualifications'),
    api.request('/reference/specializations'),
  ]);
  List<Map<String, dynamic>> rows(Object? raw) {
    if (raw is! List) throw const FormatException('Invalid reference response');
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  return PractitionerReferences(
    rows(data[0]),
    PractitionerReferences.options(rows(data[1])),
    PractitionerReferences.options(rows(data[2])),
  );
});

class ReferencePicker extends StatelessWidget {
  const ReferencePicker({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
    this.error,
  });
  final String label;
  final List<ReferenceItem> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final title = options
        .where((item) => item.code == value)
        .firstOrNull
        ?.display;
    return ListTile(
      title: Text(label),
      subtitle: Text(error ?? title ?? context.l10n.c1Search),
      trailing: const Icon(Icons.search),
      enabled: options.isNotEmpty,
      onTap: options.isEmpty
          ? null
          : () async {
              final code = await showDialog<String>(
                context: context,
                builder: (_) =>
                    _SearchReferences(options: options, title: label),
              );
              if (context.mounted && code != null) onChanged(code);
            },
    );
  }
}

class _SearchReferences extends StatefulWidget {
  const _SearchReferences({required this.options, required this.title});
  final List<ReferenceItem> options;
  final String title;

  @override
  State<_SearchReferences> createState() => _SearchReferencesState();
}

class _SearchReferencesState extends State<_SearchReferences> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matching = widget.options.where(
      (item) =>
          item.display.toLowerCase().contains(_query) ||
          item.code.toLowerCase().contains(_query),
    );
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 320,
        height: 320,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(labelText: context.l10n.c1Search),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
            Expanded(
              child: matching.isEmpty
                  ? Center(child: Text(context.l10n.c1NoResults))
                  : ListView(
                      children: [
                        for (final item in matching)
                          ListTile(
                            title: Text(item.display),
                            onTap: () => Navigator.of(context).pop(item.code),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
