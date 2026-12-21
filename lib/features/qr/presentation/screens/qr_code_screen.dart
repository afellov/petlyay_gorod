import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class QrCodeScreen extends StatelessWidget {
  const QrCodeScreen({
    super.key,
    required this.onBack,
    this.code = '5482',
  });

  final VoidCallback onBack;
  final String code;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final navClearance = BottomNavClearance.of(context);

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'QR-КОД'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SideRailInset(
                    child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availW = constraints.maxWidth;
                      final availH = constraints.maxHeight;
                      final isLandscape =
                          CustomBottomNavBar.isLandscapeDock(context);
                      final frameW = math.min(
                        availW,
                        isLandscape ? 760.0 : 520.0,
                      );
                      final viewportH = math.max(0.0, availH - navClearance);
                      final sx = isLandscape ? 1.0 : frameW / 440.0;
                      final rawSy = viewportH / 730.0;
                      final sy = isLandscape
                          ? 0.92
                          : math.max(rawSy, sx * 0.90);
                      final u = isLandscape ? sy : math.min(sx, sy);

                      final scrollPadBottom = navClearance + 11.0 * sy;
                      final frameLeft = (availW - frameW) * 0.5;

                      return Stack(
                        children: [
                          SingleChildScrollView(
                            padding: EdgeInsets.only(bottom: scrollPadBottom),
                            child: Center(
                              child: SizedBox(
                                width: frameW,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(height: 56.0 * sy),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 24.0 * sx,
                                      ),
                                      child: _InfoCard(
                                        sx: sx,
                                        sy: sy,
                                        u: u,
                                        badgeAsset: isDark
                                            ? AppAssets.qrPercentDark
                                            : AppAssets.qrPercentLight,
                                        title:
                                            'Покажите QR-код партнёру,\nчтобы получить скидку',
                                        body:
                                            'Если сканирование недоступно, партнёр\nможет ввести код вручную.',
                                        minHeight: 94.0 * sy,
                                        titleInsetLeft: 97.0 * sx,
                                      ),
                                    ),
                                    SizedBox(height: 30.0 * sy),
                                    Center(
                                      child: Container(
                                        width: 314.0 * sx,
                                        height: 388.0 * sy,
                                        decoration: BoxDecoration(
                                          color: visuals.card,
                                          borderRadius: BorderRadius.circular(
                                            32.0 * u,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: _pink,
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.only(
                                                top: (isDark ? 16.0 : 32.0) * sy,
                                              ),
                                              child: Container(
                                                width:
                                                    (isDark ? 268.0 : 250.0) *
                                                    u,
                                                height:
                                                    (isDark ? 268.0 : 250.0) *
                                                    u,
                                                padding: EdgeInsets.all(
                                                  isDark ? 12.0 * u : 0.0,
                                                ),
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.transparent,
                                                child: CustomPaint(
                                                  painter: _QrMatrixPainter(
                                                    data: code,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(
                                                bottom: 32.0 * sy,
                                              ),
                                              child: PressScale(
                                                onTap: () {
                                                  Clipboard.setData(
                                                    ClipboardData(text: code),
                                                  );
                                                  GlassToast.show(
                                                    context,
                                                    message:
                                                        'Код $code скопирован',
                                                    icon: Icons.copy_rounded,
                                                  );
                                                },
                                                pressedScale: 0.96,
                                                child: Container(
                                                  width: 155.0 * u,
                                                  height: 42.0 * u,
                                                  padding: EdgeInsets.only(
                                                    left: 12.0 * u,
                                                    right: 3.0 * u,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: isDark
                                                        ? const Color(
                                                            0xFF4D2739,
                                                          )
                                                        : const Color(
                                                            0xFFF7D6E3,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          50.0 * u,
                                                        ),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          'Код: $code',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontFamily: 'Arial',
                                                            fontSize: 18.0 * u,
                                                            height: 16 / 18,
                                                            letterSpacing:
                                                                18.0 * 0.03 * u,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: _pink,
                                                          ),
                                                        ),
                                                      ),
                                                      Container(
                                                        width: 36.0 * u,
                                                        height: 36.0 * u,
                                                        decoration:
                                                            BoxDecoration(
                                                              color:
                                                                  visuals.card,
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                        alignment:
                                                            Alignment.center,
                                                        child: SvgPicture.asset(
                                                          AppAssets
                                                              .qrCopySquares,
                                                          width: 28.0 * u,
                                                          height: 28.0 * u,
                                                        ),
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
                                    SizedBox(height: 12.0 * sy),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 24.0 * sx,
                                      ),
                                      child: _InfoCard(
                                        sx: sx,
                                        sy: sy,
                                        u: u,
                                        badgeAsset: isDark
                                            ? AppAssets.qrQuestionDark
                                            : AppAssets.qrQuestionLight,
                                        title: 'Как использовать?',
                                        body:
                                            '1. Откройте этот экран у партнёра при оформлении покупки.\n'
                                            '2. Партнер сканирует QR-код.\n'
                                            '3. Если сканирование недоступно - партнер может ввести код вручную.',
                                        minHeight: 139.0 * sy,
                                        titleInsetLeft: 115.0 * sx,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: frameLeft + 20.0 * sx,
                            top: 12.0 * sy,
                            child: PressScale(
                              onTap: onBack,
                              pressedScale: 0.92,
                              child: Container(
                                width: 32.0 * u,
                                height: 32.0 * u,
                                decoration: BoxDecoration(
                                  color: visuals.card,
                                  borderRadius: BorderRadius.circular(5.0 * u),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x40000000),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                alignment: const Alignment(-0.12, 0),
                                child: CustomPaint(
                                  size: Size(11.23 * u, 16.84 * u),
                                  painter: _BackChevronPainter(
                                    color: visuals.heading,
                                    strokeWidth: 2.0 * u,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.sx,
    required this.sy,
    required this.u,
    required this.badgeAsset,
    required this.title,
    required this.body,
    required this.minHeight,
    required this.titleInsetLeft,
  });

  final double sx;
  final double sy;
  final double u;
  final String badgeAsset;
  final String title;
  final String body;
  final double minHeight;
  final double titleInsetLeft;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(15.0 * u),
        boxShadow: visuals.cardShadow,
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(
            left: 1.0 * sx,
            child: Image.asset(
              badgeAsset,
              width: 92.0 * u,
              height: 94.0 * u,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              97.0 * sx,
              12.0 * sy,
              10.0 * sx,
              12.0 * sy,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: math.max(0.0, titleInsetLeft - 97.0 * sx),
                  ),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 16.0 * u,
                      height: 16 / 16,
                      letterSpacing: 16.0 * 0.03 * u,
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                ),
                SizedBox(height: 6.0 * sy),
                Text(
                  body,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: 12.0 * u,
                    height: 16 / 12,
                    letterSpacing: 12.0 * 0.03 * u,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading.withValues(alpha: 0.70),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackChevronPainter extends CustomPainter {
  const _BackChevronPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.85, size.height * 0.1)
      ..lineTo(size.width * 0.15, size.height * 0.5)
      ..lineTo(size.width * 0.85, size.height * 0.9);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BackChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

class _QrMatrixPainter extends CustomPainter {
  const _QrMatrixPainter({required this.data});

  final String data;

  static const _size = 29;

  bool _isFinder(int r, int c) {
    if (r < 7 && c < 7) return true;
    if (r < 7 && c >= _size - 7) return true;
    if (r >= _size - 7 && c < 7) return true;
    return false;
  }

  bool _isAlignment(int r, int c) {
    return r >= _size - 9 &&
        r <= _size - 5 &&
        c >= _size - 9 &&
        c <= _size - 5;
  }

  bool _moduleOn(int r, int c) {
    if (_isFinder(r, c)) return false;
    if ((r == 7 && c < 8) ||
        (c == 7 && r < 8) ||
        (r == 7 && c >= _size - 8) ||
        (c == _size - 8 && r < 8) ||
        (r == _size - 8 && c < 8) ||
        (c == 7 && r >= _size - 8)) {
      return false;
    }
    if (_isAlignment(r, c)) {
      final dr = (r - (_size - 7)).abs();
      final dc = (c - (_size - 7)).abs();
      return dr == 2 || dc == 2 || (dr == 0 && dc == 0);
    }
    if (r == 6 || c == 6) return (r + c) % 2 == 0;
    var hash = 2166136261;
    for (final unit in data.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    final seed = hash ^ (r * 37 + c * 101);
    return ((seed * 1103515245 + 12345) >> 16) % 2 == 0;
  }

  void _drawFinder(Canvas canvas, double cell, int row, int col) {
    canvas.drawRect(
      Rect.fromLTWH(col * cell, row * cell, 7 * cell, 7 * cell),
      Paint()..color = Colors.black,
    );
    canvas.drawRect(
      Rect.fromLTWH((col + 1) * cell, (row + 1) * cell, 5 * cell, 5 * cell),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH((col + 2) * cell, (row + 2) * cell, 3 * cell, 3 * cell),
      Paint()..color = Colors.black,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _size;
    final darkPaint = Paint()..color = Colors.black;

    _drawFinder(canvas, cell, 0, 0);
    _drawFinder(canvas, cell, 0, _size - 7);
    _drawFinder(canvas, cell, _size - 7, 0);

    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_moduleOn(r, c)) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.2, cell + 0.2),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrMatrixPainter oldDelegate) => oldDelegate.data != data;
}
