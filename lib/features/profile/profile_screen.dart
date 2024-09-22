import 'package:data_drift/features/auth/providers.dart';
import 'package:data_drift/features/profile/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authNotifier = ref.read(authNotifierProvider.notifier);
      final email = authNotifier.state.user?.email ?? '';

      ref.read(profileNotifierProvider.notifier).loadUserProfile(email);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileNotifierProvider);
    const textStyle = TextStyle(fontSize: 18);
    const titleTextStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);

    return Scaffold(
      // appBar: AppBar(
      //   title: Text('Profile'),
      // ),
      body: profileState.isLoading
          ? Center(child: CircularProgressIndicator())
          : profileState.errorMessage != null
              ? Center(
                  child: Text(
                      profileState.errorMessage ?? 'Error loading profile'))
              : profileState.user == null
                  ? Center(child: Text('No profile data found'))
                  : Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DetailRow(
                                label: "Name",
                                value: profileState.user?.fullName ?? ''),
                            SizedBox(height: 5),
                            DetailRow(
                                label: "Email",
                                value: profileState.user?.email ?? ''),
                            SizedBox(height: 5),
                            DetailRow(
                                label: "Address",
                                value: profileState.user?.address ?? ''),
                            SizedBox(height: 5),
                            DetailRow(
                                label: "Mobile No.",
                                value: profileState.user?.mobileNumber ?? ''),
                            SizedBox(height: 5),
                            DetailRow(
                                label: "Role",
                                value: profileState.user?.role ?? ''),
                            SizedBox(height: 20),
                            Divider(),
                            SizedBox(height: 20),
                            Text(
                              'Departments',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            profileState.departmentNames.isEmpty
                                ? Text('No departments available')
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: profileState.departmentNames
                                        .map((dept) => Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 5),
                                              child: Row(
                                                children: [
                                                  Text("•",
                                                      style: TextStyle(
                                                          fontSize: 30)),
                                                  SizedBox(
                                                    width: 8,
                                                  ),
                                                  Text(
                                                    dept,
                                                    style: textStyle,
                                                  ),
                                                ],
                                              ),
                                            ))
                                        .toList(),
                                  ),
                          ],
                        ),
                      ),
                    ),
    );
  }
}

class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(fontSize: 18);
    const titleTextStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: titleTextStyle),
        Text(value, style: textStyle)
      ],
    );
  }
}
