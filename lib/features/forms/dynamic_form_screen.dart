import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_drift/features/auth/providers.dart';
import 'package:data_drift/features/forms/form_submission.dart';
import 'package:flutter/material.dart';
import 'package:data_drift/core/presentation/widgets/dynamic_form_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class DynamicFormScreen extends ConsumerStatefulWidget {
  final String formUid;
  const DynamicFormScreen({
    Key? key,
    required this.formUid,
  }) : super(key: key);

  @override
  _DynamicFormScreenState createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends ConsumerState<DynamicFormScreen>
    with WidgetsBindingObserver {
  String formName = '';
  String departmentName = '';
  List<String> instructions = [];
  List<dynamic> formFields = [];
  Map<String, dynamic> formData = {};
  bool isSyncing = false;
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    loadFormFields();
    WidgetsBinding.instance.addObserver(this);
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      if (result != ConnectivityResult.none) {
        _syncWithFirestore();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncWithFirestore();
    }
  }

  Future<void> _syncWithFirestore() async {
    if (isSyncing) return;
    isSyncing = true;

    print('Syncing started');
    var box = await Hive.openBox<FormSubmission>('submissions');
    var unsyncedForms = box.toMap();

    if (unsyncedForms.isEmpty) {
      print('No unsynced forms found');
      isSyncing = false;
      return;
    }

    for (var entry in unsyncedForms.entries) {
      final form = entry.value;

      try {
        var existingDocs = await FirebaseFirestore.instance
            .collection('submissions')
            .doc(form.formUid)
            .collection('records')
            .where('form_data', isEqualTo: form.formData)
            .get();

        if (existingDocs.docs.isNotEmpty) {
          print('Form already synced: ${form.formUid}');
          continue;
        }

        print('Syncing form: ${form.formUid}');
        await FirebaseFirestore.instance
            .collection('submissions')
            .doc(form.formUid)
            .set({
          'form_name': form.formName,
        }, SetOptions(merge: true));

        await FirebaseFirestore.instance
            .collection('submissions')
            .doc(form.formUid)
            .collection('records')
            .doc(form.timestamp.toIso8601String())
            .set({
          'form_name': form.formName,
          'form_data': form.formData,
          'timestamp': form.timestamp,
        });
        await box.delete(entry.key);
      } catch (e) {
        print('Failed to sync form: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Failed to sync form.'),
          ));
        }
      }
    }

    await box.close();
    isSyncing = false;
  }

  Future<void> loadFormFields() async {
    var data = await fetchFormFields();
    setState(() {
      formName = data['form_name'] ?? '';
      departmentName = data['department_name'] ?? '';
      instructions = List<String>.from(data['instructions'] ?? []);
      formFields = data['fields'] ?? [];
    });
  }

  Future<Map<String, dynamic>> fetchFormFields() async {
    try {
      DocumentSnapshot documentSnapshot = await FirebaseFirestore.instance
          .collection('forms')
          .doc(widget.formUid)
          .get();

      if (documentSnapshot.exists) {
        return documentSnapshot.data() as Map<String, dynamic>;
      } else {
        print('Document does not exist');
      }
    } catch (e) {
      print('Error fetching form fields: $e');
    }
    return {};
  }

  void collectFormData(String key, dynamic value) {
    setState(() {
      formData[key] = value;
    });
  }

  Future<void> submitForm() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {
      await saveFormOffline(formName, widget.formUid, formData);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('No internet. Form saved offline.'),
      ));
    } else {
      try {
        await FirebaseFirestore.instance
            .collection('submissions')
            .doc(widget.formUid)
            .set({'form_name': formName}, SetOptions(merge: true));
        await FirebaseFirestore.instance
            .collection('submissions')
            .doc(widget.formUid)
            .collection('records')
            .doc(DateTime.now().toIso8601String())
            .set({
          'form_name': formName,
          'instructions': instructions,
          'form_data': formData,
          'timestamp': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Form submitted successfully!'),
        ));
        setState(() {
          formData.clear();
        });
      } catch (e) {
        print('Error submitting form: $e');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Form submission failed.'),
        ));
      }
    }
  }

  Future<void> saveFormOffline(
      String formName, String formUid, Map<String, dynamic> formData) async {
    var box = await Hive.openBox<FormSubmission>('submissions');
    FormSubmission submission = FormSubmission(
      formName: formName,
      formUid: formUid,
      formData: formData,
      timestamp: DateTime.now(),
    );
    await box.add(submission);
    await box.close();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authNotifier = ref.watch(authNotifierProvider.notifier);
    final email = authNotifier.state.user?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(departmentName)),
      body: formFields.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (formName.isNotEmpty)
                    Text(
                      formName,
                      style: Theme.of(context).textTheme.headline6,
                    ),
                  SizedBox(height: 15),
                  if (instructions.isNotEmpty)
                    ...instructions.map((instruction) => Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: Text(
                            instruction,
                            style: Theme.of(context).textTheme.bodyText1,
                          ),
                        )),
                  SizedBox(height: 15),
                  Expanded(
                    child: ListView.builder(
                      itemCount: formFields.length,
                      itemBuilder: (context, index) {
                        var field = formFields[index];
                        return DynamicFormField(
                          field: field,
                          onChanged: (label, value) {
                            collectFormData(label, value);
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        submitForm();
                      },
                      child: Text('Submit'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
