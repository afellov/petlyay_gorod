import 'package:flutter/material.dart';
import 'package:walk_city/features/mini_game/models/game_models.dart';

class QrModal extends StatefulWidget {
  const QrModal({
    super.key,
    required this.object,
    required this.onClaim,
    required this.onClose,
  });

  final WorldObject object;
  final VoidCallback onClaim;
  final VoidCallback onClose;

  @override
  State<QrModal> createState() => _QrModalState();
}

class _QrModalState extends State<QrModal> with SingleTickerProviderStateMixin {
  late final AnimationController _beam;

  @override
  void initState() {
    super.initState();
    _beam = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _beam.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xCC0E0A11),
      child: Center(
        child: Container(
          width: 290,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1521),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDC3978), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFFDC3978), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.object.qrCode ?? 'QR-BONUS',
                      style: const TextStyle(
                        fontFamily: 'UNCAGE',
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, color: Colors.white54, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 152,
                height: 152,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.qr_code_2_rounded, size: 128, color: Color(0xFF140F17)),
                    ),
                    AnimatedBuilder(
                      animation: _beam,
                      builder: (_, _) => Positioned(
                        top: 10 + _beam.value * 128,
                        left: 6,
                        right: 6,
                        child: Container(height: 2.5, color: const Color(0xFFDC3978)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: widget.onClaim,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC3978),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    'ЗАБРАТЬ +${widget.object.qrPoints}',
                    style: const TextStyle(fontFamily: 'UNCAGE', fontSize: 13),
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
