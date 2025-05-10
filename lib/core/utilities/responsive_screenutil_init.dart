import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResponsiveScreenUtilInit extends StatefulWidget {
  final Widget child;
  final Size designSize;

  const ResponsiveScreenUtilInit({
    super.key,
    required this.child,
    required this.designSize,
  });

  @override
  State<ResponsiveScreenUtilInit> createState() =>
      _ResponsiveScreenUtilInitState();
}

class _ResponsiveScreenUtilInitState extends State<ResponsiveScreenUtilInit> {
  @override
  Widget build(BuildContext context) {
    // This will rebuild whenever MediaQuery changes
    return MediaQuery(
      // Create a new MediaQuery to force rebuilds on any change
      data: MediaQuery.of(context),
      child: Builder(
        builder: (context) {
          // Generate a new key on each build to force ScreenUtilInit to reinitialize
          return ScreenUtilInit(
            key: UniqueKey(),
            fontSizeResolver: FontSizeResolvers.height,
            designSize: widget.designSize,
            child: widget.child,
          );
        },
      ),
    );
  }
}
