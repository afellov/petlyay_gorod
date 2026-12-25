import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/features/mini_game/models/game_models.dart';
import 'package:walk_city/features/mini_game/state/game_controller.dart';

/// WalkCity-styled diegetic world hints, dust/sparkle particles, and speech bubbles.
class WorldOverlayPainter extends CustomPainter {
  WorldOverlayPainter({required this.controller}) : super(repaint: controller);

  final CatGameController controller;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = controller.elapsed;
    final v = controller.venue;

    if (!controller.isInside) {
      final doorX = v.doorXFrac * w;
      final doorY = v.roadGroundYFrac * h - h * 0.25 + math.sin(t * 3.8) * 2.5;
      _drawPromptTag(
        canvas,
        Offset(doorX, doorY),
        controller.isNearDoor ? 'ВОЙТИ' : v.name.toUpperCase(),
        highlight: controller.isNearDoor,
      );
      if (controller.venueIndex + 1 < 3) {
        _drawPromptTag(
          canvas,
          Offset(w * 0.94, v.roadGroundYFrac * h - 18),
          '→',
          highlight: controller.catX > 0.85,
        );
      }
      if (controller.venueIndex > 0) {
        _drawPromptTag(
          canvas,
          Offset(w * 0.06, v.roadGroundYFrac * h - 18),
          '←',
          highlight: controller.catX < 0.15,
        );
      }
    } else {
      _drawPromptTag(
        canvas,
        Offset(w * 0.075, v.interiorFloorYFrac * h - h * 0.28),
        '← ВЫХОД',
        highlight: controller.catX <= 0.09,
      );

      final near = controller.nearbyObject;
      for (final obj in v.objects) {
        final opened = controller.openedIds.contains(obj.id);
        final scanned = controller.scannedQrIds.contains(obj.id);
        if (scanned) continue;

        final rect = Rect.fromLTWH(
          obj.rectFrac.left * w,
          obj.rectFrac.top * h,
          obj.rectFrac.width * w,
          obj.rectFrac.height * h,
        );
        final isNear = near?.id == obj.id;
        final isQr = obj.kind == WorldObjectKind.qr;

        if (isNear || isQr || (obj.kind == WorldObjectKind.drawer && !opened)) {
          final locked = obj.requiredItemId != null &&
              !opened &&
              !controller.inventory.contains(obj.requiredItemId);
          final label = isNear
              ? (locked ? 'ЗАКРЫТО' : obj.promptLabel.toUpperCase())
              : isQr
              ? 'QR'
              : obj.promptLabel.toUpperCase();
          _drawPromptTag(
            canvas,
            Offset(rect.center.dx, rect.top - 12),
            label,
            highlight: isNear || (isQr && obj.requiresObjectId != null && controller.openedIds.contains(obj.requiresObjectId)),
          );
        }
      }
    }

    for (final p in controller.particles) {
      final a = (p.life / p.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(p.xFrac * w, p.yFrac * h),
        p.size * a,
        Paint()..color = p.color.withValues(alpha: a),
      );
    }

    final bubble = controller.bubble;
    if (bubble != null) {
      final a = (bubble.life.clamp(0.0, 0.35) / 0.35).clamp(0.0, 1.0);
      _drawBubble(canvas, Offset(bubble.xFrac * w, bubble.yFrac * h - 22), bubble.text, a);
    }

    if (controller.transitionAlpha > 0.01) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Color.fromRGBO(20, 15, 23, controller.transitionAlpha),
      );
    }
  }

  void _drawPromptTag(
    Canvas canvas,
    Offset center,
    String text, {
    required bool highlight,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'UNCAGE',
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: tp.width + 14, height: tp.height + 8),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = highlight ? const Color(0xF0DC3978) : const Color(0xD818121D),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = highlight ? const Color(0xFFFF88B7) : const Color(0x45FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  void _drawBubble(Canvas canvas, Offset anchor, String text, double alpha) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Arial',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Colors.white.withValues(alpha: alpha),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 190);
    final bw = tp.width + 16;
    final bh = tp.height + 10;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(anchor.dx, anchor.dy - bh / 2), width: bw, height: bh),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, Paint()..color = const Color(0xEE18121D).withValues(alpha: 0.94 * alpha));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFDC3978).withValues(alpha: 0.9 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    tp.paint(canvas, Offset(anchor.dx - tp.width / 2, anchor.dy - bh / 2 - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant WorldOverlayPainter oldDelegate) => true;
}
