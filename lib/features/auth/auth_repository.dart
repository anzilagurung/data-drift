import 'package:dartz/dartz.dart';
import 'package:data_drift/features/auth/auth_failure.dart';
import 'package:data_drift/features/auth/user_model.dart';

abstract class AuthRepository {
  Future<Either<AuthFailure, Unit>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<Either<AuthFailure, UserModel>> getUserByEmail(String email);
}
