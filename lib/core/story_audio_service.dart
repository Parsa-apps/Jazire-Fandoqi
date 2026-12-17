import 'dart:async';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'logger_service.dart';
import 'audio_service.dart';

/// ────────────────────────────────────────────────────────────
/// 🎙️ STORY AUDIO SERVICE — سرویس پخش صدای کودکانه داستان‌ها
///
/// - خوانش فارسی از فایل‌های قبلی و گفتار مصنوعی
/// - پخش آفلاین از فایل‌های پیش‌تولید شده (assets/audio/stories)
/// - در صورت نبود فایل، fallback به TTS سیستم
/// ────────────────────────────────────────────────────────────
class StoryAudioService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _isPlayingPreRecorded = false;
  static bool _isDuckingBackground = false;
  static String? _currentAsset;
  static int _request = 0;
  static StreamSubscription<ProcessingState>? _completion;
  static void _cancelCompletion() {
    unawaited(_completion?.cancel());
    _completion = null;
  }

  static void _beginDucking() {
    if (_isDuckingBackground) return;
    _isDuckingBackground = true;
    AudioService.beginForegroundAudio();
  }

  static void _endDucking() {
    if (!_isDuckingBackground) return;
    _isDuckingBackground = false;
    AudioService.endForegroundAudio();
  }

  /// آیا در حال پخش فایل ضبط‌شده هستیم؟
  static bool get isPlayingPreRecorded => _isPlayingPreRecorded;
  static String? get currentAsset => _currentAsset;

  /// نگاشت storyId + pageNumber -> مسیر asset
  /// نام‌گذاری: story_{id}_page{number}.mp3
  /// مثال: story_bear_friendship_page1.mp3
  static String assetPathFor(String storyId, int pageNumber) {
    return 'assets/audio/stories/${storyId}_page$pageNumber.mp3';
  }

  /// بررسی وجود فایل در assets (برای جلوگیری از خطای just_audio)
  static Future<bool> hasPreRecordedAudio(
      String storyId, int pageNumber) async {
    final path = assetPathFor(storyId, pageNumber);
    try {
      await rootBundle.load(path);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// پخش صدای یک صفحه داستان
  /// اگر فایل پیش‌ضبط شده وجود داشت -> پخش با just_audio (صدای بچگانه)
  /// در غیر این‌صورت -> fallback به AudioService.speak (TTS)
  static Future<void> playStoryPage({
    required String storyId,
    required int pageNumber,
    required String fallbackText,
  }) async {
    final assetPath = assetPathFor(storyId, pageNumber);
    final exists = await hasPreRecordedAudio(storyId, pageNumber);

    if (exists && AudioService.canPlayAudio) {
      try {
        await _player.stop();
        _beginDucking();
        AudioService.stopSpeaking(); // قطع TTS قبلی
        await _player.setAsset(assetPath);
        _currentAsset = assetPath;
        _isPlayingPreRecorded = true;
        // Future پخش just_audio پس از رسیدن به انتهای فایل کامل می‌شود.
        await _player.play();
        _isPlayingPreRecorded = false;
        _endDucking();
        return;
      } catch (e) {
        LoggerService.e('StoryAudioService play failed for $assetPath', e);
        _isPlayingPreRecorded = false;
        _endDucking();
        // fallback به TTS
      }
    }

    // fallback: TTS کودکانه سیستم
    await AudioService.speak(fallbackText);
    // صبر تا TTS تمام شود (تقریبی)
    final wordCount = fallbackText.split(' ').length;
    final estimatedSeconds = (wordCount / 2.2).ceil() + 1;
    await Future.delayed(Duration(seconds: estimatedSeconds));
  }

  /// پخش ساده بدون انتظار (برای UI که می‌خواهد کنترل کند)
  /// مقدار برگشتی: طول زمان فایل (Duration) یا null در صورت نبود فایل
  static Future<Duration?> playPreRecordedOnly(String storyId, int pageNumber,
      {Duration Function(Duration?)? startAt}) async {
    final token = ++_request;
    _cancelCompletion();
    _isPlayingPreRecorded = false;
    _currentAsset = null;
    _endDucking();
    final assetPath = assetPathFor(storyId, pageNumber);
    try {
      await _player.stop();
      if (token != _request || !AudioService.canPlayAudio) return null;
      if (!await hasPreRecordedAudio(storyId, pageNumber) || token != _request)
        return null;
      AudioService.stopSpeaking();
      final loadedDuration = await _player.setAsset(assetPath);
      if (token != _request || !AudioService.canPlayAudio) return null;
      final offset = startAt?.call(loadedDuration) ?? Duration.zero;
      if (offset > Duration.zero) {
        await _player.seek(offset);
        if (token != _request || !AudioService.canPlayAudio) return null;
      }
      _currentAsset = assetPath;
      _isPlayingPreRecorded = true;
      _beginDucking();
      _completion = _player.processingStateStream.listen((state) {
        if (state == ProcessingState.completed && token == _request) {
          _isPlayingPreRecorded = false;
          _endDucking();
          _cancelCompletion();
        }
      });
      unawaited(_player.play().catchError((Object error) {
        if (token != _request) return;
        LoggerService.e('Story playback failed', error);
        _isPlayingPreRecorded = false;
        _endDucking();
        _cancelCompletion();
      }));
      return loadedDuration ?? _player.duration ?? Duration.zero;
    } catch (e) {
      if (token != _request) return null;
      LoggerService.e('playPreRecordedOnly failed', e);
      _isPlayingPreRecorded = false;
      _endDucking();
      return null;
    }
  }

  static Future<void> stop() async {
    _request++;
    _cancelCompletion();
    AudioService.stopSpeaking();
    _isPlayingPreRecorded = false;
    _currentAsset = null;
    _endDucking();
    try {
      await _player.stop();
    } catch (_) {}
  }

  static Future<void> pause() async {
    _endDucking();
    try {
      await _player.pause();
    } catch (_) {}
  }

  static Future<void> resume() async {
    if (!AudioService.canPlayAudio) return;
    _beginDucking();
    try {
      await _player.play();
    } catch (_) {
      _endDucking();
    }
  }

  static Stream<Duration> get positionStream => _player.positionStream;
  static Stream<Duration?> get durationStream => _player.durationStream;
  static Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  static Duration get position => _player.position;
  static Duration? get duration => _player.duration;
  static bool get isPlaying => _player.playing;

  static void dispose() {
    _endDucking();
    _request++;
    _cancelCompletion();
    _player.dispose();
  }
}
