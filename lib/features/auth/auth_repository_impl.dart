import 'package:dartz/dartz.dart';
import 'package:data_drift/features/auth/auth_failure.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_repository.dart';
import 'user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl(this._firebaseAuth, this._firestore);

  @override
  Future<Either<AuthFailure, Unit>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
          email: email, password: password);
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        return Left(AuthFailure.invalidEmailAndPasswordCombination());
      } else {
        return Left(AuthFailure.serverError());
      }
    } catch (e) {
      return Left(AuthFailure.serverError());
    }
  }

  @override
  Future<void> signOut() async => _firebaseAuth.signOut();

  @override
  Future<Either<AuthFailure, UserModel>> getUserByEmail(String email) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(email).get();
      if (doc.exists) {
        return Right(
            UserModel.fromFirestore(doc.data() as Map<String, dynamic>, email));
      } else {
        return Left(AuthFailure('User not found'));
      }
    } catch (e) {
      return Left(AuthFailure('Error fetching user'));
    }
  }
}
