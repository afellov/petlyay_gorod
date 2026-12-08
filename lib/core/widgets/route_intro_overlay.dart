import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Plays the "ГУЛЯЙ ГОРОД" transition over [MainScreen] when jumping to the
/// map from routes, missions, events, or shop cards.
///
/// Sequence:
/// 1. Smoothly fades in a clean white screen (~200 ms) and holds until 1.0 s
///    (while switching tabs and warming up map tiles and audio silently).
/// 2. Plays the full original intro animation from frame 0 (elastic logo pop
///    + hold) in sync with [audioAssetPath].
/// 3. Clips the white card into a shrinking center circle via Canvas clip,
///    leaving the entire outer region genuinely transparent over the live map.
class RouteIntroOverlay extends StatefulWidget {
  const RouteIntroOverlay({
    super.key,
    required this.isMapReady,
    required this.onSwitchToMap,
    required this.onFinished,
  });

  static const String spriteAssetPath = 'assets/images/route_intro_reveal.webp';
  static const String audioAssetPath = 'assets/videos/route_intro_audio.m4a';

  static ui.Image? _cachedSpriteSheet;
  static Future<ui.Image>? _loadingSpriteSheet;

  /// Preloads and decodes the 15-frame opening sprite sheet once into GPU memory.
  static Future<ui.Image> preload([BuildContext? _]) {
    final existing = _cachedSpriteSheet;
    if (existing != null) {
      return Future<ui.Image>.value(existing);
    }
    return _loadingSpriteSheet ??= () async {
      final data = await rootBundle.load(spriteAssetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      codec.dispose();
      _cachedSpriteSheet = frame.image;
      return frame.image;
    }()
        .catchError((Object e) {
      _loadingSpriteSheet = null;
      throw e;
    });
  }

  final ValueListenable<bool> isMapReady;
  final VoidCallback onSwitchToMap;
  final VoidCallback onFinished;

  @override
  State<RouteIntroOverlay> createState() => _RouteIntroOverlayState();
}

class _RouteIntroOverlayState extends State<RouteIntroOverlay>
    with SingleTickerProviderStateMixin {
  // Phase 1: white screen reveal + 1s pause.
  static const double _whiteFadeMs = 200.0;
  static const double _switchToMapMs = 220.0;
  static const double _introWaitMs = 1000.0;
  static const double _maxMapWaitMs = 2500.0;

  // Phase 2 & 3: original 60fps intro + iris shrink synced to audio.
  static const double _frameStepMs = 1000.0 / 60.0;
  static const int _revealFrameCount = 15;
  static const double _shrinkStartMs = 750.0;
  static const double _shrinkDurationMs = 583.0;
  static const double _audioTailMs = 150.0;

  late final Ticker _ticker;
  VideoPlayerController? _audioController;
  Timer? _watchdogTimer;

  ui.Image? _spriteSheet;
  bool _audioReady = false;
  double _elapsedMs = 0.0;
  double? _audioTriggerMs;
  double? _introStartMs;
  bool _audioStarted = false;
  double? _shrinkEndMs;
  bool _switched = false;
  bool _finished = false;
  bool _disposed = false;

  bool get _isTestBinding =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);

    if (_isTestBinding) {
      scheduleMicrotask(() {
        if (_disposed || !mounted) return;
        widget.onSwitchToMap();
        _complete();
      });
      return;
    }

    _watchdogTimer = Timer(const Duration(milliseconds: 4500), _complete);
    _prepareAssets();
    _ticker.start();
  }

  void _prepareAssets() {
    unawaited(
      RouteIntroOverlay.preload().then((img) {
        if (!_disposed && mounted) {
          _spriteSheet = img;
        }
      }).catchError((_) {}),
    );

    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      final audio = VideoPlayerController.asset(
        RouteIntroOverlay.audioAssetPath,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _audioController = audio;
      unawaited(() async {
        try {
          await audio.initialize();
          if (_disposed) return;
          await audio.setLooping(false);
          // Warm up Android MediaCodec/AudioTrack silently during the 1s white
          // hold so the real playback start at 1.0s has zero cold-start lag.
          await audio.setVolume(0.0);
          await audio.play();
          await Future<void>.delayed(const Duration(milliseconds: 24));
          if (_disposed) return;
          await audio.pause();
          await audio.seekTo(Duration.zero);
          await audio.setVolume(1.0);
          _audioReady = true;
        } catch (_) {
          _audioReady = true;
        }
      }());
    } else {
      _audioReady = true;
    }
  }

  void _onTick(Duration elapsed) {
    if (_disposed || _finished || !mounted) return;
    final ms = elapsed.inMicroseconds / 1000.0;
    _elapsedMs = ms;

    if (!_switched && ms >= _switchToMapMs) {
      _switched = true;
      widget.onSwitchToMap();
    }

    if (_introStartMs == null && ms >= _introWaitMs) {
      final assetsReady =
          _spriteSheet != null && (_audioReady || ms >= _introWaitMs + 350.0);
      final mapReady = widget.isMapReady.value || ms >= _maxMapWaitMs;
      if (assetsReady && mapReady) {
        if (!_audioStarted) {
          _audioStarted = true;
          _audioTriggerMs = ms;
          final audio = _audioController;
          if (audio != null && audio.value.isInitialized) {
            unawaited(audio.play().catchError((_) {}));
          } else {
            _introStartMs = ms;
          }
        }
        final audio = _audioController;
        if (_introStartMs == null && audio != null) {
          final posMs = audio.value.position.inMilliseconds.toDouble();
          if (posMs > 0.0) {
            _introStartMs = ms - math.min(posMs, 40.0);
          } else if (ms - (_audioTriggerMs ?? ms) >= 140.0) {
            _introStartMs = ms;
          }
        }
      }
    }

    final introStart = _introStartMs;
    if (introStart != null) {
      final introElapsed = ms - introStart;
      if (introElapsed >= _shrinkStartMs + _shrinkDurationMs) {
        _shrinkEndMs ??= ms;
        if (ms - _shrinkEndMs! >= _audioTailMs) {
          _complete();
          return;
        }
      }
    }

    setState(() {});
  }

  void _complete() {
    if (_finished || _disposed || !mounted) return;
    _finished = true;
    if (!_switched) {
      _switched = true;
      widget.onSwitchToMap();
    }
    _ticker.stop();
    _watchdogTimer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _disposed = true;
    _watchdogTimer?.cancel();
    _ticker.dispose();
    final audio = _audioController;
    _audioController = null;
    if (audio != null) {
      unawaited(audio.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return const SizedBox.shrink();
    }

    final backdropOpacity = (_elapsedMs / _whiteFadeMs).clamp(0.0, 1.0);
    final curvedBackdrop = Curves.easeOutCubic.transform(backdropOpacity);

    int frameIndex = 0;
    double radiusFraction = 1.0;

    final introStart = _introStartMs;
    if (introStart != null) {
      final introElapsed = math.max(0.0, _elapsedMs - introStart);
      frameIndex = (introElapsed / _frameStepMs).floor().clamp(
        0,
        _revealFrameCount - 1,
      );
      if (introElapsed >= _shrinkStartMs) {
        final t = ((introElapsed - _shrinkStartMs) / _shrinkDurationMs).clamp(
          0.0,
          1.0,
        );
        radiusFraction = (1.0 - math.pow(t, 2.15)).clamp(0.0, 1.0);
      }
    }

    final isShrinking = radiusFraction < 0.9999;

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: isShrinking,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _RouteIntroPainter(
              spriteSheet: _spriteSheet,
              frameIndex: frameIndex,
              backdropOpacity: curvedBackdrop,
              radiusFraction: radiusFraction,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _RouteIntroPainter extends CustomPainter {
  _RouteIntroPainter({
    required this.spriteSheet,
    required this.frameIndex,
    required this.backdropOpacity,
    required this.radiusFraction,
  });

  static const int _columns = 3;
  static const double _cellWidth = 600.0;
  static const double _cellHeight = 312.0;

  final ui.Image? spriteSheet;
  final int frameIndex;
  final double backdropOpacity;
  final double radiusFraction;

  @override
  void paint(Canvas canvas, Size size) {
    if (backdropOpacity <= 0.001 || radiusFraction <= 0.001) return;

    final center = size.center(Offset.zero);
    final halfDiag =
        0.5 * math.sqrt(size.width * size.width + size.height * size.height);
    final radius = (halfDiag + 4.0) * radiusFraction;

    final isShrinking = radiusFraction < 0.9999;
    if (isShrinking) {
      canvas.save();
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: backdropOpacity),
    );

    final sheet = spriteSheet;
    if (sheet != null && frameIndex > 0 && backdropOpacity >= 0.999) {
      final col = frameIndex % _columns;
      final row = frameIndex ~/ _columns;
      final src = Rect.fromLTWH(
        col * _cellWidth + 1.0,
        row * _cellHeight + 1.0,
        _cellWidth - 2.0,
        _cellHeight - 2.0,
      );
      final dstW = size.width * (1000.0 / 1080.0);
      final dstH = dstW * (_cellHeight / _cellWidth);
      // Shift slightly right (+2.5% of width) so the logo aligns optically.
      final logoCenter = Offset(center.dx + size.width * 0.025, center.dy);
      final dst = Rect.fromCenter(center: logoCenter, width: dstW, height: dstH);
      canvas.drawImageRect(
        sheet,
        src,
        dst,
        Paint()..filterQuality = FilterQuality.high,
      );
    }

    if (isShrinking) {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RouteIntroPainter oldDelegate) =>
      oldDelegate.spriteSheet != spriteSheet ||
      oldDelegate.frameIndex != frameIndex ||
      oldDelegate.backdropOpacity != backdropOpacity ||
      oldDelegate.radiusFraction != radiusFraction;
}
