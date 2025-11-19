class EmailValidator {
  // Regular expression for email validation
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Validates if the email is in a valid format
  static bool isValid(String email) {
    if (email.isEmpty) return false;
    return _emailRegex.hasMatch(email.trim());
  }

  /// Returns a validation error message if email is invalid, null if valid
  static String? validate(String? email) {
    if (email == null || email.isEmpty) {
      return 'Please enter an email';
    }
    
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      return 'Please enter an email';
    }
    
    if (!isValid(trimmedEmail)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }
}

