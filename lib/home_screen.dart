import 'package:data_drift/features/auth/auth_controller.dart';
import 'package:data_drift/features/forms/form_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(body: const FormScreen());
  }

  Widget _buildSignInForm(WidgetRef ref) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Text('Please sign in'),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: emailController,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: passwordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
        ),
        ElevatedButton(
          onPressed: () {
            ref.read(authControllerProvider.notifier).signIn(
                  emailController.text,
                  passwordController.text,
                );
          },
          child: const Text('Sign In'),
        ),
      ],
    );
  }

  Widget _buildUserDashboard(User user, WidgetRef ref) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text('Welcome, ${user.email}'),
        ElevatedButton(
          onPressed: () {
            ref.read(authControllerProvider.notifier).signOut();
          },
          child: const Text('Sign Out'),
        ),
      ],
    );
  }
}
