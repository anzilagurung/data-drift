import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:data_drift/core/presentation/widgets/app_snackbar.dart';
import 'package:data_drift/features/forms/form_model.dart';
import 'package:data_drift/features/records/records_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

class FormScreen extends ConsumerStatefulWidget {
  const FormScreen({super.key});

  @override
  _FormScreenState createState() => _FormScreenState();
}

class _FormScreenState extends ConsumerState<FormScreen>
    with WidgetsBindingObserver {
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController field1Controller = TextEditingController();
  final TextEditingController field2Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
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

  Future<void> _submitForm() async {
    final formId =
        DateTime.now().millisecondsSinceEpoch.toString(); // Unique ID
    final formData = FormModel(
      id: formId,
      department: departmentController.text,
      field1: field1Controller.text,
      field2: field2Controller.text,
      timestamp: DateTime.now(),
    );

    final formBox = Hive.box<FormModel>('formsBox');

    if (await Connectivity().checkConnectivity() == ConnectivityResult.none) {
      await formBox.add(formData);
      AppSnackbar.showSuccess(
          context: context,
          message:
              'Your form is safely saved and will automatically sync once you\'re back online.');
    } else {
      try {
        await FirebaseFirestore.instance
            .collection('forms')
            .doc(formId)
            .set(formData.toJson());

        formData.synced = true;
        await formBox.put(formId, formData);
        AppSnackbar.showSuccess(
            context: context, message: 'Form submitted successfully!');
      } catch (e) {
        AppSnackbar.showError(
            context: context, message: 'Failed to submit form: $e');
      }
    }

    departmentController.clear();
    field1Controller.clear();
    field2Controller.clear();
  }

  Future<void> _syncWithFirestore() async {
    print('Syncing started');
    final formBox = Hive.box<FormModel>('formsBox');
    final unsyncedForms = formBox.values.where((form) => !form.synced).toList();

    if (unsyncedForms.isEmpty) {
      print('No unsynced forms found');
      return;
    }

    bool hasSyncedAtLeastOne = false; // Track if any form was synced

    for (final form in unsyncedForms) {
      try {
        print('Syncing form: ${form.id}');

        // Sync the form with Firestore
        await FirebaseFirestore.instance
            .collection('forms')
            .doc(form.id)
            .set(form.toJson());

        // Update the form object
        form.synced = true;

        // Remove the form from Hive Box
        await formBox.delete(form.id);

        hasSyncedAtLeastOne = true; // Mark that at least one form was synced
        print('Form successfully synced and removed from Hive: ${form.id}');
      } catch (e) {
        print('Failed to sync form ${form.id}: $e');
        AppSnackbar.showError(context: context, message: 'Failed to sync: $e');
      }
    }

    // Show a single success Snackbar message if at least one form was synced
    if (hasSyncedAtLeastOne) {
      AppSnackbar.showSuccess(
          context: context, message: 'Form Synced Successfully');
    }
  }

  // Future<void> _syncWithFirestore() async {
  //   final formBox = Hive.box<FormModel>('formsBox');
  //   final unsyncedForms = formBox.values.where((form) => !form.synced).toList();

  //   for (final form in unsyncedForms) {
  //     try {
  //       await FirebaseFirestore.instance
  //           .collection('forms')
  //           .doc(form.id)
  //           .set(form.toJson());
  //       form.synced = true;
  //       await formBox.put(form.id, form);
  //       AppSnackbar.showSuccess(context: context, message: 'Form Synced');
  //       log(form.id, name: "Form Synced Form ID");
  //     } catch (e) {
  //       AppSnackbar.showError(context: context, message: 'Failed to sync: $e');
  //       log(e.toString(), name: "Form Error");
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Form'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: departmentController,
              decoration: const InputDecoration(labelText: 'Department'),
            ),
            TextField(
              controller: field1Controller,
              decoration: const InputDecoration(labelText: 'Field 1'),
            ),
            TextField(
              controller: field2Controller,
              decoration: const InputDecoration(labelText: 'Field 2'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitForm,
              child: const Text('Submit'),
            ),
            const SizedBox(height: 40),
            InkWell(
              child: const Text("Go to Records"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const RecordsScreen()),
                );
              },
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    departmentController.dispose();
    field1Controller.dispose();
    field2Controller.dispose();
    super.dispose();
  }
}
