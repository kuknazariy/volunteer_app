/// Помилка автентифікації з зрозумілим для користувача повідомленням.
class AuthException implements Exception {
  final String code;
  final String message;
  const AuthException(this.code, this.message);

  bool get requiresRecentLogin => code == 'requires-recent-login';

  factory AuthException.fromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return AuthException(code, 'The email address is not valid.');
      case 'user-disabled':
        return AuthException(code, 'This account has been disabled.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return AuthException(code, 'Could not sign in. Check your email and password.');
      case 'email-already-in-use':
        return AuthException(code, 'An account with this email already exists.');
      case 'weak-password':
        return AuthException(code, 'The password is too weak. Use at least 8 characters.');
      case 'too-many-requests':
        return AuthException(code, 'Too many attempts. Please try again later.');
      case 'network-request-failed':
        return AuthException(code, 'Network error. Check your internet connection.');
      case 'operation-not-allowed':
        return AuthException(code, 'Email/password sign-in is not enabled for this project.');
      case 'requires-recent-login':
        return AuthException(code, 'For security, please confirm your current password.');
      case 'no-user':
        return AuthException(code, 'You are not signed in.');
      default:
        return AuthException(code, 'Something went wrong. Please try again.');
    }
  }

  @override
  String toString() => message;
}
