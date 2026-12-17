import 'package:intl/intl.dart';

/// Presentation formats. Keep API payloads independent of display values.
abstract final class DisplayFormats {
  static String cnic(String value) {
    final compact = value.replaceAll('-', '').trim();
    if (RegExp(r'^[0-9Xx*]{13}$').hasMatch(compact)) {
      final last = compact[12];
      if (RegExp(r'^[0-9]$').hasMatch(last)) return 'XXXXX-XXXXXXX-$last';
    }
    return 'XXXXX-XXXXXXX-X';
  }

  static String phone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (RegExp(r'^(92|0)3\d{9}$').hasMatch(digits)) {
      final suffix = digits.substring(digits.length - 2);
      return '+92 3XX XXXXX$suffix';
    }
    return 'XXXXXXXX';
  }

  static String email(String value) {
    final trimmed = value.trim();
    final at = trimmed.indexOf('@');
    if (at <= 0 || at >= trimmed.length - 1) return '***@***';
    return '${trimmed[0]}***${trimmed.substring(at)}';
  }

  static String date(String? value, String languageCode) {
    if (value == null) return '—';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return '—';
    final date = value.length == 10
        ? parsed
        : parsed.toUtc().add(const Duration(hours: 5));
    return _westernDigits(DateFormat('dd MMM yyyy', languageCode).format(date));
  }

  static String _westernDigits(String input) {
    const eastern = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    var out = input;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(eastern[i], '$i').replaceAll(arabicIndic[i], '$i');
    }
    return out;
  }

  static DateTime toPakistanTime(DateTime instant) =>
      instant.toUtc().add(const Duration(hours: 5));

  /// Converts a Pakistan Standard Time (Asia/Karachi, UTC+5) wall-clock date/time
  /// cleanly into a UTC [DateTime] independent of the device's OS timezone.
  static DateTime pakistanWallClockToUtc(
    int year,
    int month,
    int day,
    int hour,
    int minute,
  ) {
    return DateTime.utc(year, month, day, hour, minute)
        .subtract(const Duration(hours: 5));
  }

  static String pakistanDayKey(DateTime instant) {
    final local = toPakistanTime(instant);
    final mm = local.month.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    return '${local.year}-$mm-$dd';
  }

  static String pakistanDayHeader(DateTime instant, String languageCode) {
    final local = toPakistanTime(instant);
    return _westernDigits(
      DateFormat('dd MMM yyyy', languageCode).format(local),
    );
  }

  static String pakistanTime(DateTime instant, String languageCode) {
    final local = toPakistanTime(instant);
    final clockLocale = languageCode == 'ur' ? 'en' : languageCode;
    return DateFormat('h:mm a', clockLocale).format(local);
  }

  static String pakistanTimeRange(
    DateTime start,
    DateTime end,
    String languageCode,
  ) {
    final startTime = pakistanTime(start, languageCode);
    final endTime = pakistanTime(end, languageCode);
    final range = '$startTime – $endTime (PKT)';
    // Keep the Western-digit clock and PKT marker together in Urdu paragraphs.
    return languageCode == 'ur' ? '\u2066$range\u2069' : range;
  }

  static String pakistanDateTime(
    DateTime instant,
    String languageCode, {
    bool includeTimezone = false,
  }) {
    final date = pakistanDayHeader(instant, languageCode);
    final time = pakistanTime(instant, languageCode);
    final clock = includeTimezone ? '$time PKT' : time;
    return languageCode == 'ur' ? '$date، \u2066$clock\u2069' : '$date, $clock';
  }

  static String currencyAmount(
    double amount,
    String languageCode, {
    String currency = 'PKR',
  }) {
    final formattedNumber = amount == amount.roundToDouble()
        ? NumberFormat('#,##0', 'en_US').format(amount)
        : NumberFormat('#,##0.##', 'en_US').format(amount);
    if (currency.toUpperCase() == 'PKR') {
      return languageCode == 'ur'
          ? '$formattedNumber روپے'
          : 'Rs $formattedNumber';
    }
    return '${currency.toUpperCase()} $formattedNumber';
  }
}
