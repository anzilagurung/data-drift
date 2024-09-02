import 'package:flutter/material.dart';

abstract class CustomTextTheme {
  static TextTheme textTheme(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return theme.copyWith(
        //Heading1
        displayLarge: theme.displayLarge?.copyWith(fontSize: 24),
        //Heading2
        displayMedium: theme.displayMedium?.copyWith(fontSize: 22),
        //Heading3
        displaySmall: theme.displaySmall?.copyWith(fontSize: 20),
        //Heading4
        headlineMedium: theme.headlineMedium?.copyWith(fontSize: 18),
        //Heading5
        headlineSmall: theme.headlineSmall?.copyWith(fontSize: 16),
        //Heading6
        titleLarge: theme.titleLarge?.copyWith(fontSize: 15),
        //p1 Regular
        titleMedium: theme.titleMedium?.copyWith(fontSize: 14),
        //p2
        titleSmall: theme.titleSmall?.copyWith(fontSize: 13),
        //T1
        bodyLarge: theme.bodyLarge?.copyWith(fontSize: 12),
        //T2
        bodyMedium: theme.bodySmall?.copyWith(fontSize: 10),
        //T3
        bodySmall: theme.titleSmall?.copyWith(fontSize: 8));
  }
}
