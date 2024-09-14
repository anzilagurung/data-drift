import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_drift/features/forms/form_model.dart';
import 'package:data_drift/features/forms/form_repository.dart';

class FormRepositoryImpl implements FormRepository {
  final FirebaseFirestore _firestore;

  FormRepositoryImpl(this._firestore);

  @override
  Future<void> submitForm(FormModel form) async {
    await _firestore.collection('records').doc(form.id).set(form.toJson());
  }

  @override
  Stream<List<FormModel>> getForms() {
    return _firestore
        .collection('records')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => FormModel.fromJson(doc.data()))
          .toList();
    });
  }
}
