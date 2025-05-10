import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'network_image_preview.dart';

class ImageViewer extends StatefulWidget {
  final Uint8List? imageData;
  final String? imageUrl;
  const ImageViewer({super.key, this.imageUrl, this.imageData});

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  final _transformationController = TransformationController();
  bool _isZoomed = false;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _onInteractionUpdate(ScaleUpdateDetails details) {
    // Matrix4[0][0] is the current scale on the X axis.
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final zoomed = currentScale > 1.01; // a small epsilon
    if (zoomed != _isZoomed) {
      setState(() => _isZoomed = zoomed);
    }
  }

  void _onInteractionEnd(ScaleEndDetails details) {
    // If user pinched all the way back out, reset the flag.
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    if (currentScale <= 1.01 && _isZoomed) {
      setState(() => _isZoomed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: Center(child: _buildImageViewer(context)),
    );
  }

  Widget _buildImageViewer(BuildContext context) {
    return InteractiveViewer(
      transformationController: _transformationController,
      // how far you can zoom out/in:
      minScale: 1.0,
      maxScale: 4.0,
      panEnabled: _isZoomed,
      scaleEnabled: true, // always allow pinch‑zoom
      onInteractionUpdate: _onInteractionUpdate,
      onInteractionEnd: _onInteractionEnd,
      // whether the image can go outside its parent
      // boundaryMargin: const EdgeInsets.all(20),
      child:
          (widget.imageUrl != null)
              ? Hero(
                tag: widget.imageUrl!,
                child: NetworkImagePreview(
                  imageUrl: widget.imageUrl!,
                  fit: BoxFit.contain,
                ),
              )
              : (widget.imageData != null)
              ? Hero(
                tag: widget.imageData.hashCode,
                child: Image.memory(
                  widget.imageData!,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
              : Placeholder(),
    );
  }
}
