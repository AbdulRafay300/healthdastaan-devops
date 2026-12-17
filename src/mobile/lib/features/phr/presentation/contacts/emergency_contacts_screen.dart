import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/phr/application/contacts_controller.dart';
import 'package:healthdastaan/features/phr/data/models/patient_contact_model.dart';

/// Emergency Contacts (ICE) management screen for /v1/phr/me/contacts (UC-12).
class EmergencyContactsScreen extends ConsumerWidget {
  const EmergencyContactsScreen({super.key});

  static final _phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

  Future<void> _showContactDialog(
    BuildContext context,
    WidgetRef ref, {
    PatientContactModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final relCtrl = TextEditingController(text: existing?.relationship ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existing == null
              ? context.l10n.mobileAddEmergencyContact
              : context.l10n.mobileEditEmergencyContact,
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileFullName,
                ),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? context.l10n.mobileEnterContactName
                    : null,
              ),
              const SizedBox(height: DesignTokens.space12),
              AppTextField(
                controller: relCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileRelationshipEGSpouseParent,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? context.l10n.mobileEnterRelationship
                    : null,
              ),
              const SizedBox(height: DesignTokens.space12),
              AppTextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: context.l10n.mobilePhone923001234567,
                ),
                validator: (v) {
                  final raw = v?.trim() ?? '';
                  if (!_phoneRegex.hasMatch(raw)) {
                    return context.l10n.invalidContactPhone;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.mobileCancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: Text(context.l10n.mobileSave),
          ),
        ],
      ),
    );

    if (saved == true) {
      try {
        if (existing == null) {
          await ref
              .read(contactsControllerProvider.notifier)
              .addContact(
                name: nameCtrl.text,
                relationship: relCtrl.text,
                phone: phoneCtrl.text,
              );
        } else {
          await ref
              .read(contactsControllerProvider.notifier)
              .updateContact(
                id: existing.id,
                name: nameCtrl.text,
                relationship: relCtrl.text,
                phone: phoneCtrl.text,
              );
        }
      } on Object catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizedError(context, e))),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PatientContactModel contact,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.mobileRemoveEmergencyContact),
        content: Text('Remove ${contact.name} from your emergency contacts?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.mobileCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.mobileRemove),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(contactsControllerProvider.notifier)
          .deleteContact(contact.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts (ICE)')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showContactDialog(context, ref),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(context.l10n.mobileAddContact),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(contactsControllerProvider.notifier).refresh(),
        child: contactsAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(DesignTokens.space20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(contactsControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (contacts) {
            if (contacts.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(DesignTokens.space20),
                children: [
                  AppEmptyState(
                    title: context.l10n.mobileNoEmergencyContacts,
                    description: context
                        .l10n
                        .mobileAddATrustedFamilyMemberOrEmergencyContactForYourIceFhirProfile,
                    icon: Icons.contact_emergency_outlined,
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(DesignTokens.space16),
              itemCount: contacts.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: DesignTokens.space12),
              itemBuilder: (ctx, idx) {
                final c = contacts[idx];
                return AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.contact_phone_rounded, size: 28),
                      const SizedBox(width: DesignTokens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: Theme.of(ctx).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${c.relationship} • ${c.phone}',
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: context.l10n.mobileEditContact,
                        onPressed: () =>
                            _showContactDialog(context, ref, existing: c),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: Icon(
                          Icons.delete_outline,
                          color: Theme.of(ctx).colorScheme.error,
                        ),
                        tooltip: context.l10n.mobileRemoveContact,
                        onPressed: () => _confirmDelete(context, ref, c),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
