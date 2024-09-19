class UserModel {
  final String email;
  final String fullName;
  final String address;
  final String mobileNumber;
  final List<String> department;
  final String role;

  UserModel({
    required this.email,
    required this.fullName,
    required this.address,
    required this.mobileNumber,
    required this.department,
    required this.role,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String email) {
    return UserModel(
      email: email,
      fullName: data['full_name'] ?? '',
      address: data['address'] ?? '',
      mobileNumber: data['mobile_number'] ?? '',
      department: List<String>.from(data['department'] ?? []),
      role: data['role'] ?? '',
    );
  }
}
