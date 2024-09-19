import 'package:data_drift/core/presentation/resources/colors.dart';
import 'package:data_drift/features/auth/providers.dart';
import 'package:data_drift/features/forms/department_form_screen.dart';
import 'package:data_drift/features/forms/dynamic_form_screen.dart';
import 'package:data_drift/features/forms/form_screen.dart';
import 'package:data_drift/features/forms/providers.dart';
import 'package:data_drift/features/profile/profile_screen.dart';
import 'package:data_drift/features/records/submissions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecordsScreen extends ConsumerStatefulWidget {
  const RecordsScreen({super.key});

  @override
  _RecordsScreenState createState() => _RecordsScreenState();
}

class _RecordsScreenState extends ConsumerState<RecordsScreen> {
  int _currentIndex = 0; // Track the current page index
  final PageController _pageController =
      PageController(); // Create a PageController

  @override
  void dispose() {
    _pageController
        .dispose(); // Dispose the controller when the widget is removed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formsAsyncValue = ref.watch(formsStreamProvider);
    final authNotifier = ref.watch(authNotifierProvider.notifier);
    final email = authNotifier.state.user?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Records Screen'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue, // Change to your primary color
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.list),
              title: Text('Records'),
              onTap: () {
                setState(() {
                  _currentIndex = 0; // Set index for Records
                });
                _pageController.jumpToPage(0); // Jump to Records page
                Navigator.pop(context); // Close the drawer
              },
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text('Profile'),
              onTap: () {
                setState(() {
                  _currentIndex = 1; // Set index for Profile
                });
                _pageController.jumpToPage(1); // Jump to Profile page
                Navigator.pop(context); // Close the drawer
              },
            ),
            ListTile(
              leading: Icon(Icons.list),
              title: Text('Submissions'),
              onTap: () {
                setState(() {
                  _currentIndex = 2; // Set index for Records
                });
                _pageController.jumpToPage(2); // Jump to Records page
                Navigator.pop(context); // Close the drawer
              },
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: () {
                authNotifier.signOutAndNavigate(context);
              },
            ),
          ],
        ),
      ),
      body: PageView(
        physics:
            NeverScrollableScrollPhysics(), // Disable swipe to change pages
        controller: _pageController,
        children: [
          // Your Records screen content
          formsAsyncValue.when(
            data: (forms) {
              if (forms.isEmpty) {
                return const Center(child: Text('No forms submitted yet.'));
              }

              return ListView.builder(
                itemCount: forms.length,
                itemBuilder: (context, index) {
                  final form = forms[index];
                  return ListTile(
                    title: Text('Department: ${form.department}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Field 1: ${form.field1}'),
                        Text('Field 2: ${form.field2}'),
                        Text('Timestamp: ${form.timestamp}'),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),

          ProfileScreen(userEmail: email),
          SubmissionsScreen(departmentIds: ["5xhnQjzKPtkJw3aPWa74"]),
        ],
      ),
    );
  }
}
