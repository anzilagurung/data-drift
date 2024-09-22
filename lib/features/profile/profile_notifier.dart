import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_drift/features/profile/profile_repository.dart';
import 'package:data_drift/features/auth/user_model.dart';

class ProfileState {
  final UserModel? user;
  final List<String> departmentNames;
  final bool isLoading;
  final String? errorMessage;

  ProfileState({
    this.user,
    this.departmentNames = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ProfileState copyWith({
    UserModel? user,
    List<String>? departmentNames,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ProfileState(
      user: user ?? this.user,
      departmentNames: departmentNames ?? this.departmentNames,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final ProfileRepository _profileRepository;

  ProfileNotifier(this._profileRepository) : super(ProfileState());

  Future<void> loadUserProfile(String email) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _profileRepository.getUserProfile(email);
      state = state.copyWith(user: user, isLoading: false);
      await loadDepartmentNames();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
    }
  }

  Future<void> loadDepartmentNames() async {
    if (state.user == null) return;
    try {
      final departmentNames =
          await _profileRepository.getDepartmentNames(state.user!.department);
      state = state.copyWith(departmentNames: departmentNames);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}