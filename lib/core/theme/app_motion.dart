import 'package:flutter/material.dart';

/// Unified Motion System for the entire application.
///
/// Calm, deliberate pacing without abrupt snaps or overlapping screens:
/// - **Screen & tab arrivals** clear the outgoing layer cleanly first and
///   let the incoming screen emerge softly with subtle lift & scale.
/// - **Spatial expansions** synchronize height and visibility in one continuous
///   timeline so content never squishes or gets sheared off mid-motion.
abstract final class AppMotion {
  // Micro-interaction & press feedback
  static const Duration pressDown = Duration(milliseconds: 90);
  static const Duration pressRelease = Duration(milliseconds: 220);

  // Semantic durations (Telegram-smooth & responsive without sluggishness)
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration tabSwitch = Duration(milliseconds: 280);
  static const Duration overlayIn = Duration(milliseconds: 300);
  static const Duration overlayOut = Duration(milliseconds: 250);
  static const Duration expand = Duration(milliseconds: 440);
  static const Duration collapse = Duration(milliseconds: 370);
  static const Duration sheetIn = Duration(milliseconds: 340);
  static const Duration sheetOut = Duration(milliseconds: 260);
  static const Duration dialogIn = Duration(milliseconds: 280);
  static const Duration dialogOut = Duration(milliseconds: 210);
  static const Duration toastIn = Duration(milliseconds: 250);
  static const Duration toastOut = Duration(milliseconds: 200);
  static const Duration pageSlide = Duration(milliseconds: 300);
  static const Duration themeWave = Duration(milliseconds: 420);

  // Silky deceleration / acceleration curves (no harsh snaps)
  static const Curve enter = Cubic(0.16, 1.0, 0.30, 1.0);
  static const Curve exit = Cubic(0.32, 0.0, 0.67, 0.20);
  static const Curve emphasized = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve standard = Cubic(0.25, 0.1, 0.25, 1.0);

  // Non-overlapping screen-emergence intervals: outgoing leaves cleanly before
  // incoming appears so screens never pile on top of each other.
  static const Interval exitFadeInterval = Interval(
    0.0,
    0.34,
    curve: Curves.easeOutCubic,
  );
  static const Interval enterFadeInterval = Interval(
    0.26,
    0.86,
    curve: Curves.easeOutCubic,
  );
  static const Interval enterMoveInterval = Interval(
    0.24,
    1.0,
    curve: enter,
  );

  // Spatial Springs (used for physical drag-to-dismiss sheets/lightboxes)
  static final SpringDescription spatialFast =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 480.0,
        ratio: 0.94,
      );

  static final SpringDescription spatialDefault =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 320.0,
        ratio: 0.95,
      );

  static final SpringDescription spatialGentle =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 240.0,
        ratio: 0.97,
      );

  // Compatibility aliases used across navigation controls
  static const SpringDescription snappySpring = SpringDescription(
    mass: 1.0,
    stiffness: 340.0,
    damping: 33.0,
  );

  static const SpringDescription gentleSpring = SpringDescription(
    mass: 1.0,
    stiffness: 240.0,
    damping: 29.0,
  );

  /// Computes a bounded stagger delay so lists feel choreographed without lag.
  static Duration stagger(int index, {int maxItems = 4, int stepMs = 42}) {
    final clamped = index.clamp(0, maxItems);
    return Duration(milliseconds: clamped * stepMs);
  }
}
