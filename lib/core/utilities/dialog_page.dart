import 'package:flutter/material.dart';

class DialogPage<T> extends Page<T> {
  final WidgetBuilder builder;
  final Color barrierColor;
  final bool barrierDismissible;

  const DialogPage({
    required this.builder,
    this.barrierColor = Colors.black54,
    this.barrierDismissible = true,
    super.name,
    super.arguments,
    super.restorationId,
  });

  @override
  Route<T> createRoute(BuildContext context) {
    return DialogRoute<T>(
      context: context,
      settings: this,
      barrierColor: barrierColor,
      barrierDismissible: barrierDismissible,
      builder: (context) => builder(context),
    );
  }
}
