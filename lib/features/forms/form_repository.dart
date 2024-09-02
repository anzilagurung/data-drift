import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_drift/features/forms/form_model.dart';

abstract class FormRepository {
  FormRepository(FirebaseFirestore firestore);

  Future<void> submitForm(FormModel form);
  Stream<List<FormModel>> getForms();
}
