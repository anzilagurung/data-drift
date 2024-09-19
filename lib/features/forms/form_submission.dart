import 'package:hive/hive.dart';

part 'form_submission.g.dart';

@HiveType(typeId: 0)
class FormSubmission {
  @HiveField(0)
  final String formName;

  @HiveField(1)
  final String formUid;

  @HiveField(2)
  final Map<String, dynamic> formData;

  @HiveField(3)
  final DateTime timestamp;

  FormSubmission({
    required this.formName,
    required this.formUid,
    required this.formData,
    required this.timestamp,
  });
}
