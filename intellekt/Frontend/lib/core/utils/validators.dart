/// Form validators mirroring the backend's Pydantic rules:
///   RegisterRequest.full_name: 2-100 chars
///   RegisterRequest.email:     EmailStr
///   RegisterRequest.password:  8-128 chars
abstract final class Validators {
  static final RegExp _email =
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your full name';
    if (text.length < 2) return 'Name must be at least 2 characters';
    if (text.length > 100) return 'Name must be at most 100 characters';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email';
    if (!_email.hasMatch(text)) return 'Please enter a valid email address';
    return null;
  }

  /// Login only checks presence; the server decides correctness.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password';
    return null;
  }

  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please choose a password';
    if (text.length < 8) return 'Password must be at least 8 characters';
    if (text.length > 128) return 'Password must be at most 128 characters';
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) return 'Please confirm your password';
      if (value != original()) return 'Passwords do not match';
      return null;
    };
  }
}
