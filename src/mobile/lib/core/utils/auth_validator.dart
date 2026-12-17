import 'package:flutter/foundation.dart';

/// Detailed breakdown of password security criteria.
@immutable
class PasswordValidationResult {
  const PasswordValidationResult({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasNumber,
    required this.hasSpecialChar,
  });

  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasNumber;
  final bool hasSpecialChar;

  /// True if all 5 clinical password complexity rules are satisfied.
  bool get isValid =>
      hasMinLength &&
      hasUppercase &&
      hasLowercase &&
      hasNumber &&
      hasSpecialChar;

  /// Visual score from 0.0 to 1.0 for password strength telemetry bar.
  double get score {
    var count = 0;
    if (hasMinLength) count++;
    if (hasUppercase) count++;
    if (hasLowercase) count++;
    if (hasNumber) count++;
    if (hasSpecialChar) count++;
    return count / 5.0;
  }

  /// Text representation for UI chip.
  String get strengthLabel {
    final s = score;
    if (s <= 0.4) return 'Weak';
    if (s <= 0.8) return 'Moderate';
    return 'Strong';
  }
}

/// Centralized security validation utility matching backend specifications exactly.
class AuthValidator {
  const AuthValidator._();

  /// RFC 5322 compliant email regex matching backend
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
  );

  /// Phone regex supporting both international E.164 and local PK format
  /// Matches backend `/^(\+?[1-9]\d{7,14}|03\d{9})$/`
  static final RegExp _phoneRegExp = RegExp(
    r'^(\+?[1-9]\d{7,14}|03\d{9})$',
  );

  /// Pakistani mobile number detection pattern for normalization
  static final RegExp _pakistaniMobileDetect = RegExp(
    r'^(?:\+92|0092|92|0)?(3[0-9]{9})$',
  );

  /// Pakistani CNIC regex: 13 digits with optional hyphens (5-7-1)
  static final RegExp _cnicRegExp = RegExp(
    r'^\d{5}-?\d{7}-?\d{1}$',
  );

  /// OTP regex: strictly 6 numeric digits
  static final RegExp _otpRegExp = RegExp(r'^\d{6}$');

  /// ISO 3166-1 alpha-2 nationality code: exactly 2 letters
  static final RegExp _iso2CountryRegExp = RegExp(r'^[A-Za-z]{2}$');

  /// Valid practitioner medical specialties with human-readable labels.
  static const Map<String, String> practitionerCategories = {
    'psychiatrist': 'Psychiatrist',
    'clinical_psychologist': 'Clinical Psychologist',
    'counselling_psychologist': 'Counselling Psychologist',
    'psychotherapist': 'Psychotherapist',
    'counselor': 'Counselor',
    'psychiatric_nurse': 'Psychiatric Nurse',
    'psychiatric_social_worker': 'Psychiatric Social Worker',
    'school_counselor': 'School Counselor',
    'child_adolescent_specialist': 'Child & Adolescent Specialist',
    'couples_family_therapist': 'Couples & Family Therapist',
    'addiction_counselor': 'Addiction Counselor',
    'occupational_therapist': 'Occupational Therapist',
    'general_physician': 'General Physician',
    'peer_support_worker': 'Peer Support Worker',
  };

  /// Validates standard email address.
  static bool isValidEmail(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    return _emailRegExp.hasMatch(trimmed);
  }

  /// Form field validator for email.
  static String? validateEmail(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Please provide an email address' : null;
    }
    if (!isValidEmail(value)) {
      return 'Please provide a valid email address';
    }
    return null;
  }

  /// Validates phone number against backend spec (E.164 or PK 03XXXXXXXXX).
  static bool isValidPhone(String? value) {
    if (value == null) return false;
    final clean = value.replaceAll(RegExp(r'[\s().-]'), '');
    if (clean.isEmpty) return false;
    return _phoneRegExp.hasMatch(clean);
  }

  /// Form field validator for phone.
  static String? validatePhone(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Phone number is required' : null;
    }
    if (!isValidPhone(value)) {
      return 'Phone number must be a valid E.164 or mobile format (e.g. +923001234567)';
    }
    return null;
  }

  /// Normalizes Pakistani phone number into standard international format (+923001234567).
  static String? normalizePhone(String? value) {
    if (value == null) return null;
    final clean = value.replaceAll(RegExp(r'[\s().-]'), '');
    final match = _pakistaniMobileDetect.firstMatch(clean);
    if (match != null) {
      final subscriber = match.group(1);
      return '+92$subscriber';
    }
    return clean.startsWith('+') ? clean : '+$clean';
  }

  static String normalizeIdentifier(String value) {
    final trimmed = value.trim();
    if (trimmed.contains('@')) return trimmed.toLowerCase();
    final digits = trimmed.replaceAll('-', '');
    if (RegExp(r'^[0-9]{13}$').hasMatch(digits)) return digits;
    return normalizePhone(trimmed) ?? trimmed;
  }

  static bool isValidIdentifier(String value) =>
      isValidEmail(value) ||
      RegExp(r'^[0-9]{5}-?[0-9]{7}-?[0-9]$').hasMatch(value.trim()) ||
      isValidPhone(value);

  /// Validates CNIC format for PK or passport/ID length for international nationals.
  static bool isValidCnic(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (_cnicRegExp.hasMatch(trimmed)) return true;
    final rawDigits = trimmed.replaceAll(RegExp(r'\D'), '');
    return rawDigits.length == 13;
  }

  /// Validates national ID according to nationality code.
  static String? validateNationalId(
    String? value, {
    String nationalityCode = 'PK',
  }) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }
    final trimmed = value.trim();
    if (nationalityCode.toUpperCase() == 'PK') {
      if (!isValidCnic(trimmed)) {
        return 'CNIC must match format: 42101-1234567-1 (13 digits)';
      }
    } else {
      if (trimmed.length < 4 || trimmed.length > 30) {
        return 'nationalId must be between 4 and 30 characters';
      }
    }
    return null;
  }

  /// Formats raw digits into standard Pakistani CNIC format (XXXXX-XXXXXXX-X).
  static String formatCnic(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 5) return digits;
    if (digits.length <= 12) {
      return '${digits.substring(0, 5)}-${digits.substring(5)}';
    }
    return '${digits.substring(0, 5)}-${digits.substring(5, 12)}-${digits.substring(12, 13)}';
  }

  /// Validates person name (only letters, spaces, hyphens; min 2 chars, max 50).
  static bool isValidName(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.length < 2 || trimmed.length > 50) return false;
    return RegExp(r"^[a-zA-Z\s\-']+$").hasMatch(trimmed);
  }

  /// Form field validator for name.
  static String? validateName(String? value, {String label = 'Name'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    if (value.trim().length < 2) {
      return '$label must be at least 2 characters long';
    }
    if (!isValidName(value)) {
      return '$label must contain letters, spaces, or hyphens only';
    }
    return null;
  }

  /// Validates OTP code: exactly 6 numeric digits.
  static bool isValidOtp(String? value) {
    if (value == null) return false;
    return _otpRegExp.hasMatch(value.trim());
  }

  /// Form field validator for OTP.
  static String? validateOtp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'OTP code is required';
    }
    if (!isValidOtp(value)) {
      return 'OTP code must be exactly 6 numeric digits';
    }
    return null;
  }

  /// Validates nationality code: ISO 3166-1 alpha-2 (2 uppercase letters).
  static bool isValidNationality(String? value) {
    if (value == null) return false;
    return _iso2CountryRegExp.hasMatch(value.trim());
  }

  /// Form field validator for nationality.
  static String? validateNationality(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nationality is required';
    }
    if (!isValidNationality(value)) {
      return 'nationality_code must be a 2-letter ISO country code';
    }
    return null;
  }

  /// Evaluates password strength criteria.
  static PasswordValidationResult validatePassword(String? password) {
    final pwd = password ?? '';
    return PasswordValidationResult(
      hasMinLength: pwd.length >= 8,
      hasUppercase: RegExp('[A-Z]').hasMatch(pwd),
      hasLowercase: RegExp('[a-z]').hasMatch(pwd),
      hasNumber: RegExp('[0-9]').hasMatch(pwd),
      hasSpecialChar: RegExp(r'[@$!%*?&#^()_+\-=[\]{}|;:,.<>]').hasMatch(pwd),
    );
  }

  /// Comprehensive password field validator returning exact backend requirement message.
  static String? validatePasswordField(
    String? value, {
    String requiredMessage = 'Password is required',
    String minimumMessage = 'Password must be at least 8 characters long',
    String complexityMessage =
        'Password must be at least 8 characters long and contain at least one uppercase letter, one lowercase letter, one number, and one special character',
  }) {
    if (value == null || value.isEmpty) {
      return requiredMessage;
    }
    if (value.length < 8) {
      return minimumMessage;
    }
    if (!validatePassword(value).isValid) {
      return complexityMessage;
    }
    return null;
  }

  /// Validates date of birth: must be valid past date within 125 years.
  static String? validateDob(DateTime? date) {
    if (date == null) return null;
    final now = DateTime.now();
    final minDate = DateTime(now.year - 125, now.month, now.day);
    if (!DateTime(
          date.year,
          date.month,
          date.day,
        ).isBefore(DateTime(now.year, now.month, now.day)) ||
        date.isBefore(minDate)) {
      return 'dateOfBirth must be a valid date in the past within 125 years';
    }
    return null;
  }

  /// Validates practitioner medical registration / council license number (3 to 50 chars).
  static String? validateRegistrationNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Registration number is required';
    }
    final trimmed = value.trim();
    if (trimmed.length < 3 || trimmed.length > 50) {
      return 'Registration number must be between 3 and 50 characters';
    }
    return null;
  }

  /// Validates practitioner specialty category against backend allowed enum values.
  static String? validateCategory(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select a valid practitioner specialty category';
    }
    if (!practitionerCategories.containsKey(value.trim())) {
      return 'Please select a valid practitioner specialty category';
    }
    return null;
  }

  /// Validates country of registration (ISO 3166-1 alpha-2).
  static String? validateRegistrationCountry(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Defaults to 'PK'
    }
    if (!_iso2CountryRegExp.hasMatch(value.trim())) {
      return 'registrationCountry must be a 2-letter ISO country code';
    }
    return null;
  }
}
