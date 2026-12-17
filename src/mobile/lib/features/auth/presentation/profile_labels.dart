import 'package:flutter/widgets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';

String profileName(BuildContext context, UserEntity user) {
  final name = user.fullNameApi?.trim();
  if (name != null && name.isNotEmpty) return name;
  final parts = [user.givenName, user.familyName]
      .whereType<String>()
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join(' ');
  if (parts.isNotEmpty) return parts;
  if (user.email case final email? when email.trim().isNotEmpty) return email;
  if (user.phoneNumber case final phone? when phone.trim().isNotEmpty) {
    return DisplayFormats.phone(phone);
  }
  return user.isPractitioner
      ? context.l10n.mobilePractitioner
      : context.l10n.homePatient;
}

String profileContact(BuildContext context, UserEntity user) {
  if (user.email case final email? when email.trim().isNotEmpty) return email;
  if (user.phoneNumber case final phone? when phone.trim().isNotEmpty) {
    return DisplayFormats.phone(phone);
  }
  return user.id.isEmpty
      ? context.l10n.profilePrivateAccount
      : context.l10n.profileAccountReference(user.id);
}
