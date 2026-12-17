import 'package:flutter/widgets.dart';
import 'package:healthdastaan/core/l10n/contract_errors.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';

String localizedError(BuildContext context, Object error) {
  final mapped = ErrorMapper.fromObject(error);
  final message = localizedErrorCode(context, mapped.errorCode);
  final reference = mapped.requestId;
  if (reference == null ||
      !RegExp(r'^[a-zA-Z0-9_-]{1,80}$').hasMatch(reference)) {
    return message;
  }
  return '$message\n${context.l10n.c1ErrorReference} $reference';
}

String localizedErrorCode(BuildContext context, String? code) {
  final messages = contractErrorMessages[code];
  if (messages == null) {
    return switch (code) {
      'REQUEST_TIMEOUT' => context.l10n.c1NetworkTimeout,
      'SERVER_UNREACHABLE' => context.l10n.c1ServerUnreachable,
      _ => context.l10n.errorFallback,
    };
  }
  return Localizations.localeOf(context).languageCode == 'ur'
      ? messages.$2
      : messages.$1;
}
