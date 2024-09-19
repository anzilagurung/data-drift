import 'package:data_drift/features/forms/form_model.dart';
import 'package:data_drift/features/forms/form_submission.dart';
import 'package:data_drift/my_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:data_drift/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Hive.initFlutter();
  Hive.registerAdapter(FormSubmissionAdapter());
  await Hive.openBox<FormModel>('formsBox');
  runApp(const ProviderScope(child: MyApp()));
}
