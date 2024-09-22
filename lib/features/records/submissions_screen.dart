import 'package:data_drift/core/utils/date_formatter_utils.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SubmissionsScreen extends StatefulWidget {
  final List<String> departmentIds;

  const SubmissionsScreen({required this.departmentIds});

  @override
  _SubmissionsScreenState createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen> {
  Map<String, Map<String, List<Map<String, dynamic>>>> submissionsByDepartment =
      {};

  @override
  void initState() {
    super.initState();
    loadDepartmentFormsAndSubmissions();
  }

  Future<void> loadDepartmentFormsAndSubmissions() async {
    for (String deptId in widget.departmentIds) {
      DocumentSnapshot deptDoc = await FirebaseFirestore.instance
          .collection('department')
          .doc(deptId)
          .get();

      if (deptDoc.exists) {
        String deptName = deptDoc['department_name'];
        List<dynamic> forms = deptDoc['department_form'] ?? [];
        Map<String, List<Map<String, dynamic>>> departmentSubmissions = {};

        for (var form in forms) {
          String formTitle = form['title'];
          String formUid = form['uid'];
          String instructions = form['instructions'] ?? '';

          QuerySnapshot submissionsSnapshot = await FirebaseFirestore.instance
              .collection('submissions')
              .doc(formUid)
              .collection('records')
              .get();

          List<Map<String, dynamic>> formSubmissions = [];

          for (var submissionDoc in submissionsSnapshot.docs) {
            Map<String, dynamic> submissionData =
                submissionDoc.data() as Map<String, dynamic>;
            Map<String, dynamic> formData = submissionData['form_data'] ?? {};
            Timestamp timestamp =
                submissionData['timestamp'] ?? Timestamp.now();

            formSubmissions.add({
              'formTitle': formTitle,
              'instructions': instructions,
              'formData': formData,
              'timestamp': timestamp,
            });
          }

          if (formSubmissions.isNotEmpty) {
            departmentSubmissions[formTitle] = formSubmissions;
          }
        }

        if (departmentSubmissions.isNotEmpty) {
          setState(() {
            submissionsByDepartment[deptName] = departmentSubmissions;
          });
        }
      }
    }
  }

  Widget buildSubmissionTable(String formTitle, String instructions,
      List<Map<String, dynamic>> submissions) {
    if (submissions.isEmpty) return SizedBox.shrink();

    List<String> formFields =
        (submissions[0]['formData'] as Map<String, dynamic>).keys.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formTitle,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        if (instructions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 5.0, bottom: 10.0),
            child: Text(
              'Instructions:\n$instructions',
              style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(
                label: Text(
                  'S.N.',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              ...formFields.map((field) => DataColumn(
                    label: Text(
                      field,
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  )),
              DataColumn(
                label: Text(
                  'Timestamp',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
            rows: List<DataRow>.generate(submissions.length, (index) {
              Map<String, dynamic> formData = submissions[index]['formData'];
              Timestamp submissionTimestamp = submissions[index]['timestamp'];

              return DataRow(
                cells: [
                  DataCell(Text((index + 1).toString(),
                      style: TextStyle(fontSize: 18))),
                  ...formFields.map((field) {
                    var value = formData[field];
                    if (value is Timestamp) {
                      return DataCell(Text(
                          DateFormatterUtils.formatDateFromTimestamp(value),
                          style: TextStyle(fontSize: 18)));
                    }

                    return DataCell(
                      Text(value?.toString() ?? '',
                          style: TextStyle(fontSize: 18)),
                    );
                  }).toList(),
                  DataCell(Text(
                      DateFormatterUtils.formatTimestamp(submissionTimestamp),
                      style: TextStyle(fontSize: 18))),
                ],
              );
            }),
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: submissionsByDepartment.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: ListView(
                children: submissionsByDepartment.entries.map((deptEntry) {
                  String deptName = deptEntry.key;
                  Map<String, List<Map<String, dynamic>>> forms =
                      deptEntry.value;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            deptName,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 20),
                          Column(
                            children: forms.entries.map((formEntry) {
                              String formTitle = formEntry.key;
                              String instructions =
                                  formEntry.value[0]['instructions'];
                              List<Map<String, dynamic>> submissions =
                                  formEntry.value;

                              return buildSubmissionTable(
                                  formTitle, instructions, submissions);
                            }).toList(),
                          ),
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
