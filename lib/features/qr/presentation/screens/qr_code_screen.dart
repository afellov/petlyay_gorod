import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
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
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(16) : 16.0;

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
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      sidePad,
                      r.y(12),
                      sidePad,
                      BottomNavClearance.of(context) + r.y(18),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: PressScale(
                                onTap: onBack,
                                pressedScale: 0.92,
                                child: Container(
                                  width: r.s(32),
                                  height: r.s(32),
                                  decoration: BoxDecoration(
                                    color: visuals.card,
                                    borderRadius: BorderRadius.circular(r.s(6)),
                                    boxShadow: visuals.cardShadow,
                                  ),
                                  child: Icon(
                                    Icons.chevron_left,
                                    size: r.s(22),
                                    color: visuals.heading,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: r.y(14)),
                            _InfoCard(
                              r: r,
                              icon: Icons.percent_rounded,
                              title: 'Покажите QR-код партнёру,\nчтобы получить скидку',
                              body:
                                  'Если сканирование недоступно, партнёр может ввести код вручную.',
                            ),
                            SizedBox(height: r.y(22)),
                            Center(
                              child: Container(
                                width: r.x(296),
                                padding: EdgeInsets.fromLTRB(
                                  r.x(18),
                                  r.y(18),
                                  r.x(18),
                                  r.y(18),
                                ),
                                decoration: BoxDecoration(
                                  color: visuals.card,
                                  borderRadius: BorderRadius.circular(r.s(24)),
                                  boxShadow: visuals.cardShadow,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: r.s(240),
                                      height: r.s(240),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          r.s(12),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.qr_code_2_rounded,
                                        size: r.s(210),
                                        color: Colors.black,
                                      ),
                                    ),
                                    SizedBox(height: r.y(16)),
                                    PressScale(
                                      onTap: () {
                                        Clipboard.setData(
                                          ClipboardData(text: code),
                                        );
                                        GlassToast.show(
                                          context,
                                          message: 'Код $code скопирован',
                                          icon: Icons.copy_rounded,
                                        );
                                      },
                                      pressedScale: 0.96,
                                      child: Container(
                                        padding: EdgeInsets.fromLTRB(
                                          r.x(16),
                                          r.y(6),
                                          r.x(8),
                                          r.y(6),
                                        ),
                                        decoration: BoxDecoration(
                                          color: visuals.pill,
                                          borderRadius: BorderRadius.circular(
                                            r.s(50),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Код: $code',
                                              style: TextStyle(
                                                fontFamily: 'Arial',
                                                fontSize: r.f(16),
                                                fontWeight: FontWeight.w700,
                                                color: _pink,
                                              ),
                                            ),
                                            SizedBox(width: r.x(10)),
                                            Container(
                                              width: r.s(28),
                                              height: r.s(28),
                                              decoration: BoxDecoration(
                                                color: visuals.card,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.copy_rounded,
                                                size: r.s(15),
                                                color: _pink,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: r.y(22)),
                            _InfoCard(
                              r: r,
                              icon: Icons.help_outline_rounded,
                              title: 'Как использовать?',
                              body:
                                  '1. Откройте этот экран у партнёра при оформлении покупки.\n'
                                  '2. Партнер сканирует QR-код.\n'
                                  '3. Если сканирование недоступно - партнер может ввести код вручную.',
                            ),
                          ],
                        ),
                      ),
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
    required this.r,
    required this.icon,
    required this.title,
    required this.body,
  });

  final AppResponsive r;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      padding: EdgeInsets.all(r.s(16)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(16)),
        boxShadow: visuals.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: r.s(46),
            height: r.s(46),
            decoration: BoxDecoration(
              color: visuals.pill,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: r.s(26), color: _pink),
          ),
          SizedBox(width: r.x(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(14),
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: r.y(6)),
                Text(
                  body,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(11),
                    height: 1.35,
                    color: visuals.muted,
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