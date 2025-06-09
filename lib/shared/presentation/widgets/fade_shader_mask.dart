import 'package:flutter/material.dart';

class FadeShaderMask extends StatelessWidget {
  final Widget child;
  final TileMode tileMode;
  final Axis scrollDirection;
  final List<double>? stops;
  const FadeShaderMask({
    super.key,
    required this.child,
    this.tileMode = TileMode.clamp,
    this.scrollDirection = Axis.vertical,
    this.stops,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: ShaderMask(
        shaderCallback: (bounds) {
          return _DirectionalLinearGradient(
            context,
            begin: AlignmentDirectional.center,
            end:
                (scrollDirection == Axis.vertical)
                    ? AlignmentDirectional.bottomCenter
                    : AlignmentDirectional.centerEnd,
            tileMode: tileMode,
            colors: [Colors.transparent, Theme.of(context).colorScheme.surface],
            stops: stops ?? [0.8, 1.0],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstOut,
        child: child,
      ),
    );
  }
}

class _DirectionalLinearGradient extends LinearGradient {
  final BuildContext context;
  const _DirectionalLinearGradient(
    this.context, {
    super.begin,
    super.end,
    super.tileMode,
    required super.colors,
    super.stops,
  });

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    return super.createShader(
      rect,
      textDirection: textDirection ?? Directionality.of(context),
    );
  }
}
