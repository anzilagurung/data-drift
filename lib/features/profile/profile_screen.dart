import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data_drift/features/forms/department_form_screen.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  final String userEmail;

  ProfileScreen({required this.userEmail});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userData;
  List<String> departmentNames = [];
  List<String> departmentIds = [];

  @override
  void initState() {
    super.initState();
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    DocumentSnapshot userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userEmail)
        .get();

    if (userDoc.exists) {
      setState(() {
        userData = userDoc.data() as Map<String, dynamic>;
      });
      await loadDepartmentNames();
    }
  }

  Future<void> loadDepartmentNames() async {
    departmentIds = List<String>.from(userData?['department'] ?? []);
    List<String> deptNames = [];
    for (String deptId in departmentIds) {
      DocumentSnapshot deptDoc = await FirebaseFirestore.instance
          .collection('department')
          .doc(deptId)
          .get();

      if (deptDoc.exists) {
        String deptName = deptDoc['department_name'];
        deptNames.add(deptName);
      }
    }

    setState(() {
      departmentNames = deptNames;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
      ),
      body: userData == null
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Name: ${userData?['full_name'] ?? ''}',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Email: ${userData?['email'] ?? ''}',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Address: ${userData?['address'] ?? ''}',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Mobile: ${userData?['mobile_number'] ?? ''}',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Role: ${userData?['role'] ?? ''}',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        'Departments:',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => DepartmentFormsScreen(
                                        departmentIds: departmentIds,
                                      )),
                            );
                          },
                          child: Icon(Icons.forward))
                    ],
                  ),
                  ...departmentNames.map((dept) => Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          dept,
                          style: TextStyle(fontSize: 16),
                        ),
                      )),
                ],
              ),
            ),
    );
  }
}
