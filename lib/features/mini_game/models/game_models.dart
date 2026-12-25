import 'package:flutter/material.dart';

enum SceneKind { road, interior }

enum WorldObjectKind { drawer, cabinet, chest, jukebox, pot, npc, qr }

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

class WorldObject {
  const WorldObject({
    required this.id,
    required this.rectFrac,
    required this.promptLabel,
    required this.kind,
    this.requiredItemId,
    this.grantsItemId,
    this.requiresObjectId,
    this.spawnsCoin = false,
    this.bubbleOpenText,
    this.bubbleLockedText,
    this.qrCode,
    this.qrPoints = 0,
  });

  final String id;
  final Rect rectFrac;
  final String promptLabel;
  final WorldObjectKind kind;
  final String? requiredItemId;
  final String? grantsItemId;
  final String? requiresObjectId;
  final bool spawnsCoin;
  final String? bubbleOpenText;
  final String? bubbleLockedText;
  final String? qrCode;
  final int qrPoints;
}

class VenueScene {
  const VenueScene({
    required this.index,
    required this.id,
    required this.name,
    required this.street,
    required this.roadAsset,
    this.roadNightAsset,
    required this.interiorAsset,
    required this.roadGroundYFrac,
    required this.interiorFloorYFrac,
    required this.doorXFrac,
    required this.objects,
    required this.totalHiddenCoins,
  });

  final int index;
  final String id;
  final String name;
  final String street;
  final String roadAsset;
  final String? roadNightAsset;
  final String interiorAsset;
  final double roadGroundYFrac;
  final double interiorFloorYFrac;
  final double doorXFrac;
  final List<WorldObject> objects;
  final int totalHiddenCoins;
}

/// Physical coin that pops out in an arc from an opened drawer/cabinet/chest.
class PoppingCoin {
  PoppingCoin({
    required this.id,
    required this.xFrac,
    required this.yFrac,
    required this.vx,
    required this.vy,
    required this.floorYFrac,
    this.collected = false,
    this.age = 0.0,
  });

  final String id;
  double xFrac;
  double yFrac;
  double vx;
  double vy;
  final double floorYFrac;
  bool collected;
  double age;
}

class Particle {
  Particle({
    required this.xFrac,
    required this.yFrac,
    required this.vx,
    required this.vy,
    required this.life,
    required this.maxLife,
    required this.color,
    required this.size,
  });

  double xFrac;
  double yFrac;
  double vx;
  double vy;
  double life;
  final double maxLife;
  final Color color;
  final double size;
}

class FlyingPickup {
  FlyingPickup({
    required this.startX,
    required this.startY,
    required this.icon,
    required this.color,
    required this.progress,
  });

  final double startX;
  final double startY;
  final IconData icon;
  final Color color;
  double progress;
}

class SpeechBubble {
  SpeechBubble({
    required this.xFrac,
    required this.yFrac,
    required this.text,
    required this.life,
  });

  final double xFrac;
  final double yFrac;
  final String text;
  double life;
}
