/// Input validation utility class for user authentication forms.
/// Enforces RFC 5322 email syntax and alphanumeric password criteria.
class Validator {
  Validator._();

  /// RFC 5322 compliant email regex pattern.
  /// Validates standard email addresses including subdomain structures.
  static final RegExp _rfc5322EmailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)+$",
  );

  /// Validates if an email adheres to RFC 5322 standard.
  static bool isValidEmail(String? email) {
    if (email == null) return false;
    final trimmed = email.trim();
    if (trimmed.isEmpty) return false;
    return _rfc5322EmailRegex.hasMatch(trimmed);
  }

  /// Validates if a password meets the minimum criteria:
  /// - At least 6 characters in length
  /// - Contains at least one letter (A-Z or a-z)
  /// - Contains at least one number (0-9)
  static bool isValidPassword(String? password) {
    if (password == null || password.length < 6) return false;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);
    return hasLetter && hasDigit;
  }

  /// Validates if a name meets minimum length requirement (3 characters).
  static bool isValidName(String? name) {
    if (name == null) return false;
    return name.trim().length >= 3;
  }

  /// Validates if confirmation password matches the primary password.
  static bool isPasswordMatch(String? password, String? confirmPassword) {
    if (password == null || confirmPassword == null) return false;
    return password == confirmPassword;
  }

  /// Form field validator for user's full name.
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap tidak boleh kosong';
    }
    if (value.trim().length < 3) {
      return 'Nama lengkap minimal 3 karakter';
    }
    return null;
  }

  /// Form field validator for email address.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!isValidEmail(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Form field validator for password.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi tidak boleh kosong';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) {
      return 'Kata sandi harus mengandung kombinasi huruf dan angka';
    }
    return null;
  }

  /// Form field validator for password confirmation.
  static String? validateConfirmPassword(String? password, String? confirmPassword) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Konfirmasi kata sandi tidak boleh kosong';
    }
    if (password != confirmPassword) {
      return 'Konfirmasi kata sandi tidak cocok';
    }
    return null;
  }
}
