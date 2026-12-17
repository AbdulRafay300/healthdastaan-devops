import 'package:flutter/services.dart';

/// Groups local numbers as 03XX-XXXXXXX and preserves international input.
class PakistaniPhoneInputFormatter extends TextInputFormatter {
  const PakistaniPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    final international = newValue.text.startsWith('+');
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final maxLength = international ? 12 : 11;
    if (digits.length > maxLength) return oldValue;
    final text = international
        ? '+$digits'
        : digits.length > 4
        ? '${digits.substring(0, 4)}-${digits.substring(4)}'
        : digits;
    if (text == newValue.text) return newValue;
    final offset = newValue.selection.extentOffset;
    if (offset < 0) {
      return newValue.copyWith(text: text, composing: TextRange.empty);
    }
    final digitsBeforeCursor = newValue.text
        .substring(0, offset)
        .replaceAll(RegExp(r'\D'), '')
        .length;
    final extra = international || (!international && digitsBeforeCursor > 4)
        ? 1
        : 0;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: (digitsBeforeCursor + extra).clamp(0, text.length),
      ),
    );
  }
}
