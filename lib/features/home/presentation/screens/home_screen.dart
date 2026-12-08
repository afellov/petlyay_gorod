import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/events/data/event_data.dart';

const _pink = AppVisuals.accent;

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onShowAllEvents,
    this.onOpenEvent,
    this.onShowComments,
  });

  final VoidCallback? onShowAllEvents;
  final ValueChanged<int>? onOpenEvent;
  final VoidCallback? onShowComments;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _legendExpanded = false;
  bool _legendLiked = false;

  void _openAddLegendSheet() {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final titleCtrl = TextEditingController();
    final textCtrl = TextEditingController();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Закрыть окно',
      barrierColor: Colors.black.withValues(alpha: 0.42),
      transitionDuration: const Duration(milliseconds: 210),
      pageBuilder: (sheetCtx, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.transparent,
          child: SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 560),
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.viewInsetsOf(sheetCtx).bottom + 24,
              ),
              decoration: BoxDecoration(
                color: visuals.card,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(r.s(26)),
                ),
                border: Border(
                  top: BorderSide(color: _pink.withValues(alpha: 0.22)),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x28000000),
                    blurRadius: 18,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: visuals.heading.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'НОВАЯ ЛЕГЕНДА',
                          style: TextStyle(
                            fontFamily: 'UNCAGE',
                            fontSize: r.f(20, min: 17, max: 23),
                            fontWeight: FontWeight.w700,
                            color: visuals.heading,
                          ),
                        ),
                      ),
                      PressScale(
                        onTap: () => Navigator.of(sheetCtx).pop(),
                        child: Container(
                          width: r.s(28),
                          height: r.s(28),
                          decoration: BoxDecoration(
                            color: visuals.pill,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: r.s(16),
                            color: _pink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      color: visuals.heading,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Заголовок места или истории',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: textCtrl,
                    maxLines: 3,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      color: visuals.heading,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Расскажите свою городскую легенду…',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  PressScale(
                    pressedScale: 0.97,
                    onTap: () {
                      if (titleCtrl.text.trim().isEmpty ||
                          textCtrl.text.trim().isEmpty) {
                        GlassToast.show(
                          sheetCtx,
                          message: 'Заполните заголовок и текст легенды',
                          icon: Icons.info_outline_rounded,
                        );
                        return;
                      }
                      Navigator.of(sheetCtx).pop();
                      GlassToast.show(
                        context,
                        message: 'Легенда отправлена на модерацию!',
                      );
                    },
                    child: Container(
                      height: 48,
                      decoration: const ShapeDecoration(
                        color: _pink,
                        shape: StadiumBorder(),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'ОТПРАВИТЬ',
                        style: TextStyle(
                          fontFamily: 'Russo One',
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1.0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    ).whenComplete(() {
      titleCtrl.dispose();
      textCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final scrollBottomPad =
        BottomNavClearance.of(context) + r.y(14, min: 10, max: 20);
    final horizontalPad = r.screenWidth <= 500
        ? r.x(16, min: 12, max: 24)
        : (r.screenWidth * 0.04).clamp(16.0, 36.0);
    final legendBlock = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LegendSection(
          r: r,
          expanded: _legendExpanded,
          liked: _legendLiked,
          onLike: () => setState(() => _legendLiked = !_legendLiked),
          onShare: () => GlassToast.show(
            context,
            message: 'Ссылка на легенду скопирована',
            icon: Icons.link_rounded,
          ),
          onShowComments: widget.onShowComments,
          onToggle: () => setState(() => _legendExpanded = !_legendExpanded),
        ),
        SizedBox(height: r.y(12)),
        _ShareLegendBanner(r: r, onAdd: _openAddLegendSheet),
      ],
    );

    return Scaffold(
      backgroundColor: AppVisuals.of(context).page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ГЛАВНАЯ', showUnreadDot: true),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1140),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPad,
                            r.y(23, min: 16, max: 30),
                            horizontalPad,
                            scrollBottomPad,
                          ),
                          child: r.isWide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 6, child: legendBlock),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      flex: 5,
                                      child: _EventsSection(
                                        r: r,
                                        gridMode: true,
                                        onShowAll: widget.onShowAllEvents,
                                        onOpenEvent: widget.onOpenEvent,
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    legendBlock,
                                    SizedBox(height: r.y(12)),
                                    _EventsSection(
                                      r: r,
                                      gridMode: false,
                                      onShowAll: widget.onShowAllEvents,
                                      onOpenEvent: widget.onOpenEvent,
                                    ),
                                  ],
                                ),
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

class _LegendSection extends StatelessWidget {
  const _LegendSection({
    required this.r,
    required this.expanded,
    required this.liked,
    required this.onLike,
    required this.onShare,
    required this.onToggle,
    this.onShowComments,
  });

  final AppResponsive r;
  final bool expanded;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onShare;
  final VoidCallback onToggle;
  final VoidCallback? onShowComments;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final photoHeight = r.isWide ? 196.0 : r.y(161);
    final headerHeight = r.y(54);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          children: [
            SizedBox(
              height: headerHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: r.x(6)),
                  Expanded(
                    child: Text(
                      'ЛЕГЕНДА ДНЯ',
                      style: TextStyle(
                        fontFamily: 'UNCAGE',
                        fontSize: r.f(22, min: 17, max: 26),
                        height: 1.05,
                        letterSpacing: r.f(0.66, min: 0.45, max: 0.85),
                        color: visuals.heading,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: r.x(8, min: 6, max: 12)),
                  Flexible(
                    child: Container(
                      height: r.y(24, min: 20, max: 28),
                      padding: EdgeInsets.symmetric(
                        horizontal: r.x(10, min: 7, max: 14),
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: visuals.pill,
                        borderRadius: BorderRadius.circular(r.s(50)),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Сменится через: 12ч. 32мин.',
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            color: _pink,
                            fontSize: r.f(12, min: 10, max: 14.5),
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _LegendCard(
              r: r,
              photoHeight: photoHeight,
              expanded: expanded,
              liked: liked,
              onLike: onLike,
              onShare: onShare,
              onToggle: onToggle,
              onShowComments: onShowComments,
            ),
          ],
        ),
        Positioned(
          left: -r.x(7),
          top: r.y(25),
          width: r.x(81.5),
          height: r.y(66.5),
          child: _GlassCrossOverlay(r: r, variant: _CrossVariant.topLeft),
        ),
        Positioned(
          right: -r.x(17),
          top: r.y(179),
          width: r.x(79),
          height: r.y(66.5),
          child: _GlassCrossOverlay(r: r, variant: _CrossVariant.bottomRight),
        ),
      ],
    );
  }
}

enum _CrossVariant { topLeft, bottomRight }

class _CrossSpec {
  const _CrossSpec({
    required this.cx,
    required this.cy,
    required this.degrees,
    required this.armLengthRatio,
    required this.barThicknessRatio,
  });

  final double cx;
  final double cy;
  final double degrees;
  final double armLengthRatio;
  final double barThicknessRatio;

  Path buildPath(Size size) {
    final centerX = cx * size.width;
    final centerY = cy * size.height;
    final halfLen = (armLengthRatio * size.width) / 2;
    final halfThick = (barThicknessRatio * size.width) / 2;
    final rad = degrees * math.pi / 180.0;
    final cosA = math.cos(rad);
    final sinA = math.sin(rad);

    final local = <Offset>[
      Offset(-halfThick, -halfLen),
      Offset(halfThick, -halfLen),
      Offset(halfThick, -halfThick),
      Offset(halfLen, -halfThick),
      Offset(halfLen, halfThick),
      Offset(halfThick, halfThick),
      Offset(halfThick, halfLen),
      Offset(-halfThick, halfLen),
      Offset(-halfThick, halfThick),
      Offset(-halfLen, halfThick),
      Offset(-halfLen, -halfThick),
      Offset(-halfThick, -halfThick),
    ];

    final path = Path();
    for (var i = 0; i < local.length; i++) {
      final p = local[i];
      final rx = centerX + p.dx * cosA - p.dy * sinA;
      final ry = centerY + p.dx * sinA + p.dy * cosA;
      if (i == 0) {
        path.moveTo(rx, ry);
      } else {
        path.lineTo(rx, ry);
      }
    }
    path.close();
    return path;
  }
}

class _CombinedCrossClipper extends CustomClipper<Path> {
  const _CombinedCrossClipper(this.specs);

  final List<_CrossSpec> specs;

  @override
  Path getClip(Size size) {
    final combined = Path();
    for (final spec in specs) {
      combined.addPath(spec.buildPath(size), Offset.zero);
    }
    return combined;
  }

  @override
  bool shouldReclip(covariant _CombinedCrossClipper oldClipper) =>
      oldClipper.specs != specs;
}

class _CrossGlassPainter extends CustomPainter {
  const _CrossGlassPainter({
    required this.specs,
    required this.isDark,
    required this.scale,
  });

  final List<_CrossSpec> specs;
  final bool isDark;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    for (final spec in specs) {
      final path = spec.buildPath(size);
      final rect = path.getBounds();

      final bodyPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFCFE3).withValues(alpha: isDark ? 0.34 : 0.42),
            Color(0xFFDC3978).withValues(alpha: isDark ? 0.40 : 0.38),
            Color(0xFFA82055).withValues(alpha: isDark ? 0.46 : 0.44),
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(rect);
      canvas.drawPath(path, bodyPaint);

      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.15 * scale).clamp(0.9, 1.5)
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.38 : 0.56),
            const Color(0xFFFFA8CC).withValues(alpha: 0.24),
            const Color(0xFFDC3978).withValues(alpha: 0.36),
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(rect);
      canvas.drawPath(path, rimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CrossGlassPainter oldDelegate) =>
      oldDelegate.specs != specs ||
      oldDelegate.isDark != isDark ||
      oldDelegate.scale != scale;
}

class _GlassCrossOverlay extends StatelessWidget {
  const _GlassCrossOverlay({required this.r, required this.variant});

  final AppResponsive r;
  final _CrossVariant variant;

  static const _topLeftSpecs = <_CrossSpec>[
    _CrossSpec(
      cx: 0.5881,
      cy: 0.4931,
      degrees: -29.5,
      armLengthRatio: 0.4646,
      barThicknessRatio: 0.1383,
    ),
    _CrossSpec(
      cx: 0.2324,
      cy: 0.4347,
      degrees: 36.0,
      armLengthRatio: 0.2895,
      barThicknessRatio: 0.0860,
    ),
  ];

  static const _bottomRightSpecs = <_CrossSpec>[
    _CrossSpec(
      cx: 0.4167,
      cy: 0.4972,
      degrees: -29.5,
      armLengthRatio: 0.4791,
      barThicknessRatio: 0.1427,
    ),
    _CrossSpec(
      cx: 0.7837,
      cy: 0.5562,
      degrees: 36.0,
      armLengthRatio: 0.2986,
      barThicknessRatio: 0.0887,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final specs = variant == _CrossVariant.topLeft
        ? _topLeftSpecs
        : _bottomRightSpecs;
    final blurSigma = r.s(4.2, min: 3.0, max: 5.5);

    return IgnorePointer(
      child: RepaintBoundary(
        child: ClipPath(
          clipper: _CombinedCrossClipper(specs),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: CustomPaint(
              painter: _CrossGlassPainter(
                specs: specs,
                isDark: isDark,
                scale: r.scale,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendCard extends StatelessWidget {
  const _LegendCard({
    required this.r,
    required this.photoHeight,
    required this.expanded,
    required this.liked,
    required this.onLike,
    required this.onShare,
    required this.onToggle,
    this.onShowComments,
  });

  final AppResponsive r;
  final double photoHeight;
  final bool expanded;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onShare;
  final VoidCallback onToggle;
  final VoidCallback? onShowComments;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final cardShadow = visuals.dark
        ? Colors.white.withValues(alpha: 0.20)
        : visuals.shadow;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(20, min: 14, max: 24)),
          boxShadow: [BoxShadow(color: cardShadow, blurRadius: 4)],
        ),
        clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -r.x(10),
            bottom: r.y(17.81),
            width: r.x(167),
            height: r.y(137.19),
            child: IgnorePointer(
              child: Image.asset(
                AppAssets.legendGridBr,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
          ),
          Positioned(
            left: r.x(123.07),
            bottom: 0,
            width: r.x(116.86),
            height: r.y(96),
            child: IgnorePointer(
              child: Image.asset(
                AppAssets.legendGridBc,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(r.s(15, min: 11, max: 19)),
                      ),
                      boxShadow: const [
                        BoxShadow(color: Color(0x40000000), blurRadius: 4),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(r.s(15, min: 11, max: 19)),
                      ),
                      child: Image.asset(
                        AppAssets.legendFortress,
                        width: double.infinity,
                        height: photoHeight,
                        cacheWidth: 960,
                        gaplessPlayback: true,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                  Positioned(
                    left: r.x(12, min: 8, max: 16),
                    bottom: r.y(13, min: 9, max: 17),
                    child: Container(
                      constraints: BoxConstraints(minWidth: r.x(82, min: 64)),
                      height: r.y(19, min: 16, max: 23),
                      padding: EdgeInsets.symmetric(
                        horizontal: r.x(9, min: 6, max: 12),
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: visuals.card,
                        borderRadius: BorderRadius.circular(r.s(10)),
                      ),
                      child: Text(
                        '@USERNAME',
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: r.f(10, min: 8.5, max: 12),
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: r.f(0.3, min: 0.2, max: 0.4),
                          color: visuals.heading,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  r.x(16, min: 12, max: 22),
                  r.y(12, min: 9, max: 16),
                  r.x(16, min: 12, max: 22),
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Кузнецкая крепость',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(20, min: 16, max: 24),
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        color: visuals.heading,
                      ),
                    ),
                    SizedBox(height: r.y(8, min: 6, max: 11)),
                    SmoothExpandSwitcher(
                      expanded: expanded,
                      duration: const Duration(milliseconds: 300),
                      collapsedChild: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: r.isWide ? double.infinity : r.x(314),
                          minHeight: r.y(40, min: 32, max: 48),
                        ),
                        child: Text(
                          'Рассказываем, как деревянный острог превратился в каменный бастион и почему его пушки так и остались мирными...',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(12, min: 10, max: 14.5),
                            height: 16 / 12,
                            color: visuals.body,
                          ),
                        ),
                      ),
                      expandedChild: _LegendDetails(r: r),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  r.x(12),
                  r.y(22),
                  r.x(12),
                  r.y(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: PressScale(
                          onTap: onToggle,
                          pressedScale: 0.95,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOutCubic,
                            width: expanded ? r.s(34) : r.x(153),
                            height: r.y(34, min: 30, max: 40),
                            decoration: BoxDecoration(
                              color: expanded ? visuals.reward : _pink,
                              borderRadius: BorderRadius.circular(r.s(50)),
                              boxShadow: expanded
                                  ? null
                                  : const [
                                      BoxShadow(
                                        color: Color(0x40000000),
                                        blurRadius: 5.5,
                                      ),
                                    ],
                            ),
                            alignment: Alignment.center,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 240),
                              switchInCurve: Curves.easeInOutCubic,
                              switchOutCurve: Curves.easeInOutCubic,
                              transitionBuilder: (child, animation) =>
                                  FadeTransition(
                                    opacity: animation,
                                    child: ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.85,
                                        end: 1.0,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  ),
                              child: expanded
                                  ? Icon(
                                      Icons.keyboard_arrow_up_rounded,
                                      key: const ValueKey(
                                        'legend_collapse_icon',
                                      ),
                                      size: r.s(22),
                                      color: _pink,
                                    )
                                  : Text(
                                      'ЧИТАТЬ',
                                      key: const ValueKey('legend_read_text'),
                                      maxLines: 1,
                                      overflow: TextOverflow.fade,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontFamily: 'Russo One',
                                        fontSize: r.f(14, min: 11.5, max: 17),
                                        color: visuals.dark
                                            ? const Color(0xFFE8E3E6)
                                            : Colors.white,
                                        shadows: const [
                                          Shadow(
                                            color: Color(0x40000000),
                                            blurRadius: 11.7,
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: r.x(8)),
                    _Metric(
                      r: r,
                      asset: AppAssets.heart,
                      outlineAsset: AppAssets.heartOutline,
                      count: liked ? '15.7к' : '15.6к',
                      highlighted: liked,
                      onTap: onLike,
                    ),
                    SizedBox(width: r.x(6)),
                    _Metric(
                      r: r,
                      asset: AppAssets.comment,
                      count: '1200',
                      onTap: onShowComments,
                    ),
                    SizedBox(width: r.x(6)),
                    _RoundAction(
                      r: r,
                      asset: AppAssets.share,
                      onTap: onShare,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }
}

class _LegendDetails extends StatelessWidget {
  const _LegendDetails({required this.r});

  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Padding(
      padding: EdgeInsets.only(top: r.y(4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(r.s(10)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: visuals.dark
                    ? const Color(0xFF462134)
                    : const Color(0xFFF7D6E3),
                border: Border(
                  left: BorderSide(
                    color: const Color(0xFFE56999),
                    width: r.x(8),
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: r.x(10),
                  vertical: r.y(10),
                ),
                child: Text(
                  'Кузнецкая крепость — это жемчужина Новокузнецка, сохранившая дух прошлых эпох.',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(13, min: 11.5),
                    height: 1.3,
                    color: visuals.dark
                        ? const Color(0xFFE8E3E6)
                        : const Color(0xFF2F2F2F),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: r.y(12)),
          _LegendBullet(
            r: r,
            title: 'Исторические корни:',
            text:
                'Строили её в начале XIX века по приказу императора Александра I — не столько ради реальных боевых действий, сколько для укрепления южных рубежей империи. Крепость должна была внушать уважение, и со своей задачей справилась на ура.',
          ),
          SizedBox(height: r.y(6)),
          _LegendBullet(
            r: r,
            title: 'Главные экспонаты:',
            text:
                'На территории сохранился единственный в Кузбассе памятник военно-инженерного искусства того времени, а в самом отреставрированном здании штаб-офицерского дома сейчас работает музей с крутыми экспозициями об истории края.',
          ),
          SizedBox(height: r.y(6)),
          _LegendBullet(
            r: r,
            title: 'Видовые плюсы:',
            text:
                'Расположена она на Вознесенской горе, так что с высоты открывается шикарный панорамный вид на весь город и реку Томь. В ветреную погоду там особенно атмосферно — стоишь на бастионе, и ветер буквально выдувает все лишние мысли из головы.',
          ),
        ],
      ),
    );
  }
}

class _LegendBullet extends StatelessWidget {
  const _LegendBullet({
    required this.r,
    required this.title,
    required this.text,
  });

  final AppResponsive r;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Padding(
      padding: EdgeInsets.only(left: r.x(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•  ',
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: r.f(13, min: 11),
              height: 1.28,
              color: visuals.body,
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(13, min: 11),
                  height: 1.28,
                  color: visuals.body,
                ),
                children: [
                  TextSpan(
                    text: '$title ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.r,
    required this.asset,
    required this.count,
    this.outlineAsset,
    this.highlighted = false,
    this.onTap,
  });

  final AppResponsive r;
  final String asset;
  final String? outlineAsset;
  final String count;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final bgColor = visuals.reward;
    final textColor = highlighted
        ? _pink
        : visuals.dark
        ? const Color(0xFFE8E3E6)
        : const Color(0xFF483E42);
    final iconColor = visuals.dark
        ? (highlighted ? _pink : const Color(0xFFE56999))
        : (highlighted ? _pink : null);
    final displayAsset = (!highlighted && outlineAsset != null)
        ? outlineAsset!
        : asset;

    return PressScale(
      onTap: onTap,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        constraints: BoxConstraints(minWidth: r.x(76)),
        height: r.y(34),
        padding: EdgeInsets.symmetric(horizontal: r.x(6)),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(r.s(50)),
          border: highlighted ? Border.all(color: _pink, width: 1) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeOut,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: SvgPicture.asset(
                displayAsset,
                key: ValueKey<String>(displayAsset),
                width: r.s(20),
                height: r.s(20),
                colorFilter: iconColor != null
                    ? ColorFilter.mode(iconColor, BlendMode.srcIn)
                    : null,
              ),
            ),
            SizedBox(width: r.x(6)),
            Text(
              count,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(12, min: 10, max: 14),
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.r, required this.asset, this.onTap});

  final AppResponsive r;
  final String asset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final size = r.s(34);
    return Material(
      color: visuals.reward,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: SvgPicture.asset(
              asset,
              width: r.s(20),
              height: r.s(20),
              colorFilter: visuals.dark
                  ? const ColorFilter.mode(Color(0xFFE56999), BlendMode.srcIn)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShareLegendBanner extends StatelessWidget {
  const _ShareLegendBanner({required this.r, this.onAdd});

  final AppResponsive r;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      height: r.y(52),
      padding: EdgeInsets.fromLTRB(r.x(8), 0, r.x(12), 0),
      decoration: BoxDecoration(
        color: visuals.dark ? const Color(0xFF301A26) : const Color(0xFFFAE6EE),
        borderRadius: BorderRadius.circular(r.s(24)),
      ),
      child: Row(
        children: [
          Container(
            width: r.s(40),
            height: r.s(40),
            decoration: BoxDecoration(
              color: visuals.dark ? const Color(0xFFE8E3E6) : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.instagramLogo,
                width: r.s(24),
                height: r.s(24),
                colorFilter: ColorFilter.mode(
                  visuals.dark
                      ? const Color(0xFF5E223C)
                      : const Color(0xFFE56999),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          SizedBox(width: r.x(14)),
          Expanded(
            child: Text(
              'Поделитесь своей легендой',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(12, min: 10, max: 14),
                fontWeight: FontWeight.w700,
                color: visuals.dark
                    ? const Color(0xFFDBD6D9)
                    : const Color(0xFF483E42),
              ),
            ),
          ),
          SizedBox(width: r.x(8)),
          PressScale(
            onTap: onAdd,
            pressedScale: 0.95,
            child: Container(
              height: r.y(28, min: 24, max: 34),
              padding: EdgeInsets.symmetric(
                horizontal: r.x(16, min: 12, max: 20),
              ),
              decoration: BoxDecoration(
                color: visuals.dark
                    ? const Color(0xFF5E223C)
                    : const Color(0xFFE56999),
                borderRadius: BorderRadius.circular(r.s(50)),
              ),
              alignment: Alignment.center,
              child: Text(
                'Добавить легенду',
                style: TextStyle(
                  fontFamily: 'Arial',
                  color: const Color(0xFFFCFCFC),
                  fontSize: r.f(12, min: 10, max: 14),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventsSection extends StatelessWidget {
  const _EventsSection({
    required this.r,
    required this.gridMode,
    this.onShowAll,
    this.onOpenEvent,
  });

  final AppResponsive r;
  final bool gridMode;
  final VoidCallback? onShowAll;
  final ValueChanged<int>? onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(r.x(5), 0, r.x(15), 0),
          child: SizedBox(
            height: r.y(54),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'АФИША',
                    style: TextStyle(
                      fontFamily: 'UNCAGE',
                      fontSize: r.f(22, min: 17, max: 26),
                      height: 1.05,
                      letterSpacing: r.f(0.66, min: 0.45, max: 0.85),
                      color: visuals.heading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PressScale(
                  onTap: onShowAll,
                  pressedScale: 0.95,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: r.y(4)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Смотреть все',
                          style: TextStyle(
                            fontFamily: 'Arial',
                            color: _pink,
                            fontSize: r.f(12, min: 10, max: 14),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: r.x(4)),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: r.s(8, min: 7, max: 10),
                          color: _pink,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: r.y(4)),
        if (gridMode)
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final cardWidth = math.max(155.0, (constraints.maxWidth - gap) / 2);
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < homeEvents.length; i++)
                    _EventCard(
                      r: r,
                      event: homeEvents[i],
                      width: cardWidth,
                      onTap: () =>
                          onOpenEvent != null ? onOpenEvent!(i) : onShowAll?.call(),
                    ),
                ],
              );
            },
          )
        else
          SizedBox(
            height: r.s(208),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: homeEvents.length,
              separatorBuilder: (_, _) => SizedBox(width: r.x(12)),
              itemBuilder: (context, i) => RepaintBoundary(
                child: _EventCard(
                  r: r,
                  event: homeEvents[i],
                  width: r.screenWidth <= 480 ? r.s(166.33) : 186.0,
                  onTap: () =>
                      onOpenEvent != null ? onOpenEvent!(i) : onShowAll?.call(),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.r,
    required this.event,
    required this.width,
    this.onTap,
  });

  final AppResponsive r;
  final EventData event;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: r.s(200),
        child: Container(
          decoration: BoxDecoration(
            color: visuals.card,
            borderRadius: BorderRadius.circular(r.s(15, min: 11, max: 19)),
            boxShadow: [
              BoxShadow(
                color: visuals.dark
                    ? Colors.white.withValues(alpha: 0.16)
                    : visuals.shadow,
                blurRadius: 4,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.asset(
                      event.asset,
                      width: double.infinity,
                      height: r.s(121.85),
                      cacheWidth: 720,
                      gaplessPlayback: true,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      left: r.s(6.54),
                      top: r.s(6.47),
                      child: Container(
                        constraints: BoxConstraints(minWidth: r.s(33.86)),
                        height: r.s(39.15),
                        padding: EdgeInsets.symmetric(horizontal: r.s(4)),
                        decoration: BoxDecoration(
                          color: visuals.card,
                          borderRadius: BorderRadius.circular(r.s(8)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              event.day,
                              textHeightBehavior: const TextHeightBehavior(
                                applyHeightToFirstAscent: false,
                                applyHeightToLastDescent: false,
                              ),
                              style: TextStyle(
                                color: _pink,
                                fontFamily: 'Russo One',
                                fontSize: r.f(17, min: 14, max: 21),
                                height: 1.0,
                              ),
                            ),
                            SizedBox(height: r.s(2)),
                            Text(
                              event.month,
                              textHeightBehavior: const TextHeightBehavior(
                                applyHeightToFirstAscent: false,
                                applyHeightToLastDescent: false,
                              ),
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: r.f(10, min: 8.5, max: 12),
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                color: visuals.heading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: r.s(12.33),
                      top: r.s(115),
                      child: Container(
                        constraints: BoxConstraints(minWidth: r.s(51)),
                        height: r.s(14, min: 12, max: 18),
                        padding: EdgeInsets.symmetric(horizontal: r.s(8)),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: visuals.pill,
                          borderRadius: BorderRadius.circular(r.s(50)),
                        ),
                        child: Text(
                          event.kind,
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                          style: TextStyle(
                            fontFamily: 'Arial',
                            color: _pink,
                            fontSize: r.f(10, min: 8.5, max: 12),
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      r.s(12.54),
                      r.s(9.37),
                      r.s(2),
                      r.s(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(14, min: 11.5, max: 17),
                            height: 16 / 14,
                            fontWeight: FontWeight.w700,
                            color: visuals.heading,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            SvgPicture.asset(
                              AppAssets.mapPin,
                              width: r.s(12, min: 10, max: 15),
                              height: r.s(12, min: 10, max: 15),
                            ),
                            SizedBox(width: r.x(6)),
                            Expanded(
                              child: Text(
                                event.place,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Arial',
                                  fontSize: r.f(8, min: 7.5, max: 10.5),
                                  fontWeight: FontWeight.w700,
                                  color: visuals.dark
                                      ? visuals.heading
                                      : Colors.black.withValues(alpha: 0.80),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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
