import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dynamic_form_screen.dart';

class DepartmentFormsScreen extends StatefulWidget {
  final List<String> departmentIds;

  DepartmentFormsScreen({required this.departmentIds});

  @override
  _DepartmentFormsScreenState createState() => _DepartmentFormsScreenState();
}

class _DepartmentFormsScreenState extends State<DepartmentFormsScreen> {
  Map<String, dynamic>? departmentData;
  Map<String, List<Map<String, String>>> departmentForms = {};

  @override
  void initState() {
    super.initState();
    loadDepartmentForms();
  }

  Future<void> loadDepartmentForms() async {
    for (String deptId in widget.departmentIds) {
      DocumentSnapshot deptDoc = await FirebaseFirestore.instance
          .collection('department')
          .doc(deptId)
          .get();

      if (deptDoc.exists) {
        String deptName = deptDoc['department_name'];
        List<dynamic> forms = deptDoc['department_form'] ?? [];

        List<Map<String, String>> formDetails = forms.map((form) {
          return {
            'title': form['title'] as String,
            'uid': form['uid'] as String,
          };
        }).toList();

        setState(() {
          departmentForms[deptName] = formDetails;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: departmentForms.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: ListView(
                children: departmentForms.entries.map((entry) {
                  String deptName = entry.key;
                  List<Map<String, String>> forms = entry.value;

                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            deptName,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10),
                          ...forms.map((form) {
                            String formTitle = form['title']!;
                            String formUid = form['uid']!;

                            return Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DynamicFormScreen(formUid: formUid),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      '• ',
                                      style: TextStyle(fontSize: 30),
                                    ),
                                    Expanded(
                                      child: Text(
                                        formTitle,
                                        style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.blue,
                                            decoration:
                                                TextDecoration.underline),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }
}
