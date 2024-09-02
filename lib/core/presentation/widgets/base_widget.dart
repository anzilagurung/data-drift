import 'package:data_drift/core/utils/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class BaseWidget extends StatelessWidget {
  final Widget Function(
      BuildContext context, SizeConfig config, ThemeData themeData) builder;

  const BaseWidget({Key? key, required this.builder}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = SizeConfig(context);
    final themeData = Theme.of(context);
    return builder(context, config, themeData);
  }
}

class HookBaseWidget extends HookWidget {
  final Widget Function(
      BuildContext context, SizeConfig config, ThemeData themeData) builder;

  const HookBaseWidget({Key? key, required this.builder}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = SizeConfig(context);
    final themeData = Theme.of(context);
    return builder(context, config, themeData);
  }
}
