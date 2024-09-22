import 'package:auto_route/auto_route.dart';
import 'package:data_drift/features/auth/providers.dart';
import 'package:data_drift/features/forms/department_form_screen.dart';
import 'package:data_drift/features/profile/profile_screen.dart';
import 'package:data_drift/features/profile/providers.dart';
import 'package:data_drift/features/records/submissions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context); 
  }

  @override
  Widget build(BuildContext context) {
    final authNotifier = ref.watch(authNotifierProvider.notifier);
    final profileState = ref.watch(profileNotifierProvider);
    final departmentIds = profileState.user?.department ?? [];

    final List<Widget> _screens = <Widget>[
      ProfileScreen(),
      DepartmentFormsScreen(departmentIds: departmentIds),
      SubmissionsScreen(departmentIds: departmentIds),
    ];

    final List<String> _appBarTitles = <String>[
      'Profile',
      'Department Forms',
      'Submissions',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitles[_selectedIndex]),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  "Logged in:\n${profileState.user?.email ?? ""}",
                  
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text('Profile'),
              onTap: () => _onItemTapped(0), 
            ),
            ListTile(
              leading: Icon(Icons.business),
              title: Text('Department Forms'),
              onTap: () => _onItemTapped(1), 
            ),
            ListTile(
              leading: Icon(Icons.assignment),
              title: Text('Submissions'),
              onTap: () => _onItemTapped(2), 
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Log Out"),
                    content: const Text("Do you want to log out?"),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                        },
                        child: Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(14),
                          child: const Text("Cancel"),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          authNotifier.signOutAndNavigate(context);
                        },
                        child: Container(
                          color: Colors.blue,
                          padding: const EdgeInsets.all(14),
                          child: const Text(
                            "Logout",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: _screens[_selectedIndex],
    );
  }
}