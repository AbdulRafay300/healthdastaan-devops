import 'package:healthdastaan/core/utils/auth_validator.dart';

/// Mobile checks for the published CR-02 validation rules.
abstract final class RefinementValidation {
  static String? phone(String? value) {
    final input = value?.trim() ?? '';
    if (!RegExp(r'^(03\d{2}-?\d{7}|\+923\d{9})$').hasMatch(input)) return null;
    return AuthValidator.normalizePhone(input);
  }

  static String? email(String? value) {
    final input = value?.trim().toLowerCase() ?? '';
    return input.length <= 254 && AuthValidator.isValidEmail(input)
        ? input
        : null;
  }

  static bool name(String? value) {
    final input = value?.trim() ?? '';
    return input.length >= 2 &&
        input.length <= 100 &&
        RegExp(
          r"^[a-zA-Z\u0621-\u063A\u0641-\u064A\u0671-\u06D3\u06D5 .'’-]+$",
        ).hasMatch(input);
  }

  static bool birthDate(DateTime birth, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final earliest = DateTime(now.year - 120, now.month, now.day);
    final date = DateTime(birth.year, birth.month, birth.day);
    return !date.isAfter(today) && !date.isBefore(earliest);
  }

  static String? cnic(String? value) {
    final input = value?.trim() ?? '';
    return RegExp(r'^(\d{13}|\d{5}-\d{7}-\d)$').hasMatch(input)
        ? input.replaceAll('-', '')
        : null;
  }

  static String? passport(String? value) {
    final input = value?.trim().toUpperCase() ?? '';
    return RegExp(r'^[A-Z0-9]{6,9}$').hasMatch(input) ? input : null;
  }

  static bool pmdc(String? value) => RegExp(
    r'^\d{1,7}-[A-Z]{1,2}$',
  ).hasMatch(value?.trim().toUpperCase() ?? '');

  static bool fee(String value) {
    final input = value.trim();
    final parsed = int.tryParse(input);
    return RegExp(r'^\d+$').hasMatch(input) &&
        parsed != null &&
        parsed <= 50000;
  }

  static bool qualificationYear(int year, DateTime? birth, int currentYear) =>
      birth != null && year >= birth.year + 16 && year <= currentYear;

  static const Map<String, (num, num, String)> _vitalRanges = {
    '8480-6': (50, 260, 'mm[Hg]'),
    '8462-4': (30, 160, 'mm[Hg]'),
    '8867-4': (25, 250, '/min'),
    '8310-5': (30, 45, 'Cel'),
    '59408-5': (50, 100, '%'),
    '2339-0': (20, 600, 'mg/dL'),
    '29463-7': (0.5, 400, 'kg'),
    '8302-2': (30, 250, 'cm'),
  };

  static bool vital(String code, double? value, String unit) {
    final range = _vitalRanges[code];
    if (range == null || value == null || !value.isFinite) return false;
    if (code == '8310-5' && unit == '[degF]') {
      return value >= 86 && value <= 113;
    }
    return unit == range.$3 && value >= range.$1 && value <= range.$2;
  }

  static bool bloodPressure(double systolic, double diastolic) =>
      vital('8480-6', systolic, 'mm[Hg]') &&
      vital('8462-4', diastolic, 'mm[Hg]') &&
      systolic > diastolic;

  static bool measurementTime(
    DateTime measured,
    DateTime now,
    DateTime? birth,
  ) => !measured.isAfter(now) && (birth == null || !measured.isBefore(birth));
}
