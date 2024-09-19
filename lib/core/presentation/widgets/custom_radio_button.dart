import 'package:flutter/material.dart';

class CustomRadioButton extends StatelessWidget {
  final String label;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const CustomRadioButton({
    required this.label,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    String? selectedOption;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        ...options.map((option) => RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: selectedOption,
              onChanged: (value) {
                if (value != null) {
                  onChanged(value);
                  selectedOption = value;
                }
              },
            )),
      ],
    );
  }
}
