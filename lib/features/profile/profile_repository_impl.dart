import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_drift/features/auth/user_model.dart';
import 'package:data_drift/features/profile/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final FirebaseFirestore _firestore;

  ProfileRepositoryImpl(this._firestore);

  @override
  Future<UserModel> getUserProfile(String email) async {
    final userDoc = await _firestore.collection('users').doc(email).get();
    final userData = userDoc.data();

    if (userData != null) {
      return UserModel.fromFirestore(userData, email);
    } else {
      throw Exception("User not found");
    }
  }

  @override
  Future<List<String>> getDepartmentNames(List<String> departmentIds) async {
    List<String> deptNames = [];
    for (String deptId in departmentIds) {
      final deptDoc =
          await _firestore.collection('department').doc(deptId).get();
      if (deptDoc.exists) {
        deptNames.add(deptDoc['department_name']);
      } else {
        deptNames.add("Unknown Department");
      }
    }
    return deptNames;
  }
}
