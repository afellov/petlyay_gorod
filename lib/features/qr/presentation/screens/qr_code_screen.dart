import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';

class QrCodeScreen extends StatelessWidget {
  const QrCodeScreen({super.key, this.code = '5482'});

  final String code;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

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
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Material(
                            color: isDark
                                ? const Color(0xFF2D2530)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            elevation: isDark ? 0 : 2,
                            child: InkWell(
                              onTap: () => Navigator.of(context).maybePop(),
                              borderRadius: BorderRadius.circular(6),
                              child: SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 20,
                                  color: visuals.heading,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _PartnerBanner(visuals: visuals),
                        const SizedBox(height: 16),
                        _QrCard(visuals: visuals, code: code),
                        const SizedBox(height: 16),
                        _HowToUseCard(visuals: visuals),
                      ],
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

class _PartnerBanner extends StatelessWidget {
  const _PartnerBanner({required this.visuals});

  final AppVisuals visuals;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            visuals.pill,
            visuals.pill.withValues(alpha: 0.45),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppVisuals.accent.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _QrBadge(size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Покажите QR-код партнёру,',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: visuals.heading,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: visuals.heading,
                    ),
                    children: const [
                      TextSpan(text: 'чтобы получить '),
                      TextSpan(
                        text: 'скидку',
                        style: TextStyle(color: AppVisuals.accent),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Если сканирование недоступно, партнёр может ввести код вручную.',
                  style: TextStyle(
                    fontSize: 11,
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

class _QrCard extends StatelessWidget {
  const _QrCard({required this.visuals, required this.code});

  final AppVisuals visuals;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppVisuals.accent.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppVisuals.accent.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(18),
              child: const FittedBox(
                fit: BoxFit.contain,
                child: Icon(
                  Icons.qr_code_2_rounded,
                  size: 220,
                  color: Color(0xFF111111),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Код $code скопирован')),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Код: ',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: visuals.accentText,
                    ),
                  ),
                  Text(
                    code,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: visuals.accentText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.copy_rounded, size: 16, color: visuals.accentText),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToUseCard extends StatelessWidget {
  const _HowToUseCard({required this.visuals});

  final AppVisuals visuals;

  static const List<String> _steps = [
    '1. Откройте этот экран у партнёра при оформлении покупки.',
    '2. Партнёр сканирует QR-код.',
    '3. Если сканирование недоступно — партнёр может ввести код вручную.',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: visuals.pill.withValues(alpha: visuals.dark ? 0.55 : 0.85),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _QrBadge(size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Как использовать?',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: visuals.heading,
                  ),
                ),
                const SizedBox(height: 6),
                for (final step in _steps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      step,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: visuals.body,
                      ),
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

class _QrBadge extends StatelessWidget {
  const _QrBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.08,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppVisuals.accent,
              AppVisuals.accent.withValues(alpha: 0.70),
            ],
          ),
          borderRadius: BorderRadius.circular(size * 0.26),
          boxShadow: [
            BoxShadow(
              color: AppVisuals.accent.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          Icons.qr_code_2_rounded,
          size: size * 0.6,
          color: Colors.white,
        ),
      ),
    );
  }
}
