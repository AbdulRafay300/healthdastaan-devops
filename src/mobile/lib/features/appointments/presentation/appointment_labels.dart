import 'package:flutter/widgets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';

String appointmentTypeLabel(BuildContext context, String type) {
  final l10n = context.l10n;
  return switch (type) {
    'online' => l10n.appointmentsTypeOnline,
    'both' => l10n.appointmentsTypeBoth,
    _ => l10n.appointmentsTypeInPerson,
  };
}

String feeBandLabel(BuildContext context, String? band) {
  final l10n = context.l10n;
  return band == 'night'
      ? l10n.appointmentsFeeBandNight
      : l10n.appointmentsFeeBandDay;
}

String formatConsultationFee(
  BuildContext context,
  double? amount, {
  String currency = 'PKR',
}) {
  if (amount == null) return context.l10n.appointmentsFeeTbd;
  final lang = Localizations.localeOf(context).languageCode;
  return DisplayFormats.currencyAmount(amount, lang, currency: currency);
}
