import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/content_access_policy.dart';
import '../../core/game_data.dart';
import '../../core/learning_content/children_stories_data.dart';
import '../../core/monetization.dart';
import '../../core/story_audio_service.dart';
import 'cinematic_story_catalog.dart';
import 'widgets/story_quiz_modal.dart';

/// Plays the exact bundled MP4; no HTTP, external player, or download.
class CinematicStoryPlayer extends StatefulWidget {
  const CinematicStoryPlayer({
    super.key,
    required this.story,
    required this.onAudioFallback,
  });

  final ChildrenStory story;
  final VoidCallback onAudioFallback;

  @override
  State<CinematicStoryPlayer> createState() => _CinematicStoryPlayerState();
}

class _CinematicStoryPlayerState extends State<CinematicStoryPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _loading = true;
  bool _allowed = false;
  bool _completed = false;
  bool _quizAwarded = false;
  String? _error;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Monetization.accessStatus.addListener(_entitlementChanged);
    AudioService.setRecitationActive(true);
    unawaited(_open());
  }

  void _entitlementChanged() {
    if (ContentAccessPolicy.isStoryFree(widget.story.id) ||
        Monetization.accessStatus.value.isVerified) return;
    _generation++;
    unawaited(_controller?.pause());
    if (mounted) setState(() {
      _allowed = false;
      _loading = false;
      _error = 'برای دیدن این قصه نسخهٔ کامل لازم است.';
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_controller?.pause());
    }
  }

  Future<void> _open() async {
    final gen = ++_generation;
    final old = _controller;
    _controller = null;
    if (mounted) setState(() {
      _loading = true;
      _error = null;
      _completed = false;
    });
    old?.removeListener(_onPlaybackChanged);
    await old?.dispose();
    VideoPlayerController? next;
    try {
      final asset = CinematicStoryCatalog.assetFor(widget.story.id);
      if (asset == null) throw StateError('unknown story');
      final allowed = ContentAccessPolicy.isStoryFree(widget.story.id) ||
          await Monetization.hasFullVersion();
      if (!mounted || gen != _generation) return;
      if (!allowed) {
        setState(() {
          _allowed = false;
          _loading = false;
          _error = 'برای دیدن این قصه نسخهٔ کامل لازم است.';
        });
        return;
      }
      _allowed = true;
      await StoryAudioService.stop();
      if (!mounted || gen != _generation) return;
      next = VideoPlayerController.asset(asset);
      await next.initialize().timeout(const Duration(seconds: 15));
      if (!mounted || gen != _generation) return;
      await next.setVolume(AudioService.canPlayAudio ? 1 : 0);
      if (!mounted || gen != _generation) return;
      final ready = next;
      _controller = ready;
      next = null;
      ready.addListener(_onPlaybackChanged);
      setState(() => _loading = false);
      // Selecting a story is the child's playback action.
      // Never start in the background or resume without a tap.
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        await ready.play();
      }
    } catch (_) {
      if (mounted && gen == _generation) setState(() {
        _loading = false;
        _error = 'پخش قصهٔ تصویری ممکن نشد.';
      });
    } finally {
      await next?.dispose();
    }
  }

  void _onPlaybackChanged() {
    final value = _controller?.value;
    if (!mounted || !_allowed || _completed || value == null ||
        value.hasError || !value.isInitialized ||
        value.duration <= Duration.zero ||
        (value.position < value.duration &&
            (value.isPlaying || value.duration - value.position > const Duration(milliseconds: 200)))) {
      return;
    }
    GameData.markStoryCompleted(widget.story.id);
    setState(() => _completed = true);
  }

  Future<void> _playPause(VideoPlayerController c) async {
    if (!_allowed || !mounted) return;
    if (c.value.isPlaying) {
      await c.pause();
    } else {
      await c.setVolume(AudioService.canPlayAudio ? 1 : 0);
      if (c.value.position >= c.value.duration) {
        await c.seekTo(Duration.zero);
        if (mounted) setState(() => _completed = false);
      }
      if (mounted && _allowed &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        await c.play();
      }
    }
  }

  void _showQuiz() {
    if (!_completed || !_allowed) return;
    unawaited(_controller?.pause());
    if (!_quizAwarded) {
      _quizAwarded = true;
      GameData.recordAnswer(correct: true, skill: 'vocab');
    }
    StoryQuizModal.show(context, widget.story);
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    Monetization.accessStatus.removeListener(_entitlementChanged);
    _controller?.removeListener(_onPlaybackChanged);
    unawaited(_controller?.dispose());
    AudioService.setRecitationActive(false);
    super.dispose();
  }

  String _time(Duration d) {
    final minutes = d.inMinutes;
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF142A25),
    appBar: AppBar(
      backgroundColor: const Color(0xFF142A25),
      foregroundColor: Colors.white,
      title: Text('قصهٔ تصویری', style: AppFonts.vazirmatn(fontWeight: FontWeight.w900)),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Column(
          children: [
            Text(widget.story.title, textAlign: TextAlign.center,
              style: AppFonts.vazirmatn(color: Colors.amberAccent, fontSize: 18,
                fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Expanded(child: _player()),
            if (_completed && _allowed)
              FilledButton.icon(
                onPressed: _showQuiz,
                icon: const Icon(Icons.emoji_events_rounded),
                label: const Text('چالش درک مطلب'),
                style: FilledButton.styleFrom(backgroundColor: Colors.amberAccent, foregroundColor: Colors.black87),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _failure(String message) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.movie_outlined, size: 54, color: Colors.amberAccent),
      const SizedBox(height: 12),
      Text(message, textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white)),
      TextButton(onPressed: _open, child: const Text('تلاش دوباره')),
      if (_allowed) TextButton(onPressed: widget.onAudioFallback,
        child: const Text('خواندن قصه در حالت جایگزین')),
    ]),
  );

  Widget _player() {
    if (_loading) return const Center(child: CircularProgressIndicator(color: Colors.amberAccent));
    final c = _controller;
    if (_error != null || c == null || !_allowed) {
      return _failure(_error ?? 'پخش در دسترس نیست.');
    }
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: c,
      builder: (context, value, _) {
        if (value.hasError) return _failure('پخش ویدیو قطع شد.');
        final duration = value.duration.inMilliseconds;
        final position = value.position.inMilliseconds.clamp(0, duration);
        return Column(children: [
          Expanded(child: Center(child: AspectRatio(
            aspectRatio: value.aspectRatio,
            child: ClipRRect(borderRadius: BorderRadius.circular(18),
              child: VideoPlayer(c)),
          ))),
          Slider(
            value: position.toDouble(),
            max: duration > 0 ? duration.toDouble() : 1,
            activeColor: Colors.amberAccent,
            onChanged: duration > 0 ? (p) => c.seekTo(Duration(milliseconds: p.round())) : null,
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(_time(value.position), style: const TextStyle(color: Colors.white)),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => _playPause(c),
              icon: Icon(value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
              label: Text(value.isPlaying ? 'مکث' : 'پخش'),
              style: FilledButton.styleFrom(backgroundColor: Colors.amberAccent, foregroundColor: Colors.black87),
            ),
            const SizedBox(width: 12),
            Text(_time(value.duration), style: const TextStyle(color: Colors.white)),
          ]),
        ]);
      },
    );
  }
}
