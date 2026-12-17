import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/cnic_input_formatter.dart';

void main() {
  group('AuthValidator.isValidEmail', () {
    test('returns true for valid email formats', () {
      expect(AuthValidator.isValidEmail('patient@healthdastaan.com'), isTrue);
      expect(AuthValidator.isValidEmail('fatima.khan@gmail.com'), isTrue);
      expect(AuthValidator.isValidEmail('user+clinic@sub.domain.pk'), isTrue);
    });

    test('returns false for invalid email formats', () {
      expect(AuthValidator.isValidEmail(''), isFalse);
      expect(AuthValidator.isValidEmail(null), isFalse);
      expect(AuthValidator.isValidEmail('plainaddress'), isFalse);
      expect(AuthValidator.isValidEmail('missing@domain'), isFalse);
      expect(AuthValidator.isValidEmail('@missinguser.com'), isFalse);
      expect(AuthValidator.isValidEmail('space in@domain.com'), isFalse);
    });
  });

  group('AuthValidator.isValidPhone & normalizePhone', () {
    test('validates and normalizes Pakistani mobile numbers', () {
      expect(AuthValidator.isValidPhone('+923001234567'), isTrue);
      expect(AuthValidator.isValidPhone('03001234567'), isTrue);
      expect(AuthValidator.isValidPhone('923001234567'), isTrue);
      expect(AuthValidator.isValidPhone('0345-9876543'), isTrue);

      expect(AuthValidator.normalizePhone('03001234567'), '+923001234567');
      expect(AuthValidator.normalizePhone('0345-9876543'), '+923459876543');
      expect(AuthValidator.normalizePhone('923211234567'), '+923211234567');
    });

    test('rejects invalid or non-mobile numbers', () {
      expect(AuthValidator.isValidPhone(''), isFalse);
      expect(AuthValidator.isValidPhone(null), isFalse);
      expect(AuthValidator.isValidPhone('02135890000'), isFalse); // Landline
      expect(AuthValidator.isValidPhone('12345'), isFalse); // Too short
      expect(AuthValidator.isValidPhone('0300123456789'), isFalse); // Too long
    });
  });

  group('AuthValidator.isValidCnic & formatCnic', () {
    test('validates formatted and unformatted CNIC numbers', () {
      expect(AuthValidator.isValidCnic('42101-1234567-1'), isTrue);
      expect(AuthValidator.isValidCnic('4210112345671'), isTrue);
      expect(AuthValidator.formatCnic('4210112345671'), '42101-1234567-1');
    });

    test('rejects invalid CNIC numbers', () {
      expect(AuthValidator.isValidCnic(''), isFalse);
      expect(AuthValidator.isValidCnic(null), isFalse);
      expect(AuthValidator.isValidCnic('12345'), isFalse);
      expect(AuthValidator.isValidCnic('42101-123456-1'), isFalse);
    });
  });

  group('AuthValidator.isValidName', () {
    test('validates proper clinical person names', () {
      expect(AuthValidator.isValidName('Fatima'), isTrue);
      expect(AuthValidator.isValidName('Syed Ali-Raza'), isTrue);
      expect(AuthValidator.isValidName("Dr. Sarah O'Connor".replaceAll('.', '')), isTrue);
    });

    test('rejects malicious or invalid names', () {
      expect(AuthValidator.isValidName(''), isFalse);
      expect(AuthValidator.isValidName('A'), isFalse); // Too short
      expect(AuthValidator.isValidName('<script>alert(1)</script>'), isFalse);
      expect(AuthValidator.isValidName('User1234'), isFalse);
    });
  });

  group('AuthValidator.isValidOtp', () {
    test('validates strictly 6 numeric digits', () {
      expect(AuthValidator.isValidOtp('123456'), isTrue);
      expect(AuthValidator.isValidOtp('000000'), isTrue);
      expect(AuthValidator.isValidOtp('999999'), isTrue);
    });

    test('rejects invalid OTP codes', () {
      expect(AuthValidator.isValidOtp('12345'), isFalse);
      expect(AuthValidator.isValidOtp('1234567'), isFalse);
      expect(AuthValidator.isValidOtp('12345a'), isFalse);
      expect(AuthValidator.isValidOtp(''), isFalse);
      expect(AuthValidator.isValidOtp(null), isFalse);
    });
  });

  group('AuthValidator.validatePassword', () {
    test('strong password satisfies all 5 criteria', () {
      final res = AuthValidator.validatePassword('ClinicalPass123!');
      expect(res.hasMinLength, isTrue);
      expect(res.hasUppercase, isTrue);
      expect(res.hasLowercase, isTrue);
      expect(res.hasNumber, isTrue);
      expect(res.hasSpecialChar, isTrue);
      expect(res.isValid, isTrue);
      expect(res.score, 1.0);
      expect(res.strengthLabel, 'Strong');
    });

    test('detects missing criteria in weak passwords', () {
      final res = AuthValidator.validatePassword('weak');
      expect(res.hasMinLength, isFalse);
      expect(res.hasUppercase, isFalse);
      expect(res.hasLowercase, isTrue);
      expect(res.hasNumber, isFalse);
      expect(res.hasSpecialChar, isFalse);
      expect(res.isValid, isFalse);
      expect(res.strengthLabel, 'Weak');
    });
  });

  group('CnicInputFormatter', () {
    test('auto-inserts hyphens as user types 13 digits', () {
      final formatter = CnicInputFormatter();

      const oldVal = TextEditingValue.empty;
      const newVal = TextEditingValue(text: '4210112345671');
      final result = formatter.formatEditUpdate(oldVal, newVal);

      expect(result.text, '42101-1234567-1');
    });
  });
}
