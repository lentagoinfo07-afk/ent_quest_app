import 'subject_cover.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../data/i18n.dart';

class LessonVideo extends StatefulWidget {
  LessonVideo({required this.url, required this.lang, this.subject = 'history'})
    : super(key: ValueKey(url));
  final String url, lang, subject;
  @override
  State<LessonVideo> createState() => _LessonVideoState();
}

class _LessonVideoState extends State<LessonVideo> {
  VideoPlayerController? player;
  bool failed = false;
  String tr(String kk, String ru, String en) =>
      AppCopy.tr(widget.lang, kk: kk, ru: ru, en: en);
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final url = Uri.tryParse(widget.url.trim());
    if (url == null || url.scheme != 'https') return;
    final p = VideoPlayerController.networkUrl(url);
    player = p;
    try {
      await p.initialize().timeout(const Duration(seconds: 20));
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = player;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: p?.value.isInitialized == true
            ? p!.value.aspectRatio
            : 16 / 9,
        child: ColoredBox(
          color: const Color(0xff102544),
          child: p == null || failed
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: SubjectCover(widget.subject)),
                    Align(
                      alignment: const Alignment(-.85, 0),
                      child: FractionallySizedBox(
                        widthFactor: .55,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.ondemand_video_rounded,
                              color: Colors.white,
                              size: 42,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              failed
                                  ? tr(
                                      'Видео ашылмады',
                                      'Не удалось загрузить видео',
                                      'Video unavailable',
                                    )
                                  : tr(
                                      'Видео жақында шығады',
                                      'Видео скоро появится',
                                      'Video coming soon',
                                    ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : !p.value.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : ValueListenableBuilder(
                  valueListenable: p,
                  builder: (context, v, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      VideoPlayer(p),
                      Center(
                        child: IconButton.filled(
                          onPressed: () => v.isPlaying ? p.pause() : p.play(),
                          icon: Icon(
                            v.isPlaying ? Icons.pause : Icons.play_arrow,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: VideoProgressIndicator(
                          p,
                          allowScrubbing: true,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
