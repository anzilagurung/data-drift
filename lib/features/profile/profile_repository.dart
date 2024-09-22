import 'package:dartz/dartz.dart';
import 'package:data_drift/features/auth/user_model.dart';

abstract class ProfileRepository {
  Future<UserModel> getUserProfile(String email);
  Future<List<String>> getDepartmentNames(List<String> departmentIds);
}
