import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/features/mini_game/models/game_models.dart';

/// Crisp 32-bit pixel-art interactive furniture sprites grounded on the real floor.
/// Keeps consistent FRONT perspective when the nightstand drawer slides open!
class AnimatedFurnitureLayer extends StatelessWidget {
  const AnimatedFurnitureLayer({
    super.key,
    required this.objects,
    required this.openedIds,
    required this.openAnim,
    required this.shakeAnim,
    required this.elapsed,
    required this.worldWidth,
    required this.worldHeight,
    required this.onTapObject,
  });

  final List<WorldObject> objects;
  final Set<String> openedIds;
  final Map<String, double> openAnim;
  final Map<String, double> shakeAnim;
  final double elapsed;
  final double worldWidth;
  final double worldHeight;
  final ValueChanged<WorldObject> onTapObject;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (final obj in objects)
          if (obj.kind == WorldObjectKind.drawer ||
              obj.kind == WorldObjectKind.cabinet ||
              obj.kind == WorldObjectKind.chest ||
              obj.kind == WorldObjectKind.jukebox ||
              obj.kind == WorldObjectKind.pot)
            _buildProp(obj),
      ],
    );
  }

  Widget _buildProp(WorldObject obj) {
    final opened = openedIds.contains(obj.id);
    final t = openAnim[obj.id] ?? (opened ? 1.0 : 0.0);
    final shakeTime = shakeAnim[obj.id] ?? 0.0;
    final shakeDx = shakeTime > 0 ? math.sin(shakeTime * 55) * 4.0 : 0.0;

    final String asset;
    switch (obj.kind) {
      case WorldObjectKind.drawer:
        // ALWAYS keep same front perspective — no jump to isometric!
        asset = 'assets/images/game/props/nightstand_closed.png';
      case WorldObjectKind.cabinet:
        asset = 'assets/images/game/props/cabinet_closed.png';
      case WorldObjectKind.chest:
        asset = opened
            ? 'assets/images/game/props/chest_open.png'
            : 'assets/images/game/props/chest_closed.png';
      case WorldObjectKind.jukebox:
        asset = 'assets/images/game/props/jukebox.png';
      case WorldObjectKind.pot:
        asset = 'assets/images/game/props/plant_pot.png';
      default:
        return const SizedBox.shrink();
    }

    final bounce = (t > 0 && t < 1) ? 1.0 + math.sin(t * math.pi) * 0.06 : 1.0;
    final potTilt = (obj.kind == WorldObjectKind.pot && t > 0 && t < 1)
        ? math.sin(t * math.pi * 2) * 0.05
        : 0.0;
    final glowActive = opened &&
        (obj.kind == WorldObjectKind.jukebox ||
            obj.kind == WorldObjectKind.cabinet ||
            obj.kind == WorldObjectKind.drawer);

    return Positioned(
      left: obj.rectFrac.left * worldWidth + shakeDx,
      top: obj.rectFrac.top * worldHeight,
      width: obj.rectFrac.width * worldWidth,
      height: obj.rectFrac.height * worldHeight,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTapObject(obj),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.identity()
            ..rotateZ(potTilt)
            ..scaleByDouble(bounce, bounce, 1.0, 1.0),
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.bottomCenter,
            children: [
              // Contact shadow grounding furniture firmly on floor
              Positioned(
                left: 6,
                right: 6,
                bottom: 0,
                height: 9,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x66000000),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Image.asset(
                asset,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                gaplessPlayback: true,
                filterQuality: FilterQuality.high,
              ),
              // Same-perspective open drawer golden shimmer overlay for nightstand!
              if (obj.kind == WorldObjectKind.drawer && opened)
                Positioned(
                  left: obj.rectFrac.width * worldWidth * 0.18,
                  right: obj.rectFrac.width * worldWidth * 0.18,
                  top: obj.rectFrac.height * worldHeight * 0.30,
                  height: obj.rectFrac.height * worldHeight * 0.17,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A0D06),
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(
                        color: const Color(0xFFFFCA28).withValues(alpha: 0.85),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x77FFCA28),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              if (glowActive)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: (obj.kind == WorldObjectKind.jukebox
                                    ? const Color(0xFFDC3978)
                                    : const Color(0xFFFFCA28))
                                .withValues(
                                  alpha: 0.18 + 0.10 * math.sin(elapsed * 5),
                                ),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
