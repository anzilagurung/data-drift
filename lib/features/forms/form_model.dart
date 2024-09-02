import 'package:hive/hive.dart';

part 'form_model.g.dart';

@HiveType(typeId: 0)
class FormModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String department;
  @HiveField(2)
  final String field1;
  @HiveField(3)
  final String field2;
  @HiveField(4)
  final DateTime timestamp;
  @HiveField(5)
  bool synced;

  FormModel({
    required this.id,
    required this.department,
    required this.field1,
    required this.field2,
    required this.timestamp,
    this.synced = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'department': department,
      'field1': field1,
      'field2': field2,
      'timestamp': timestamp.toIso8601String(),
      'synced': synced,
    };
  }

  factory FormModel.fromJson(Map<String, dynamic> json) {
    return FormModel(
      id: json['id'],
      department: json['department'],
      field1: json['field1'],
      field2: json['field2'],
      timestamp: DateTime.parse(json['timestamp']),
      synced: json['synced'],
    );
  }
}
