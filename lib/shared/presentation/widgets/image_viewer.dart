import 'package:flutter/material.dart';

import 'network_image_preview.dart';

class ImageViewer extends StatelessWidget {
  final String? imageUrl;

  const ImageViewer({super.key, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          alignment: Alignment.center,
          height: MediaQuery.sizeOf(context).height * 0.75,
          child: NetworkImagePreview(imageUrl: imageUrl!, fit: BoxFit.contain),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
