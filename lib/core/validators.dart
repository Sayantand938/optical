import 'config.dart';

final _phone = RegExp('^\\d{${FormatConfig.phoneDigits}}\$');
const _phoneError = 'Enter ${FormatConfig.phoneDigits} digits';

String? requiredText(String? v, [String label = 'This field']) =>
    (v == null || v.trim().isEmpty) ? '$label is required' : null;

/// Phone numbers are stored as plain digits: exactly [FormatConfig.phoneDigits].
String? phoneRequired(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return 'Phone is required';
  return _phone.hasMatch(s) ? null : _phoneError;
}

String? phoneOptional(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return null;
  return _phone.hasMatch(s) ? null : _phoneError;
}

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? emailOptional(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return null;
  return _email.hasMatch(s) ? null : 'Enter a valid email address';
}

final _gstin = RegExp(r'^[0-9A-Za-z]{15}$');

/// India's GST number: 15 letters and digits.
String? gstinOptional(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return null;
  return _gstin.hasMatch(s) ? null : 'A GSTIN has 15 letters and digits';
}

String? passwordValidator(String? v) =>
    (v == null || v.length < SecurityConfig.minPasswordLength)
    ? 'At least ${SecurityConfig.minPasswordLength} characters'
    : null;
