import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class CameraFeedPage extends StatefulWidget {
  final String url;
  const CameraFeedPage({super.key, required this.url});

  @override
  State<CameraFeedPage> createState() => _CameraFeedPageState();
}

class _CameraFeedPageState extends State<CameraFeedPage> {
  late final Player _player;
  late final VideoController _controller;

  @override
  void initState() {
    super.initState();
    // Force landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _player = Player();
    _player.open(Media(widget.url));
    _controller = VideoController(
      _player,
      configuration: VideoControllerConfiguration(),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            IgnorePointer(child: Video(controller: _controller)),
            Positioned(
              top: 30.sp,
              left: 30.sp,
              child: IconButton(
                // padding: EdgeInsets.zero,
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(Colors.black45),
                  overlayColor: WidgetStatePropertyAll(Colors.white12),
                ),
                icon: Icon(
                  Icons.fullscreen_exit,
                  size: 60.sp,
                  color: Colors.white,
                ),
                onPressed: () async {
                  // Show status bar
                  SystemChrome.setEnabledSystemUIMode(
                    SystemUiMode.manual,
                    overlays: SystemUiOverlay.values,
                  );
                  // Restore orientation
                  await SystemChrome.setPreferredOrientations([
                    DeviceOrientation.portraitUp,
                  ]);
                  if (context.mounted) context.pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
