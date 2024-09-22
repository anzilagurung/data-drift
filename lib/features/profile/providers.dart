import 'package:data_drift/features/profile/profile_repository.dart';
import 'package:data_drift/features/profile/profile_repository_impl.dart';
import 'package:data_drift/features/profile/profile_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(FirebaseFirestore.instance),
);

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>(
  (ref) {
    final profileRepository = ref.read(profileRepositoryProvider);
    return ProfileNotifier(profileRepository);
  },
);
