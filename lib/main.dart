import 'package:data_drift/my_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:data_drift/firebase_options.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
