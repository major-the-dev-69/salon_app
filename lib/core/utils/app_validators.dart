abstract class AppValidators {
  static String? requiredField(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null
          ? '$fieldName is required'
          : 'This field is required';
    }
    return null;
  }

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter phone number';
    if (!RegExp(r'^[0-9]{10}$').hasMatch(v)) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  static String? otp(String? value, {int length = 4}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter OTP';
    if (v.length != length || !RegExp(r'^[0-9]+$').hasMatch(v)) {
      return 'Enter a valid $length-digit OTP';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v)) {
      return 'Enter a valid email';
    }
    return null;
  }
}
