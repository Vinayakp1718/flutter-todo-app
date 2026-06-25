import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  Size get screenSize => MediaQuery.sizeOf(this);
  bool get isTablet => screenSize.shortestSide >= 600;
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  void showSnack(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(content: Text(message), action: action),
    );
  }
}
