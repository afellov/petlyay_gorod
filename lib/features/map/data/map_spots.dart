import 'package:maplibre/maplibre.dart';

class MapSpot {
  const MapSpot({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.distance,
    required this.distanceMeters,
    required this.xp,
    required this.points,
    required this.point,
    this.partner = false,
    this.checkpoints = const [],
  });

  final String id;
  final String category;
  final String title;
  final String subtitle;
  final String distance;
  final int distanceMeters;
  final String xp;
  final String points;
  final Geographic point;
  final bool partner;
  final List<Geographic> checkpoints;

  int get xpValue => _parseIntFromBadge(xp);
  int get pointsValue => _parseIntFromBadge(points);
  int get totalStops => checkpoints.isEmpty ? 1 : checkpoints.length;

  static int _parseIntFromBadge(String badge) {
    final digits = RegExp(r'\d+').firstMatch(badge)?.group(0);
    return digits == null ? 0 : int.tryParse(digits) ?? 0;
  }
}

const mapSpots = <MapSpot>[
  MapSpot(
    id: 'evraz',
    category: 'ЗАДАНИЯ',
    title: 'Металлургический код',
    subtitle: 'Пройди маршрут по достопримечательностям Евраза',
    distance: '1 км',
    distanceMeters: 1000,
    xp: '+100 XP',
    points: '+150 Б.',
    point: Geographic(lon: 87.1361, lat: 53.7575),
  ),
  MapSpot(
    id: 'steel_city',
    category: 'ЗАДАНИЯ',
    title: 'Стальной характер города',
    subtitle: 'Разгадайте, как строительство комбината изменило Новокузнецк',
    distance: '1.2 км',
    distanceMeters: 1200,
    xp: '+100 XP',
    points: '+150 Б.',
    point: Geographic(lon: 87.1292, lat: 53.7571),
    checkpoints: [
      Geographic(lon: 87.1245, lat: 53.7582),
      Geographic(lon: 87.1292, lat: 53.7571),
      Geographic(lon: 87.1361, lat: 53.7575),
    ],
  ),
  MapSpot(
    id: 'writer',
    category: 'ЗАДАНИЯ',
    title: 'По следам великого писателя',
    subtitle: 'Старый Кузнецк и дом-музей Ф.М. Достоевского',
    distance: '2.4 км',
    distanceMeters: 2400,
    xp: '+100 XP',
    points: '+0 Б.',
    point: Geographic(lon: 87.1774, lat: 53.7676),
    checkpoints: [
      Geographic(lon: 87.1682, lat: 53.7652),
      Geographic(lon: 87.1774, lat: 53.7676),
    ],
  ),
  MapSpot(
    id: 'poet',
    category: 'ЗАДАНИЯ',
    title: 'Город, воспетый поэтом',
    subtitle: 'Пройдите по центру и соберите строки Маяковского',
    distance: '850 м',
    distanceMeters: 850,
    xp: '+90 XP',
    points: '+95 Б.',
    point: Geographic(lon: 87.1211, lat: 53.7559),
    checkpoints: [
      Geographic(lon: 87.1165, lat: 53.7556),
      Geographic(lon: 87.1211, lat: 53.7559),
      Geographic(lon: 87.1268, lat: 53.7547),
    ],
  ),
  MapSpot(
    id: 'fortress',
    category: 'ЗАДАНИЯ',
    title: 'Кузнецкая крепость',
    subtitle: 'Познакомься с историей южного форпоста Кузбасса',
    distance: '1.8 км',
    distanceMeters: 1800,
    xp: '+120 XP',
    points: '+180 Б.',
    point: Geographic(lon: 87.1812, lat: 53.7689),
    checkpoints: [
      Geographic(lon: 87.1765, lat: 53.7679),
      Geographic(lon: 87.1812, lat: 53.7689),
    ],
  ),
  MapSpot(
    id: 'surf',
    category: 'ПАРТНЁРЫ',
    title: 'Surf Coffee',
    subtitle: 'Скидка 20% и +70 баллов за покупку кофе',
    distance: '450 м',
    distanceMeters: 450,
    xp: '+40 XP',
    points: '+70 Б.',
    point: Geographic(lon: 87.1165, lat: 53.7556),
    partner: true,
  ),
  MapSpot(
    id: 'bardak',
    category: 'ПАРТНЁРЫ',
    title: 'Бардак',
    subtitle: 'Выполни задание партнёра и получи +90 баллов',
    distance: '650 м',
    distanceMeters: 650,
    xp: '+50 XP',
    points: '+90 Б.',
    point: Geographic(lon: 87.1249, lat: 53.7528),
    partner: true,
  ),
  MapSpot(
    id: 'museum',
    category: 'ПАРТНЁРЫ',
    title: 'Краеведческий музей',
    subtitle: 'Сад Металлургов и выставка истории Новокузнецка',
    distance: '900 м',
    distanceMeters: 900,
    xp: '+80 XP',
    points: '+100 Б.',
    point: Geographic(lon: 87.1112, lat: 53.7611),
    partner: true,
  ),
];

MapSpot findMapSpotById(String id) => mapSpots.firstWhere(
  (s) => s.id == id,
  orElse: () => mapSpots.first,
);

Map<String, Object?> buildSpotsClusterGeoJson(List<MapSpot> spots) => {
  'type': 'FeatureCollection',
  'features': [
    for (final spot in spots)
      {
        'type': 'Feature',
        'properties': {
          'id': spot.id,
          'title': spot.title,
          'partner': spot.partner,
        },
        'geometry': {
          'type': 'Point',
          'coordinates': [spot.point.lon, spot.point.lat],
        },
      },
  ],
};
