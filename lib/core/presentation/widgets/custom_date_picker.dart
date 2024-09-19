import 'package:flutter/material.dart';

class CustomDatePicker extends StatelessWidget {
  final String label;
  final ValueChanged<DateTime> onDateSelected;

  const CustomDatePicker({required this.label, required this.onDateSelected});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        DateTime? selectedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (selectedDate != null) {
          onDateSelected(selectedDate);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text('Select Date'),
      ),
    );
  }
}
