import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/features/events/data/event_data.dart';

const _pink = AppVisuals.accent;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onShowAllEvents, this.onShowComments});

  final VoidCallback? onShowAllEvents;
  final VoidCallback? onShowComments;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _legendExpanded = false;
  bool _legendLiked = false;

  void _openAddLegendSheet() {
    final visuals = AppVisuals.of(context);
    final titleCtrl = TextEditingController();
    final textCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: visuals.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(sheetCtx).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'НОВАЯ ЛЕГЕНДА',
              style: TextStyle(
                fontFamily: 'UNCAGE',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: visuals.heading,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              style: TextStyle(color: visuals.heading),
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
              style: TextStyle(color: visuals.heading),
              decoration: InputDecoration(
                hintText: 'Расскажите свою городскую легенду…',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty ||
                    textCtrl.text.trim().isEmpty) {
                  return;
                }
                Navigator.of(sheetCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Легенда отправлена на модерацию!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _pink,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text(
                'ОТПРАВИТЬ',
                style: TextStyle(fontFamily: 'Russo One', fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final horizontalPad = (r.screenWidth * 0.04).clamp(r.x(16), 36.0);
    final legendBlock = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LegendSection(
          r: r,
          expanded: _legendExpanded,
          liked: _legendLiked,
          onLike: () => setState(() => _legendLiked = !_legendLiked),
          onShare: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ссылка на легенду скопирована')),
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
                            r.y(22),
                            horizontalPad,
                            r.y(112) + bottomInset,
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
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    legendBlock,
                                    SizedBox(height: r.y(26)),
                                    _EventsSection(
                                      r: r,
                                      gridMode: false,
                                      onShowAll: widget.onShowAllEvents,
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
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: r.x(6)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'ЛЕГЕНДА ДНЯ',
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: r.f(22, min: 18),
                    height: 1.05,
                    letterSpacing: r.f(0.66),
                    color: visuals.heading,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: r.x(8)),
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.x(10),
                    vertical: r.y(5),
                  ),
                  decoration: BoxDecoration(
                    color: visuals.pill,
                    borderRadius: BorderRadius.circular(r.s(50)),
                  ),
                  child: Text(
                    'Сменится через: 12ч. 32мин.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      color: _pink,
                      fontSize: r.f(12, min: 10),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.y(14)),
        _LegendCard(
          r: r,
          expanded: expanded,
          liked: liked,
          onLike: onLike,
          onShare: onShare,
          onToggle: onToggle,
          onShowComments: onShowComments,
        ),
      ],
    );
  }
}

class _LegendCard extends StatelessWidget {
  const _LegendCard({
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

    return Container(
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(20)),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -r.x(18),
            bottom: r.y(10),
            width: r.x(167),
            height: r.y(137),
            child: IgnorePointer(
              child: Opacity(
                opacity: visuals.dark ? 0.14 : 0.16,
                child: Image.asset(AppAssets.legendGridBr, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            left: r.x(123),
            bottom: 0,
            width: r.x(117),
            height: r.y(96),
            child: IgnorePointer(
              child: Opacity(
                opacity: visuals.dark ? 0.10 : 0.12,
                child: Image.asset(AppAssets.legendGridBc, fit: BoxFit.contain),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(r.s(15)),
                    ),
                    child: Image.asset(
                      'assets/images/home/event_1.png',
                      width: double.infinity,
                      height: photoHeight,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -.35),
                    ),
                  ),
                  Positioned(
                    left: r.x(12),
                    bottom: r.y(12),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.x(10),
                        vertical: r.y(4),
                      ),
                      decoration: BoxDecoration(
                        color: visuals.card,
                        borderRadius: BorderRadius.circular(r.s(10)),
                      ),
                      child: Text(
                        '@USERNAME',
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: r.f(10, min: 9),
                          fontWeight: FontWeight.w700,
                          letterSpacing: r.f(0.3),
                          color: visuals.heading,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -r.x(7),
                    top: -r.y(22),
                    width: r.x(81.5),
                    height: r.y(66.5),
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.45,
                        child: Image.asset(
                          AppAssets.legendCross,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -r.x(12),
                    bottom: -r.y(24),
                    width: r.x(79),
                    height: r.y(66.5),
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.45,
                        child: Image.asset(
                          AppAssets.legendCross,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  r.x(16),
                  r.y(12),
                  r.x(16),
                  r.y(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Кузнецкая крепость',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(20, min: 17),
                        fontWeight: FontWeight.w700,
                        color: visuals.heading,
                      ),
                    ),
                    SizedBox(height: r.y(10)),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.04),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: expanded
                            ? _LegendDetails(
                                key: const ValueKey('expanded'),
                                r: r,
                              )
                            : Text(
                                'Рассказываем, как деревянный острог превратился в каменный бастион и почему его пушки так и остались мирными...',
                                key: const ValueKey('collapsed'),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Arial',
                                  fontSize: r.f(12, min: 11),
                                  height: 16 / 12,
                                  color: visuals.body,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(height: r.y(16)),
                    Row(
                      children: [
                        if (expanded) ...[
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            transitionBuilder: (child, anim) =>
                                FadeTransition(opacity: anim, child: child),
                            child: SizedBox(
                              key: const ValueKey('btn_collapse'),
                              width: r.s(34),
                              height: r.s(34),
                              child: IconButton(
                                onPressed: onToggle,
                                padding: EdgeInsets.zero,
                                style: IconButton.styleFrom(
                                  backgroundColor: visuals.reward,
                                  foregroundColor: _pink,
                                ),
                                icon: Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  size: r.s(22),
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                        ] else ...[
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: r.x(153)),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: r.y(34),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        r.s(50),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _pink.withValues(alpha: 0.35),
                                          blurRadius: 5.5,
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: onToggle,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _pink,
                                        foregroundColor: visuals.dark
                                            ? const Color(0xFFE8E3E6)
                                            : Colors.white,
                                        padding: EdgeInsets.zero,
                                        elevation: 0,
                                        shape: const StadiumBorder(),
                                      ),
                                      child: Text(
                                        'ЧИТАТЬ',
                                        style: TextStyle(
                                          fontFamily: 'Russo One',
                                          fontSize: r.f(14, min: 11.5),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: r.x(10)),
                        ],
                        _Metric(
                          r: r,
                          asset: AppAssets.heart,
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
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDetails extends StatelessWidget {
  const _LegendDetails({super.key, required this.r});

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
    this.highlighted = false,
    this.onTap,
  });

  final AppResponsive r;
  final String asset;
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r.s(50)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints(minWidth: r.x(64)),
          height: r.y(34),
          padding: EdgeInsets.symmetric(horizontal: r.x(8)),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(r.s(50)),
            border: highlighted ? Border.all(color: _pink, width: 1) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                asset,
                width: r.s(20),
                height: r.s(20),
                colorFilter: iconColor != null
                    ? ColorFilter.mode(iconColor, BlendMode.srcIn)
                    : null,
              ),
              SizedBox(width: r.x(5)),
              Text(
                count,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(12, min: 10.5),
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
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
              width: r.s(18),
              height: r.s(18),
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
      padding: EdgeInsets.symmetric(horizontal: r.x(8)),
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
              color: visuals.dark ? const Color(0xFF5E223C) : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.camera,
                width: r.s(22),
                height: r.s(22),
                colorFilter: ColorFilter.mode(
                  visuals.dark
                      ? const Color(0xFFE8E3E6)
                      : const Color(0xFFE56999),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          SizedBox(width: r.x(12)),
          Expanded(
            child: Text(
              'Поделитесь своей легендой',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(12, min: 10),
                fontWeight: FontWeight.w700,
                color: visuals.dark
                    ? const Color(0xFFDBD6D9)
                    : const Color(0xFF483E42),
              ),
            ),
          ),
          SizedBox(width: r.x(8)),
          Material(
            color: visuals.dark
                ? const Color(0xFF5E223C)
                : const Color(0xFFE56999),
            borderRadius: BorderRadius.circular(r.s(50)),
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(r.s(50)),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: r.x(14),
                  vertical: r.y(7),
                ),
                child: Text(
                  'Добавить легенду',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    color: const Color(0xFFFCFCFC),
                    fontSize: r.f(12, min: 10),
                    fontWeight: FontWeight.w700,
                  ),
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
  });

  final AppResponsive r;
  final bool gridMode;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: r.x(5)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'АФИША',
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: r.f(22, min: 18),
                    height: 1.05,
                    letterSpacing: r.f(0.66),
                    color: visuals.heading,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onShowAll,
                behavior: HitTestBehavior.opaque,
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
                          fontSize: r.f(12, min: 10.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: r.x(4)),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: r.s(10),
                        color: _pink,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.y(14)),
        if (gridMode)
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final cardWidth = math.max(155.0, (constraints.maxWidth - gap) / 2);
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final event in homeEvents)
                    _EventCard(
                      r: r,
                      event: event,
                      width: cardWidth,
                      onTap: onShowAll,
                    ),
                ],
              );
            },
          )
        else
          SizedBox(
            height: r.y(208),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: homeEvents.length,
              separatorBuilder: (_, _) => SizedBox(width: r.x(12)),
              itemBuilder: (context, i) => _EventCard(
                r: r,
                event: homeEvents[i],
                width: r.screenWidth <= 480 ? r.x(166.33) : 186.0,
                onTap: onShowAll,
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
    return SizedBox(
      width: width,
      height: r.y(200),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(15)),
          boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(r.s(15)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.asset(
                      event.asset,
                      width: double.infinity,
                      height: r.y(122),
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      left: r.x(6.5),
                      top: r.y(6.5),
                      child: Container(
                        constraints: BoxConstraints(minWidth: r.x(34)),
                        padding: EdgeInsets.symmetric(
                          horizontal: r.x(6),
                          vertical: r.y(4),
                        ),
                        decoration: BoxDecoration(
                          color: visuals.card,
                          borderRadius: BorderRadius.circular(r.s(8)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              event.day,
                              style: TextStyle(
                                color: _pink,
                                fontFamily: 'Russo One',
                                fontSize: r.f(17, min: 14),
                                height: 1.0,
                              ),
                            ),
                            SizedBox(height: r.y(2)),
                            Text(
                              event.month,
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: r.f(10, min: 8.5),
                                height: 1.05,
                                fontWeight: FontWeight.w700,
                                color: visuals.heading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: r.x(12),
                      bottom: -r.y(7),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: r.x(8),
                          vertical: r.y(2),
                        ),
                        decoration: BoxDecoration(
                          color: visuals.pill,
                          borderRadius: BorderRadius.circular(r.s(50)),
                        ),
                        child: Text(
                          event.kind,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            color: _pink,
                            fontSize: r.f(10, min: 8.5),
                            height: 1.15,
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
                      r.x(12),
                      r.y(11),
                      r.x(10),
                      r.y(8),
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
                            fontSize: r.f(14, min: 11.5),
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
                              width: r.s(12),
                              height: r.s(12),
                            ),
                            SizedBox(width: r.x(5)),
                            Expanded(
                              child: Text(
                                event.place,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Arial',
                                  fontSize: r.f(8, min: 8),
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
      ),
    );
  }
}
