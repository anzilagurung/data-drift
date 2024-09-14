import 'package:data_drift/features/auth/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loginNotifier = ref.watch(loginNotifierProvider.notifier);
    final loginState = ref.watch(loginNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              onChanged: (value) => loginNotifier.updateEmail(value),
              decoration: InputDecoration(labelText: 'Email'),
            ),
            TextField(
              onChanged: (value) => loginNotifier.updatePassword(value),
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 20),
            if (loginState.isSubmitting)
              CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: () => loginNotifier.login(context),
                child: Text('Login'),
              ),
            if (loginState.showErrorMessages)
              Text(loginState.failure?.message ?? ''),
          ],
        ),
      ),
    );
  }
}
