import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final bool isLongText;
  final ValueChanged<String> onChanged;

  const CustomTextField({
    required this.label,
    this.isLongText = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      maxLines: isLongText ? 4 : 1,
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
    );
  }
}
