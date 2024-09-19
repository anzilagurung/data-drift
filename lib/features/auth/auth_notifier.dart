import 'package:data_drift/core/presentation/widgets/app_snackbar.dart';
import 'package:data_drift/features/auth/auth_failure.dart';
import 'package:data_drift/features/auth/auth_repository.dart';
import 'package:data_drift/features/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_model.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final AuthFailure? failure;

  AuthState({
    this.user,
    this.isLoading = false,
    this.failure,
  });

  factory AuthState.initial() => AuthState();
  factory AuthState.loading() => AuthState(isLoading: true);
  factory AuthState.success(UserModel user) => AuthState(user: user);
  factory AuthState.failure(AuthFailure failure) => AuthState(failure: failure);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository) : super(AuthState.initial());

  Future<UserModel?> signIn(String email, String password) async {
    state = AuthState.loading();
    final failureOrSuccess = await _authRepository.signInWithEmailAndPassword(
        email: email, password: password);

    return await failureOrSuccess.fold(
      (failure) {
        state = AuthState.failure(failure);
        print('Auth Failure: ${failure.message}');
        return null;
      },
      (_) async {
        final userOrFailure = await _authRepository.getUserByEmail(email);
        return userOrFailure.fold(
          (failure) {
            state = AuthState.failure(failure);
            print('User retrieval failure: ${failure.message}');
            return null;
          },
          (user) {
            state = AuthState.success(user);

            print('User successfully signed in: $user');
            return user;
          },
        );
      },
    );
  }

  Future<void> signOutAndNavigate(BuildContext context) async {
    await signOut();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
      return LoginScreen();
    }));
    AppSnackbar.showSuccess(
        context: context, message: "Logged out successfully!");
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    state = AuthState.initial();
  }
}
