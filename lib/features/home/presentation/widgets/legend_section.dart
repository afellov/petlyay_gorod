import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/home/presentation/widgets/glass_cross_overlay.dart';

const _pink = AppVisuals.accent;

class LegendSection extends StatelessWidget {
  const LegendSection({
    super.key,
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
          child: GlassCrossOverlay(r: r, variant: CrossVariant.topLeft),
        ),
        Positioned(
          right: -r.x(17),
          top: r.y(179),
          width: r.x(79),
          height: r.y(66.5),
          child: GlassCrossOverlay(r: r, variant: CrossVariant.bottomRight),
        ),
      ],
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
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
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
                  cacheWidth: 420,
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
                  cacheWidth: 360,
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
                        duration: AppMotion.expand,
                        reverseDuration: AppMotion.collapse,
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
                              duration: AppMotion.expand,
                              curve: AppMotion.emphasized,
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
                                child: ClipRect(
                                  child: OverflowBox(
                                    maxWidth: r.x(153),
                                    child: AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 200),
                                      switchInCurve: AppMotion.enter,
                                      switchOutCurve: Curves.easeOut,
                                      transitionBuilder: (child, animation) =>
                                          FadeTransition(
                                        opacity: animation,
                                        child: ScaleTransition(
                                          scale: Tween<double>(
                                            begin: 0.88,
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
                                              key: const ValueKey(
                                                'legend_read_text',
                                              ),
                                              maxLines: 1,
                                              softWrap: false,
                                              style: TextStyle(
                                                fontFamily: 'Russo One',
                                                fontSize: r.f(
                                                  14,
                                                  min: 11.5,
                                                  max: 17,
                                                ),
                                                color: visuals.dark
                                                    ? const Color(0xFFE8E3E6)
                                                    : Colors.white,
                                                shadows: const [
                                                  Shadow(
                                                    color: Color(0x40000000),
                                                    blurRadius: 4.0,
                                                  ),
                                                ],
                                              ),
                                            ),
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
        duration: AppMotion.quick,
        curve: AppMotion.enter,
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
              duration: AppMotion.quick,
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.exit,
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

class ShareLegendBanner extends StatelessWidget {
  const ShareLegendBanner({super.key, required this.r, this.onAdd});

  final AppResponsive r;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return RepaintBoundary(
      child: Container(
        height: r.y(52),
        padding: EdgeInsets.fromLTRB(r.x(8), 0, r.x(12), 0),
        decoration: BoxDecoration(
          color:
              visuals.dark ? const Color(0xFF301A26) : const Color(0xFFFAE6EE),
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
      ),
    );
  }
}
