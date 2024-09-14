import 'package:data_drift/features/auth/auth_notifier.dart';
import 'package:data_drift/features/auth/auth_repository.dart';
import 'package:data_drift/features/auth/auth_repository_impl.dart';
import 'package:data_drift/features/auth/login_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Auth Repository Provider
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  ),
);

// Auth Notifier Provider
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) {
    final authRepository = ref.read(authRepositoryProvider);
    return AuthNotifier(authRepository);
  },
);

// Login Notifier Provider
final loginNotifierProvider = StateNotifierProvider<LoginNotifier, LoginState>(
  (ref) {
    final authNotifier = ref.read(authNotifierProvider.notifier);
    return LoginNotifier(authNotifier);
  },
);
