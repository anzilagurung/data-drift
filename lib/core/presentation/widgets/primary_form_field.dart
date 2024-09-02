import 'package:data_drift/core/presentation/resources/colors.dart';
import 'package:data_drift/core/presentation/resources/ui_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PrimaryFormField extends HookWidget {
  final String? label;
  final String? hintTxt;
  final Widget? hintIcon;
  final bool? isFilled;
  final bool isRequired;
  final double borderRadius;

  final String? Function(String?)? validator;
  final Function(String value)? onChanged;
  final Function(String) onSaved;
  final Widget? prefixIcon;
  final double? labelHeight;
  final bool? isPassword;
  final TextInputType? keyboardType;

  final int maxLines;
  final int? minLines;
  final FocusNode? focusNode;

  final String? initialValue;
  final Color textColor;
  final Color? focusedBorderColor;
  final bool readOnly;
  final TextEditingController? controller;

  PrimaryFormField({
    Key? key,
    this.hintTxt,
    this.textColor = Colors.black,
    this.focusedBorderColor,
    this.readOnly = false,
    this.initialValue,
    this.hintIcon,
    this.label,
    this.focusNode,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.borderRadius = 360.0,
    this.minLines,
    required this.onSaved,
    this.prefixIcon,
    this.labelHeight,
    this.isPassword = false,
    this.isFilled = false,
    this.keyboardType,
    this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isPasswordVisible = useState(isPassword!);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (prefixIcon != null)
                Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: prefixIcon!),
              RichText(
                text: TextSpan(children: [
                  TextSpan(
                      text: label!,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w500)),
                  if (isRequired)
                    TextSpan(
                        text: " *",
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: Colors.red)),
                ]),
              ),
            ],
          ),
        SizedBox(
          height: labelHeight ?? 10,
        ),
        TextFormField(
          focusNode: focusNode,
          controller: controller,
          readOnly: readOnly,
          minLines: minLines,
          maxLines: maxLines,
          initialValue: initialValue,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: kTextColor),
          keyboardType: keyboardType,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: validator,
          onSaved: (value) {
            onSaved(value!);
          },
          onChanged: onChanged,
          obscureText: isPasswordVisible.value,
          decoration: InputDecoration(
            errorStyle: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.error),
            errorMaxLines: 2,
            prefixIcon: hintIcon,
            suffixIcon: isPassword!
                ? GestureDetector(
                    onTap: () {
                      isPasswordVisible.value = !isPasswordVisible.value;
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: SvgPicture.asset(isPasswordVisible.value
                          ? UIAssets.getSvg("eye.svg")
                          : UIAssets.getSvg("eye_close.svg")),
                    ))
                : const SizedBox.shrink(),
            hintText: hintTxt,
            hintStyle: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: disabledColor),
            filled: isFilled!,
            isDense: true,
            contentPadding:
                const EdgeInsets.only(left: 20, top: 10, bottom: 10),
            fillColor: Colors.white70,
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
              borderSide: const BorderSide(color: Colors.red),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
              borderSide: const BorderSide(
                color: kTextFieldBorderColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
              borderSide: const BorderSide(color: secondaryColor),
            ),
          ),
        ),
      ],
    );
  }
}
