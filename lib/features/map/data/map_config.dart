//ignore_for_file: constant_identifier_names

import 'package:maplibre/maplibre.dart';

/// Tunable constants for the Novokuznetsk 3D map, LOD clustering,
/// bounding limits, and Blink-style right-edge swipe zoom physics.
abstract final class MapConfig {
  static const double MIN_ZOOM = 10.6;
  static const double MAX_ZOOM = 18.2;

  /// Exponential spring damping applied after zoom gesture release.
  static const double ZOOM_DAMPING = 7.0;

  /// Responsive side-swipe zoom sensitivity matching Blink video feel.
  static const double SIDE_ZOOM_SENSITIVITY = 0.026;

  /// Pixel radius for native MapLibre GeoJSON point clustering at mid-zoom.
  static const double CLUSTER_RADIUS = 56.0;

  /// Initial 3D city view centered on Novokuznetsk.
  static const double INITIAL_ZOOM = 15.2;
  static const double INITIAL_PITCH = 54.0;
  static const double INITIAL_BEARING = -14.0;
  static const double MAX_PITCH = 60.0;

  /// Dynamic pitch transitions smoothly from 0° at city overview to 3D at street zoom.
  static const double PITCH_FADE_START_ZOOM = 16.0;
  static const double PITCH_FADE_END_ZOOM = 13.0;

  /// LOD threshold for showing full interactive pins vs cluster bubbles.
  static const double DETAIL_PIN_ZOOM = 13.4;

  /// Invisible vertical zoom hit strip along the right edge (logical pixels).
  static const double SIDE_SWIPE_STRIP_WIDTH = 42.0;

  /// Strict Novokuznetsk metro bounds so panning stays within city/region.
  static const GeoBox NOVOKUZNETSK_BOUNDS = GeoBox(
    west: 86.78,
    south: 53.58,
    east: 87.52,
    north: 53.96,
  );
}
