import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:walk_city/core/theme/app_theme_controller.dart';

/// Displays an initial solid black screen for 500 ms, then plays the branded
/// intro video with sound and smoothly crossfades into [child].
class AppIntroOverlay extends StatefulWidget {
  const AppIntroOverlay({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<AppIntroOverlay> createState() => _AppIntroOverlayState();
}

class _AppIntroOverlayState extends State<AppIntroOverlay>
    with SingleTickerProviderStateMixin {
  static const String _lightVideoAsset = 'assets/videos/intro_cat_light.mp4';
  static const String _darkVideoAsset = 'assets/videos/intro_cat_dark.mp4';
  static const Duration _initialBlackDelay = Duration(milliseconds: 500);
  static const Duration _fadeOutLead = Duration(milliseconds: 550);
  static const Duration _fadeOutDuration = Duration(milliseconds: 520);
  static const Duration _watchdogTimeout = Duration(milliseconds: 4500);

  late final AnimationController _fadeController;
  late final Animation<double> _overlayOpacity;

  VideoPlayerController? _videoController;
  Timer? _watchdogTimer;
  bool _videoReady = false;
  bool _revealVideo = false;
  bool _fadingOut = false;
  bool _done = false;
  bool _disposed = false;

  bool get _shouldPlayIntro {
    if (!widget.enabled || kIsWeb) return false;
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    if (bindingName.contains('Test')) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: _fadeOutDuration,
    );
    _overlayOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
    );
    _fadeController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted && !_done) {
        setState(() => _done = true);
        _disposeVideo();
      }
    });

    if (!_shouldPlayIntro) {
      _done = true;
      return;
    }

    unawaited(_startSequence());
  }

  String get _resolvedVideoAsset {
    final mode = AppThemeController.instance.mode;
    final isDark =
        mode == ThemeMode.dark ||
        (mode == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    return isDark ? _darkVideoAsset : _lightVideoAsset;
  }

  Future<void> _startSequence() async {
    _watchdogTimer = Timer(_watchdogTimeout, _startFadeOut);

    final controller = VideoPlayerController.asset(
      _resolvedVideoAsset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _videoController = controller;

    final delayFuture = Future<void>.delayed(_initialBlackDelay);
    var initialized = false;
    try {
      await controller.initialize();
      await controller.setLooping(false);
      await controller.setVolume(1.0);
      initialized = true;
      if (mounted && !_disposed) {
        // Pre-mount the paused first frame under the black shield so the
        // hardware texture is warm before playback begins.
        setState(() => _videoReady = true);
      }
    } catch (_) {
      initialized = false;
    }

    await delayFuture;
    if (_disposed || !mounted) return;

    if (!initialized) {
      _startFadeOut();
      return;
    }

    controller.addListener(_onVideoTick);
    try {
      await controller.play();
      if (mounted && !_disposed) {
        setState(() => _revealVideo = true);
      }
    } catch (_) {
      _startFadeOut();
    }
  }

  void _onVideoTick() {
    final controller = _videoController;
    if (controller == null || _fadingOut || _disposed) return;

    final value = controller.value;
    if (!value.isInitialized) return;

    if (!_revealVideo && value.position > Duration.zero && mounted) {
      setState(() => _revealVideo = true);
    }

    final duration = value.duration;
    if (duration > Duration.zero) {
      final fadeTrigger = duration > _fadeOutLead
          ? duration - _fadeOutLead
          : Duration.zero;
      if (value.position >= fadeTrigger ||
          value.isCompleted ||
          (!value.isPlaying && value.position >= duration)) {
        _startFadeOut();
      }
    } else if (value.isCompleted) {
      _startFadeOut();
    }
  }

  void _startFadeOut() {
    if (_fadingOut || _disposed || !mounted) return;
    _watchdogTimer?.cancel();
    setState(() => _fadingOut = true);
    _fadeController.forward();
  }

  void _disposeVideo() {
    final controller = _videoController;
    _videoController = null;
    if (controller != null) {
      controller.removeListener(_onVideoTick);
      unawaited(controller.dispose());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _watchdogTimer?.cancel();
    _disposeVideo();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;

    final controller = _videoController;
    final videoSize = controller?.value.size;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: _fadingOut,
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: FadeTransition(
                opacity: _overlayOpacity,
                child: ColoredBox(
                  color: Colors.black,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_videoReady &&
                          controller != null &&
                          videoSize != null &&
                          videoSize.width > 0 &&
                          videoSize.height > 0)
                        Opacity(
                          opacity: _revealVideo ? 1.0 : 0.0,
                          child: SizedBox.expand(
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: videoSize.width,
                                height: videoSize.height,
                                child: VideoPlayer(controller),
                              ),
                            ),
                          ),
                        ),
                      if (!_revealVideo) const ColoredBox(color: Colors.black),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
