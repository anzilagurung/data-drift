import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_drift/features/forms/form_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_drift/features/forms/form_model.dart';
import 'package:data_drift/features/forms/form_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

class FormNotifier extends StateNotifier<List<FormModel>> {
  final FormRepository _repository;
  final Box<FormModel> _formBox = Hive.box<FormModel>('form_data');

  FormNotifier(this._repository) : super([]);

  Future<void> submitForm(Map<String, dynamic> data, String department) async {
    final formData = FormModel(
      id: const Uuid().v4(),
      department: department,
      timestamp: DateTime.now(),
      field2: '',
      field1: '',
    );

    await _saveFormLocally(formData);
    await _syncWithFirestore();
    _fetchForms(); // Refresh the state after submission
  }

  Future<void> _saveFormLocally(FormModel formData) async {
    await _formBox.put(formData.id, formData);
  }

  Future<void> _syncWithFirestore() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      final unsyncedForms =
          _formBox.values.where((form) => !form.synced).toList();
      for (final form in unsyncedForms) {
        try {
          await _repository.submitForm(form);
          form.synced = true;
          await form.save();
        } catch (e) {
          print('Failed to sync form: $e');
        }
      }
    }
  }

  Future<void> _fetchForms() async {
    final forms = await _repository.getForms().first;
    state = forms;
  }

  final formNotifierProvider =
      StateNotifierProvider<FormNotifier, List<FormModel>>((ref) {
    final firestore = FirebaseFirestore.instance;
    final repository = FormRepositoryImpl(firestore);
    return FormNotifier(repository);
  });
}
