import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/features/mini_game/data/venues.dart';
import 'package:walk_city/features/mini_game/models/game_models.dart';

class CatGameController extends ChangeNotifier {
  SceneKind scene = SceneKind.road;
  int venueIndex = 0;

  double catX = 0.14;
  double catYOffset = 0.0;
  double vx = 0.0;
  double vy = 0.0;
  bool facingRight = true;
  bool onGround = true;

  double joyX = 0.0;
  double keyDir = 0.0;

  double elapsed = 0.0;
  double dustTimer = 0.0;
  double transitionAlpha = 0.0;
  double squashX = 1.0;
  double squashY = 1.0;

  final List<String> inventory = [];
  final Set<String> openedIds = {};
  final Set<String> scannedQrIds = {};
  final Map<String, double> openAnim = {}; // 0 -> 1 smooth open animation
  final Map<String, double> shakeAnim = {}; // locked wiggle timer
  final List<PoppingCoin> poppingCoins = [];
  final List<Particle> particles = [];
  final List<FlyingPickup> pickups = [];

  SpeechBubble? bubble;
  WorldObject? activeQr;
  int totalScore = 0;
  int coinsCollectedCount = 0;

  VenueScene get venue => kVenues[venueIndex];
  bool get isInside => scene == SceneKind.interior;
  double get floorY => isInside ? venue.interiorFloorYFrac : venue.roadGroundYFrac;

  bool get isNearDoor =>
      scene == SceneKind.road && (catX - venue.doorXFrac).abs() <= 0.10;

  WorldObject? get nearbyObject {
    if (!isInside) return null;
    WorldObject? closest;
    var best = 0.14;
    for (final obj in venue.objects) {
      if (scannedQrIds.contains(obj.id)) continue;
      final d = (catX - obj.rectFrac.center.dx).abs();
      if (d < best) {
        best = d;
        closest = obj;
      }
    }
    return closest;
  }

  String? get actionPrompt {
    if (isNearDoor) return 'Войти';
    if (isInside && catX <= 0.09) return 'Выйти';
    final obj = nearbyObject;
    if (obj != null) return obj.promptLabel;
    return null;
  }

  void setJoystick(double dx) => joyX = dx.clamp(-1.0, 1.0);

  void jump() {
    if (!onGround) return;
    vy = -0.58;
    onGround = false;
    squashX = 0.87;
    squashY = 1.16;
    _spawnDust(catX, floorY, count: 6);
  }

  void switchVenue(int idx) {
    if (idx < 0 || idx >= kVenues.length) return;
    venueIndex = idx;
    scene = SceneKind.road;
    catX = 0.14;
    catYOffset = 0.0;
    vx = 0;
    vy = 0;
    onGround = true;
    bubble = null;
    activeQr = null;
    poppingCoins.clear();
    transitionAlpha = 0.72;
    notifyListeners();
  }

  void interact() {
    if (scene == SceneKind.road) {
      if (isNearDoor) {
        scene = SceneKind.interior;
        catX = 0.13;
        catYOffset = 0.0;
        vx = 0;
        vy = 0;
        onGround = true;
        facingRight = true;
        transitionAlpha = 0.80;
        bubble = null;
        poppingCoins.clear();
        notifyListeners();
      } else if (catX >= 0.86 && venueIndex + 1 < kVenues.length) {
        switchVenue(venueIndex + 1);
      }
      return;
    }

    if (catX <= 0.09) {
      scene = SceneKind.road;
      catX = venue.doorXFrac;
      catYOffset = 0.0;
      transitionAlpha = 0.72;
      bubble = null;
      poppingCoins.clear();
      notifyListeners();
      return;
    }

    final obj = nearbyObject;
    if (obj != null) interactWith(obj);
  }

  void tapWorldObject(double xFrac, double yFrac) {
    if (!isInside) {
      if ((xFrac - venue.doorXFrac).abs() <= 0.11) {
        catX = venue.doorXFrac;
        interact();
      }
      return;
    }
    // Check popping coins first so player can grab them directly OR walk over them
    for (final c in poppingCoins) {
      if (c.collected) continue;
      if ((xFrac - c.xFrac).abs() < 0.05 && (yFrac - c.yFrac).abs() < 0.08) {
        _collectPoppingCoin(c);
        return;
      }
    }
    for (final obj in venue.objects) {
      if (obj.rectFrac.inflate(0.02).contains(Offset(xFrac, yFrac))) {
        interactWith(obj);
        return;
      }
    }
  }

  void interactWith(WorldObject obj) {
    if (obj.kind == WorldObjectKind.qr) {
      if (obj.requiresObjectId != null && !openedIds.contains(obj.requiresObjectId)) {
        _wiggle(obj.id);
        _say(obj.rectFrac.center.dx, obj.rectFrac.top, obj.bubbleLockedText ?? 'Закрыто!');
        return;
      }
      if (!scannedQrIds.contains(obj.id)) {
        activeQr = obj;
        notifyListeners();
      }
      return;
    }

    if (openedIds.contains(obj.id)) {
      if (obj.kind == WorldObjectKind.npc) {
        _say(obj.rectFrac.center.dx, obj.rectFrac.top, obj.bubbleOpenText ?? 'Удачи!');
      } else {
        // Gentle rattle on already-opened drawer/cabinet
        _wiggle(obj.id);
      }
      return;
    }

    if (obj.requiredItemId != null && !inventory.contains(obj.requiredItemId)) {
      _wiggle(obj.id);
      _say(obj.rectFrac.center.dx, obj.rectFrac.top, obj.bubbleLockedText ?? 'Нужен ключ!');
      return;
    }

    // OPEN the drawer / cabinet / chest / jukebox / pot!
    openedIds.add(obj.id);
    openAnim[obj.id] = 0.01;
    if (obj.requiredItemId != null) inventory.remove(obj.requiredItemId);

    if (obj.spawnsCoin) {
      final dir = obj.rectFrac.center.dx > 0.72 ? -1.0 : 1.0;
      poppingCoins.add(
        PoppingCoin(
          id: 'coin_${obj.id}',
          xFrac: obj.rectFrac.center.dx,
          yFrac: obj.rectFrac.top + obj.rectFrac.height * 0.25,
          vx: dir * (0.06 + math.Random().nextDouble() * 0.04),
          vy: -0.46,
          floorYFrac: floorY - 0.035,
        ),
      );
    }

    if (obj.grantsItemId != null) {
      inventory.add(obj.grantsItemId!);
      final item = kItems[obj.grantsItemId]!;
      pickups.add(
        FlyingPickup(
          startX: obj.rectFrac.center.dx,
          startY: obj.rectFrac.center.dy,
          icon: item.icon,
          color: item.color,
          progress: 0.0,
        ),
      );
    }

    _spawnSparkles(obj.rectFrac.center.dx, obj.rectFrac.center.dy, const Color(0xFFFFCA28), count: 16);
    if (obj.bubbleOpenText != null) {
      _say(obj.rectFrac.center.dx, obj.rectFrac.top, obj.bubbleOpenText!);
    }
    notifyListeners();
  }

  void claimQr() {
    final qr = activeQr;
    if (qr == null) return;
    scannedQrIds.add(qr.id);
    openedIds.add(qr.id);
    totalScore += qr.qrPoints;
    activeQr = null;
    _spawnSparkles(qr.rectFrac.center.dx, qr.rectFrac.center.dy, const Color(0xFF34D399), count: 22);
    _say(qr.rectFrac.center.dx, qr.rectFrac.top, '+${qr.qrPoints} ⭐');
    notifyListeners();
  }

  void closeQr() {
    activeQr = null;
    notifyListeners();
  }

  void _collectPoppingCoin(PoppingCoin c) {
    c.collected = true;
    totalScore += 10;
    coinsCollectedCount++;
    _spawnSparkles(c.xFrac, c.yFrac, const Color(0xFFFFCA28), count: 14);
    notifyListeners();
  }

  void _wiggle(String id) {
    shakeAnim[id] = 0.32;
    notifyListeners();
  }

  void _say(double x, double y, String text) {
    bubble = SpeechBubble(
      xFrac: x.clamp(0.18, 0.82),
      yFrac: y.clamp(0.18, 0.65),
      text: text,
      life: 2.5,
    );
    notifyListeners();
  }

  void _spawnDust(double x, double y, {int count = 4}) {
    final rng = math.Random();
    for (var i = 0; i < count; i++) {
      particles.add(
        Particle(
          xFrac: x + (rng.nextDouble() - 0.5) * 0.025,
          yFrac: y,
          vx: (rng.nextDouble() - 0.5) * 0.05,
          vy: -0.02 - rng.nextDouble() * 0.04,
          life: 0.34,
          maxLife: 0.34,
          color: const Color(0xBBE8DCE5),
          size: 3.0 + rng.nextDouble() * 2.5,
        ),
      );
    }
  }

  void _spawnSparkles(double x, double y, Color color, {int count = 10}) {
    final rng = math.Random();
    for (var i = 0; i < count; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final sp = 0.06 + rng.nextDouble() * 0.14;
      particles.add(
        Particle(
          xFrac: x,
          yFrac: y,
          vx: math.cos(a) * sp,
          vy: math.sin(a) * sp - 0.09,
          life: 0.65,
          maxLife: 0.65,
          color: color,
          size: 3.8 + rng.nextDouble() * 3.0,
        ),
      );
    }
  }

  void step(double rawDt) {
    final dt = rawDt.clamp(0.0, 0.05);
    elapsed += dt;
    if (transitionAlpha > 0) transitionAlpha = math.max(0, transitionAlpha - dt * 2.4);

    squashX += (1.0 - squashX) * math.min(1.0, dt * 12);
    squashY += (1.0 - squashY) * math.min(1.0, dt * 12);

    final input = (joyX.abs() > 0.08 ? joyX : keyDir).clamp(-1.0, 1.0);
    if (input.abs() > 0.05) {
      facingRight = input > 0;
      vx = input * (isInside ? 0.24 : 0.26);
      dustTimer -= dt;
      if (onGround && dustTimer <= 0) {
        dustTimer = 0.22;
        _spawnDust(catX, floorY, count: 2);
      }
    } else {
      vx *= math.pow(0.001, dt).toDouble();
      if (vx.abs() < 0.01) vx = 0;
    }

    catX = (catX + vx * dt).clamp(0.04, 0.96);

    if (!onGround) {
      vy += 2.0 * dt;
      catYOffset += vy * dt;
      if (catYOffset >= 0) {
        catYOffset = 0;
        vy = 0;
        onGround = true;
        squashX = 1.15;
        squashY = 0.86;
        _spawnDust(catX, floorY, count: 5);
      }
    }

    if (!isInside) {
      if (catX >= 0.95 && venueIndex + 1 < kVenues.length) {
        switchVenue(venueIndex + 1);
      } else if (catX <= 0.05 && venueIndex > 0) {
        switchVenue(venueIndex - 1);
      }
    }

    // Smooth open progress for drawers, cabinets, chests, jukebox
    for (final key in openAnim.keys.toList()) {
      final v = openAnim[key]!;
      if (v < 1.0) openAnim[key] = math.min(1.0, v + dt * 2.4);
    }
    for (final key in shakeAnim.keys.toList()) {
      final v = shakeAnim[key]! - dt;
      if (v <= 0) {
        shakeAnim.remove(key);
      } else {
        shakeAnim[key] = v;
      }
    }

    // Physics for popping coins emerging out of opened furniture
    for (var i = poppingCoins.length - 1; i >= 0; i--) {
      final c = poppingCoins[i];
      if (c.collected) {
        poppingCoins.removeAt(i);
        continue;
      }
      c.age += dt;
      c.vy += 1.45 * dt;
      c.xFrac = (c.xFrac + c.vx * dt).clamp(0.06, 0.94);
      c.yFrac += c.vy * dt;
      if (c.yFrac >= c.floorYFrac) {
        c.yFrac = c.floorYFrac;
        c.vy = -c.vy * 0.42;
        c.vx *= 0.65;
        if (c.vy.abs() < 0.04) c.vy = 0;
      }
      // Auto-collect once settled or after popping up if cat is near
      if (c.age > 0.35 && (catX - c.xFrac).abs() < 0.065) {
        _collectPoppingCoin(c);
      }
    }

    for (var i = pickups.length - 1; i >= 0; i--) {
      pickups[i].progress += dt * 1.3;
      if (pickups[i].progress >= 1.0) pickups.removeAt(i);
    }
    for (var i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        particles.removeAt(i);
        continue;
      }
      p.xFrac += p.vx * dt;
      p.yFrac += p.vy * dt;
      p.vy += 0.30 * dt;
    }
    if (bubble != null) {
      bubble!.life -= dt;
      if (bubble!.life <= 0) bubble = null;
    }
    notifyListeners();
  }
}
