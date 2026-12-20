import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';
import 'package:walk_city/core/theme/app_assets.dart';

/// Цветовые акценты рабочей области «ЕВРАЗ» из Фигмы.
abstract final class EvrazColors {
  static const yellow = Color(0xFFFFBF2A);
  static const orange = Color(0xFFED7817);
  static const red = Color(0xFFE32112);
  static const progressRed = Color(0xFFE22112);
  static const coral = Color(0xFFF18863);
  static const amber = Color(0xFFFDD58B);
  static const lilacPill = Color(0xFFB47DB6);
  static const distanceGreen = Color(0xFF15B300);
  static const distanceText = Color(0xFF4A8F40);
}

class EvrazWaypoint {
  const EvrazWaypoint({
    required this.id,
    required this.title,
    required this.place,
    required this.photo,
    required this.point,
  });

  final String id;
  final String title;
  final String place;
  final String photo;
  final Geographic point;
}

const evrazWaypoints = <EvrazWaypoint>[
  EvrazWaypoint(
    id: 'evraz_sad',
    title: 'Сад Металлургов',
    place: 'Краеведческий музей',
    photo: AppAssets.evrazSadMetallurgov,
    point: Geographic(lon: 87.1292, lat: 53.7571),
  ),
  EvrazWaypoint(
    id: 'evraz_museum',
    title: 'Краеведческий музей',
    place: 'Пр. Пионерский, 24',
    photo: 'assets/images/home/afisha_lecture.png',
    point: Geographic(lon: 87.1190, lat: 53.7586),
  ),
  EvrazWaypoint(
    id: 'evraz_kmk',
    title: 'Дворец культуры ЕВРАЗ',
    place: 'Пр. Металлургов, 20',
    photo: 'assets/images/tasks/steel_city.png',
    point: Geographic(lon: 87.1361, lat: 53.7575),
  ),
  EvrazWaypoint(
    id: 'evraz_boulevard',
    title: 'Бульвар Героев',
    place: 'Пр. Октябрьский',
    photo: 'assets/images/home/afisha_walk.png',
    point: Geographic(lon: 87.1398, lat: 53.7604),
  ),
  EvrazWaypoint(
    id: 'evraz_fortress',
    title: 'Кузнецкий индустриальный узел',
    place: 'Советская площадь',
    photo: AppAssets.legendFortress,
    point: Geographic(lon: 87.1434, lat: 53.7549),
  ),
];
