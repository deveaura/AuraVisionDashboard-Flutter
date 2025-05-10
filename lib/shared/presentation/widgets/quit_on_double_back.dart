import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';

class QuitOnDoubleBack extends StatefulWidget {
  const QuitOnDoubleBack({super.key, required this.child});
  final Widget child;

  @override
  State<QuitOnDoubleBack> createState() {
    return _QuitOnDoubleBackState();
  }
}

class _QuitOnDoubleBackState extends State<QuitOnDoubleBack> {
  DateTime? _lastBackPressTime;
  bool _canPopNow = false;
  Timer? _coolDownTimer;

  @override
  void dispose() {
    _coolDownTimer?.cancel();
    Fluttertoast.cancel();
    super.dispose();
  }

  void _onPopInvokedWithResult(bool didPop, result) {
    final now = DateTime.now();
    // first back-press or after cool-down expired
    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > Duration(seconds: 2)) {
      _lastBackPressTime = now;
      Fluttertoast.showToast(
        msg: AppStrings.tabAgainToQuit.tr(),
        fontSize: 20.sp,
        fontAsset: AppTheme.assetPath,
        textColor: Theme.of(context).colorScheme.surface,
        backgroundColor: Theme.of(context).colorScheme.onSurface,
        gravity: ToastGravity.TOP,
        toastLength: Toast.LENGTH_LONG,
      );
      // schedule cool-down reset
      _coolDownTimer?.cancel();
      _coolDownTimer = Timer(Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() => _canPopNow = false);
        Fluttertoast.cancel();
      });
      setState(() => _canPopNow = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _canPopNow,
      onPopInvokedWithResult: _onPopInvokedWithResult,
      child: widget.child,
    );
  }
}
