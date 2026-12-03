import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class StudioVideo extends StatefulWidget {
  final String url;
  const StudioVideo({super.key, required this.url});
  @override
  State<StudioVideo> createState() => _StudioVideoState();
}

class _StudioVideoState extends State<StudioVideo> {
  VideoPlayerController? controller;
  bool loading = false, failed = false;
  Future<void> start() async {
    if (loading) return;
    final u = Uri.tryParse(widget.url);
    if (u == null || u.scheme != 'https' || u.host.isEmpty) {
      setState(() => failed = true);
      return;
    }
    if (controller != null && controller!.value.isInitialized) {
      final p = controller!;
      if (p.value.isPlaying) {
        await p.pause();
      } else {
        await p.play();
      }
      if (mounted) setState(() {});
      return;
    }
    setState(() => loading = true);
    try {
      await controller?.dispose();
      final p = VideoPlayerController.networkUrl(u);
      controller = p;
      await p.initialize();
      if (!mounted) return;
      await p.play();
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final p = controller;
    return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
            height: 192,
            color: const Color(0xff100d1b),
            child: Stack(fit: StackFit.expand, children: [
              if (p != null && p.value.isInitialized)
                Center(
                    child: AspectRatio(
                        aspectRatio: p.value.aspectRatio,
                        child: VideoPlayer(p))),
              Center(
                  child: loading
                      ? const CircularProgressIndicator()
                      : IconButton.filled(
                          onPressed: start,
                          tooltip: failed
                              ? 'Дахин оролдох'
                              : 'Тоглуулах / түр зогсоох',
                          icon: Icon(
                              p?.value.isPlaying == true
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              size: 32))),
              if (failed)
                const Positioned(
                    bottom: 10,
                    left: 8,
                    right: 8,
                    child: Text(
                        'Видео тоглуулж чадсангүй. MP4 / WEBM холбоос шалгана уу.',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                        textAlign: TextAlign.center))
            ])));
  }
}
