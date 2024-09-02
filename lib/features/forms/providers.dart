import 'package:data_drift/features/forms/form_model.dart';
import 'package:data_drift/features/forms/form_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:data_drift/features/forms/form_repository_impl.dart';

// Provider for the Firestore instance
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// Provider for the FormRepository
final formRepositoryProvider = Provider<FormRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return FormRepositoryImpl(firestore); // Use the concrete implementation
});

// Provider for submitting form
final submitFormProvider =
    FutureProvider.family<void, FormModel>((ref, form) async {
  final formRepository = ref.watch(formRepositoryProvider);
  await formRepository.submitForm(form);
});

// Stream provider for fetching forms
final formsStreamProvider = StreamProvider<List<FormModel>>((ref) {
  final formRepository = ref.watch(formRepositoryProvider);
  return formRepository.getForms();
});
