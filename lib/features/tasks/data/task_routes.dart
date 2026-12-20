import 'package:flutter/material.dart';

class RoutePreview {
  const RoutePreview(
    this.spotId,
    this.title,
    this.summary,
    this.difficulty,
    this.difficultyColor,
    this.rewards, {
    this.venue,
    this.asset,
    this.favorite = false,
  });

  final String spotId;
  final String title;
  final String summary;
  final String difficulty;
  final Color difficultyColor;
  final List<String> rewards;
  final String? venue;
  final String? asset;
  final bool favorite;
}

const figmaTaskRoutes = <RoutePreview>[
  RoutePreview(
    'steel_city',
    'Стальной характер города',
    'Разгадайте, как строительство комбината изменило Новокузнецк.',
    'Средний',
    Color(0xFFD98200),
    ['+100 XP', '+150 Б.'],
    venue: 'бардак',
    asset: 'assets/images/tasks/steel_city.png',
  ),
  RoutePreview(
    'writer',
    'По следам великого писателя',
    'Пройдите по старой части города и раскройте историю его жизни в Кузнецке',
    'Легкий',
    Color(0xFF15B300),
    ['+100 XP'],
    favorite: true,
    asset: 'assets/images/tasks/writer.png',
  ),
  RoutePreview(
    'poet',
    'Город, воспетый поэтом',
    'Пройдите по центру и соберите знаменитые строки Маяковского о городе.',
    'Сложный',
    Color(0xFFD90000),
    ['+90 XP', '+95 Б.'],
    venue: 'surf coffee',
    asset: 'assets/images/tasks/poet.png',
  ),
];
