import 'package:data_drift/features/auth/auth_failure.dart';
import 'package:data_drift/features/records/records_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'auth_notifier.dart';

part 'login_notifier.freezed.dart';

@freezed
class LoginState with _$LoginState {
  const factory LoginState(
      {required String email,
      required String password,
      required bool isSubmitting,
      required bool showErrorMessages,
      AuthFailure? failure}) = _LoginState;

  factory LoginState.initial() => const LoginState(
      email: '', password: '', isSubmitting: false, showErrorMessages: false);
}

class LoginNotifier extends StateNotifier<LoginState> {
  final AuthNotifier _authNotifier;

  LoginNotifier(this._authNotifier) : super(LoginState.initial());

  void updateEmail(String email) {
    state = state.copyWith(email: email, failure: null);
  }

  void updatePassword(String password) {
    state = state.copyWith(password: password, failure: null);
  }

  Future<void> login(BuildContext context) async {
    state = state.copyWith(isSubmitting: true);
    final user = await _authNotifier.signIn(state.email, state.password);

    if (user != null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
        return RecordsScreen();
      }));

      resetState();
      // Navigator.pushReplacementNamed(context, '/home');
    } else {
      state = state.copyWith(
          isSubmitting: false,
          showErrorMessages: true,
          failure: _authNotifier.state.failure);
    }
  }

  void resetState() {
    state = LoginState.initial();
  }
}
