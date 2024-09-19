import 'package:data_drift/core/presentation/widgets/custom_form_field.dart';
import 'package:flutter/material.dart';

class DynamicFormField extends StatefulWidget {
  final Map<String, dynamic> field;
  final Function(String, dynamic) onChanged;

  const DynamicFormField({required this.field, required this.onChanged});

  @override
  _DynamicFormFieldState createState() => _DynamicFormFieldState();
}

class _DynamicFormFieldState extends State<DynamicFormField> {
  String? selectedRadioOption;
  DateTime? selectedDate;

  @override
  Widget build(BuildContext context) {
    switch (widget.field['type']) {
      case 'text':
        return CustomTextField(
          label: widget.field['label'],
          onChanged: (value) => widget.onChanged(widget.field['label'], value),
        );
      case 'long_text':
        return CustomTextField(
          label: widget.field['label'],
          isLongText: true,
          onChanged: (value) => widget.onChanged(widget.field['label'], value),
        );
      case 'date':
        return _buildDatePicker(widget.field['label']);
      case 'radio_option':
        return _buildRadioButton(
            widget.field['label'], List<String>.from(widget.field['options']));
      default:
        return Container();
    }
  }

  Widget _buildDatePicker(String label) {
    return GestureDetector(
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (pickedDate != null) {
          setState(() {
            selectedDate = pickedDate;
          });
          widget.onChanged(
              label, selectedDate); // Pass the selected date to parent
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          selectedDate != null
              ? "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"
              : 'Select Date',
        ),
      ),
    );
  }

  Widget _buildRadioButton(String label, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        ...options.map((option) => RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: selectedRadioOption,
              onChanged: (value) {
                setState(() {
                  selectedRadioOption = value;
                });
                widget.onChanged(label,
                    selectedRadioOption); // Pass the selected option to parent
              },
            )),
      ],
    );
  }
}
