class AuthFailure {
  final String message;
  AuthFailure(this.message);

  static AuthFailure invalidEmailAndPasswordCombination() =>
      AuthFailure('Invalid email or password');
  static AuthFailure serverError() => AuthFailure('Server error');
}
