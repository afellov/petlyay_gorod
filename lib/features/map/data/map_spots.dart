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
    id: 'fortress',
    category: 'ЗАДАНИЯ',
    title: 'Кузнецкая крепость',
    subtitle: 'Познакомься с историей южного форпоста Кузбасса',
    distance: '1.8 км',
    distanceMeters: 1800,
    xp: '+120 XP',
    points: '+180 Б.',
    point: Geographic(lon: 87.1812, lat: 53.7689),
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
