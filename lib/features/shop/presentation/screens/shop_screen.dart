import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/state/app_progress_controller.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/auth/presentation/widgets/alert_dialog.dart';

const _pink = Color(0xFFDC3978);
const _darkSurface = Color(0xFF371727);
const _darkChip = Color(0xFF2F2930);

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, this.onOpenMap});

  final VoidCallback? onOpenMap;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  bool _showMerch = false;
  String _searchQuery = '';
  int _maxPriceFilter = 0; // 0 = all, 350 = <=350, 500 = <=500
  final Map<int, String> _selectedSizes = {0: 'L', 1: 'L'};

  void _redeem(String rewardId, String itemTitle, int cost, {String? size}) {
    final progress = AppProgressController.instance;
    if (!progress.spendPointsForReward(rewardId, cost)) {
      showPinkAlert(
        context,
        message:
            'Недостаточно баллов! Проходите задания, чтобы накопить больше.',
      );
      return;
    }
    final sizeInfo = size != null ? ' (размер $size)' : '';
    showPinkAlert(
      context,
      message: 'Вы обменяли $cost баллов на «$itemTitle»$sizeInfo!',
    );
  }

  String _formatBalanceNumber(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    final prefix = s.substring(0, s.length - 3);
    final suffix = s.substring(s.length - 3);
    return '$prefix $suffix';
  }

  List<_DiscountItem> get _filteredDiscounts {
    return _discounts.where((item) {
      if (_maxPriceFilter > 0 && item.cost > _maxPriceFilter) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!item.title.toLowerCase().contains(q) &&
            !item.venue.toLowerCase().contains(q) &&
            !item.description.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(16) : 16.0;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'МАГАЗИН'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SideRailInset(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1080),
                        child: Stack(
                    children: [
                      Positioned.fill(
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            sidePad,
                            r.y(32) + r.y(40) + r.y(23),
                            sidePad,
                            BottomNavClearance.of(context) + r.y(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ListenableBuilder(
                                listenable: AppProgressController.instance,
                                builder: (context, _) => _BalanceCard(
                                  balanceNumber: _formatBalanceNumber(
                                    AppProgressController.instance.points,
                                  ),
                                  r: r,
                                ),
                              ),
                              SizedBox(height: r.y(24)),
                              SharedAxisSwitcher(
                                axisIndex: _showMerch ? 1 : 0,
                                child: !_showMerch
                                    ? Column(
                                        key: const ValueKey('discounts'),
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _SearchAndFilterBar(
                                            r: r,
                                            isDark: isDark,
                                            filterActive: _maxPriceFilter > 0,
                                            onSearchChanged: (v) => setState(
                                              () => _searchQuery = v,
                                            ),
                                            onFilterTap: () => setState(() {
                                              _maxPriceFilter =
                                                  _maxPriceFilter == 0
                                                  ? 350
                                                  : 0;
                                            }),
                                          ),
                                          SizedBox(height: r.y(12)),
                                          for (
                                            var i = 0;
                                            i < _filteredDiscounts.length;
                                            i++
                                          ) ...[
                                            _DiscountCard(
                                              item: _filteredDiscounts[i],
                                              r: r,
                                              onStartRoute: () {
                                                final spotId =
                                                    _filteredDiscounts[i]
                                                            .venue ==
                                                        'бардак'
                                                    ? 'bardak'
                                                    : 'surf';
                                                AppProgressController.instance
                                                    .requestOpenSpotOnMap(
                                                      spotId,
                                                      autoStartRoute: true,
                                                    );
                                                widget.onOpenMap?.call();
                                              },
                                            ),
                                            if (i <
                                                _filteredDiscounts.length - 1)
                                              SizedBox(height: r.y(12)),
                                          ],
                                          if (_filteredDiscounts.isEmpty)
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: r.y(32),
                                              ),
                                              child: Text(
                                                'Предложения не найдены',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: visuals.muted,
                                                  fontSize: r.f(15),
                                                ),
                                              ),
                                            ),
                                        ],
                                      )
                                    : Column(
                                        key: const ValueKey('merch'),
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < _merchItems.length;
                                            i++
                                          ) ...[
                                            _MerchCard(
                                              item: _merchItems[i],
                                              r: r,
                                              selectedSize:
                                                  _selectedSizes[i] ?? 'L',
                                              onSelectSize: (sz) => setState(
                                                () => _selectedSizes[i] = sz,
                                              ),
                                              onRedeem: () => _redeem(
                                                'merch_$i',
                                                _merchItems[i].title,
                                                _merchItems[i].cost,
                                                size: _selectedSizes[i] ?? 'L',
                                              ),
                                            ),
                                            if (i < _merchItems.length - 1)
                                              SizedBox(height: r.y(12)),
                                          ],
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            sidePad,
                            r.y(32),
                            sidePad,
                            r.y(16),
                          ),
                          child: BackdropGroup(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ShopTab(
                                    label: 'Скидки',
                                    r: r,
                                    selected: !_showMerch,
                                    onTap: () =>
                                        setState(() => _showMerch = false),
                                  ),
                                ),
                                SizedBox(width: r.x(12)),
                                Expanded(
                                  child: _ShopTab(
                                    label: 'Мерч',
                                    r: r,
                                    selected: _showMerch,
                                    onTap: () =>
                                        setState(() => _showMerch = true),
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

class _ShopTab extends StatelessWidget {
  const _ShopTab({
    required this.label,
    required this.r,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final AppResponsive r;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final fillColor = visuals.dark
        ? (selected
              ? _darkSurface.withValues(alpha: .70)
              : _darkChip.withValues(alpha: .70))
        : (selected
              ? visuals.pill.withValues(alpha: .70)
              : Colors.white.withValues(alpha: .70));

    return PressScale(
      onTap: onTap,
      pressedScale: 0.96,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r.s(50)),
          boxShadow: selected
              ? null
              : const [
                  BoxShadow(color: Color(0x40000000), blurRadius: 5),
                ],
        ),
        child: LiquidGlass(
          borderRadius: BorderRadius.circular(r.s(50)),
          fillColor: fillColor,
          frostBlur: 7.5,
          refraction: false,
          child: SizedBox(
            height: r.y(40),
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.tabSwitch,
                curve: AppMotion.enter,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontWeight: FontWeight.w700,
                  fontSize: r.f(17),
                  color: selected ? _pink : visuals.heading,
                ),
                child: Text(label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balanceNumber, required this.r});

  final String balanceNumber;
  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    return RepaintBoundary(
      child: Container(
        height: r.y(102),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(10)),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0xFF452032) : const Color(0xFFF7D6E3),
              blurRadius: 3,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: -r.y(13),
              width: r.x(127.1),
              height: r.y(90.2),
              child: IgnorePointer(
                child: Image.asset(
                  AppAssets.shopBalanceSplatLeft,
                  fit: BoxFit.fill,
                  cacheWidth: 256,
                  gaplessPlayback: true,
                ),
              ),
            ),
            Positioned(
              left: r.x(77),
              top: -r.y(1),
              width: r.x(269.8),
              height: r.y(58.1),
              child: IgnorePointer(
                child: Image.asset(
                  AppAssets.shopBalanceSplatTop,
                  fit: BoxFit.fill,
                  cacheWidth: 384,
                  gaplessPlayback: true,
                ),
              ),
            ),
            Positioned(
              left: r.x(134),
              top: r.y(31),
              width: r.x(127.1),
              height: r.y(90.2),
              child: IgnorePointer(
                child: Image.asset(
                  AppAssets.shopBalanceSplatBottom,
                  fit: BoxFit.fill,
                  cacheWidth: 256,
                  gaplessPlayback: true,
                ),
              ),
            ),
            Positioned(
              left: r.x(252),
              top: -r.y(48),
              width: r.x(184),
              height: r.y(207.4),
              child: IgnorePointer(
                child: Image.asset(
                  isDark ? AppAssets.shopPawsDark : AppAssets.shopPawsLight,
                  fit: BoxFit.fill,
                  cacheWidth: 320,
                  gaplessPlayback: true,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              r.x(18),
              r.y(14),
              r.x(18),
              r.y(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'БАЛАНС:',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(16),
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    letterSpacing: r.f(0.48),
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: r.y(4)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: balanceNumber,
                          style: TextStyle(
                            fontFamily: 'UNCAGE',
                            fontSize: r.f(42),
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            letterSpacing: r.f(1.26),
                            color: _pink,
                          ),
                        ),
                        TextSpan(
                          text: ' баллов',
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(16),
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            letterSpacing: r.f(0.48),
                            color: visuals.heading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _SearchAndFilterBar extends StatelessWidget {
  const _SearchAndFilterBar({
    required this.r,
    required this.isDark,
    required this.filterActive,
    required this.onSearchChanged,
    required this.onFilterTap,
  });

  final AppResponsive r;
  final bool isDark;
  final bool filterActive;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return BackdropGroup(
      child: Row(
        children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r.s(15)),
              boxShadow: const [
                BoxShadow(color: Color(0x40000000), blurRadius: 4),
              ],
            ),
            child: LiquidGlass(
              borderRadius: BorderRadius.circular(r.s(15)),
              fillColor: isDark
                  ? _darkChip.withValues(alpha: .70)
                  : Colors.white.withValues(alpha: .80),
              frostBlur: 7.5,
              refraction: false,
              child: SizedBox(
                height: r.y(40),
                child: TextField(
                  onChanged: onSearchChanged,
                  style: TextStyle(fontSize: r.f(14), color: visuals.heading),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: r.y(10)),
                    prefixIcon: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.x(10),
                        vertical: r.y(8),
                      ),
                      child: SvgPicture.asset(
                        AppAssets.search,
                        width: r.s(24),
                        height: r.s(24),
                        colorFilter: ColorFilter.mode(
                          visuals.heading,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: r.x(44),
                      minHeight: r.y(40),
                    ),
                    hintText: 'Поиск предложений...',
                    hintStyle: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(14),
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? const Color(0xFFCCCCCC)
                          : const Color(0xFF4D4D4D),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        GestureDetector(
          onTap: onFilterTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r.s(15)),
              boxShadow: const [
                BoxShadow(color: Color(0x40000000), blurRadius: 4),
              ],
            ),
            child: LiquidGlass(
              borderRadius: BorderRadius.circular(r.s(15)),
              fillColor: filterActive
                  ? (isDark ? _darkSurface : visuals.pill)
                  : (isDark
                        ? _darkChip.withValues(alpha: .70)
                        : Colors.white.withValues(alpha: .80)),
              frostBlur: 7.5,
              refraction: false,
              child: SizedBox(
                width: r.x(50),
                height: r.y(40),
                child: Center(
                  child: SvgPicture.asset(
                    AppAssets.filter,
                    width: r.s(24),
                    height: r.s(24),
                    colorFilter: ColorFilter.mode(
                      filterActive ? _pink : visuals.heading,
                      BlendMode.srcIn,
                    ),
                  ),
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

class _PointsPriceText extends StatelessWidget {
  const _PointsPriceText({required this.cost, required this.r});

  final int cost;
  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$cost',
              style: TextStyle(
                fontFamily: 'UNCAGE',
                fontSize: r.f(28),
                height: 1.0,
                fontWeight: FontWeight.w700,
                letterSpacing: r.f(0.84),
                color: _pink,
              ),
            ),
            TextSpan(
              text: ' баллов',
              style: TextStyle(
                fontFamily: 'UNCAGE',
                fontSize: r.f(12),
                height: 1.0,
                fontWeight: FontWeight.w700,
                letterSpacing: r.f(0.36),
                color: visuals.heading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscountCard extends StatelessWidget {
  const _DiscountCard({
    required this.item,
    required this.r,
    required this.onStartRoute,
  });

  final _DiscountItem item;
  final AppResponsive r;
  final VoidCallback onStartRoute;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    return Container(
      height: r.y(188),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(10)),
        boxShadow: visuals.cardShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            width: r.x(34.9),
            height: r.y(165),
            child: IgnorePointer(
              child: Image.asset(
                AppAssets.shopCardSplatRight,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(r.x(8), r.y(8.6), r.x(12), r.y(8.6)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: r.x(188),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(r.s(8)),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          item.asset,
                          fit: BoxFit.cover,
                          cacheWidth: 540,
                          gaplessPlayback: true,
                        ),
                        Positioned(
                          left: r.x(5),
                          top: r.y(5.4),
                          child: Container(
                            height: r.y(17),
                            padding: EdgeInsets.symmetric(horizontal: r.x(7)),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: visuals.card,
                              borderRadius: BorderRadius.circular(r.s(10)),
                            ),
                            child: Text(
                              item.venue,
                              style: TextStyle(
                                fontFamily: 'UNCAGE',
                                fontSize: r.f(item.venueSize),
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                color: visuals.heading,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: r.x(6),
                          top: r.y(5.4),
                          child: Container(
                            height: r.y(15),
                            padding: EdgeInsets.symmetric(horizontal: r.x(7)),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _pink,
                              borderRadius: BorderRadius.circular(r.s(8)),
                            ),
                            child: Text(
                              item.discount,
                              style: TextStyle(
                                fontFamily: 'UNCAGE',
                                fontSize: r.f(10),
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: r.x(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Arial',
                          fontSize: r.f(16),
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                      SizedBox(height: r.y(5)),
                      Expanded(
                        child: Text(
                          item.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(12),
                            height: 16 / 12,
                            color: isDark
                                ? const Color(0xFFE8E3E6)
                                : Colors.black.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      _PointsPriceText(cost: item.cost, r: r),
                      SizedBox(height: r.y(8)),
                      SizedBox(
                        height: r.y(30),
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onStartRoute,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _pink,
                            foregroundColor: isDark
                                ? const Color(0xFFE8DFE4)
                                : Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: const StadiumBorder(),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Начать маршрут',
                              style: TextStyle(
                                fontFamily: 'Russo One',
                                fontSize: r.f(12),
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
                    ],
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

class _MerchCard extends StatelessWidget {
  const _MerchCard({
    required this.item,
    required this.r,
    required this.selectedSize,
    required this.onSelectSize,
    required this.onRedeem,
  });

  final _MerchItem item;
  final AppResponsive r;
  final String selectedSize;
  final ValueChanged<String> onSelectSize;
  final VoidCallback onRedeem;

  static const _sizes = ['S', 'M', 'L', 'XL'];

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Container(
      height: r.y(248),
      padding: EdgeInsets.fromLTRB(r.x(9), r.y(9), r.x(10), r.y(9)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(10)),
        boxShadow: visuals.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: r.x(208),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(r.s(8)),
              child: Image.asset(
                item.asset,
                fit: BoxFit.cover,
                cacheWidth: 640,
                gaplessPlayback: true,
              ),
            ),
          ),
          SizedBox(width: r.x(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(16),
                    height: 20 / 16,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: r.y(6)),
                Expanded(
                  child: Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(12),
                      height: 16 / 12,
                      color: isDark
                          ? const Color(0xFFE8E2E5)
                          : Colors.black.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                _PointsPriceText(cost: item.cost, r: r),
                SizedBox(height: r.y(4)),
                Text(
                  'Размер:',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(12),
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: r.y(4)),
                Row(
                  children: [
                    for (var i = 0; i < _sizes.length; i++) ...[
                      if (i > 0) SizedBox(width: r.x(6)),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => onSelectSize(_sizes[i]),
                          child: Container(
                            height: r.y(24),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selectedSize == _sizes[i]
                                  ? (isDark ? _darkSurface : visuals.pill)
                                  : (isDark ? _darkChip : Colors.white),
                              borderRadius: BorderRadius.circular(r.s(5)),
                              boxShadow: selectedSize == _sizes[i]
                                  ? null
                                  : const [
                                      BoxShadow(
                                        color: Color(0x40000000),
                                        blurRadius: 4,
                                      ),
                                    ],
                            ),
                            child: Text(
                              _sizes[i],
                              style: TextStyle(
                                fontFamily: 'UNCAGE',
                                fontSize: r.f(12),
                                fontWeight: FontWeight.w700,
                                color: selectedSize == _sizes[i]
                                    ? _pink
                                    : visuals.heading,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: r.y(10)),
                SizedBox(
                  height: r.y(24),
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onRedeem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pink,
                      foregroundColor: isDark
                          ? const Color(0xFFE8E2E5)
                          : Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: const StadiumBorder(),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Обменять баллы',
                        style: TextStyle(
                          fontFamily: 'Russo One',
                          fontSize: r.f(12),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscountItem {
  const _DiscountItem({
    required this.venue,
    required this.venueSize,
    required this.discount,
    required this.title,
    required this.description,
    required this.cost,
    required this.asset,
  });

  final String venue;
  final double venueSize;
  final String discount;
  final String title;
  final String description;
  final int cost;
  final String asset;
}

class _MerchItem {
  const _MerchItem({
    required this.title,
    required this.description,
    required this.cost,
    required this.asset,
  });

  final String title;
  final String description;
  final int cost;
  final String asset;
}

const _discounts = [
  _DiscountItem(
    venue: 'surf coffee',
    venueSize: 10,
    discount: '-20%',
    title: 'Скидка в Surf Coffee',
    description:
        'Скидка 20% на всё меню кофе и десертов в любой кофейне сети Surf Coffee.',
    cost: 450,
    asset: AppAssets.shopSurfCoffee,
  ),
  _DiscountItem(
    venue: 'бардак',
    venueSize: 12,
    discount: '-10%',
    title: 'Скидка в Бардак',
    description: 'Скидка 10% на всё меню и напитков в баре Бардак.',
    cost: 300,
    asset: AppAssets.shopBardak,
  ),
];

const _merchItems = [
  _MerchItem(
    title: 'Худи “Городской исследователь”',
    description:
        'Удобное худи с капюшоном и принтом для настоящих городских искателей.',
    cost: 450,
    asset: AppAssets.shopHoodie,
  ),
  _MerchItem(
    title: 'Футболка “ГуляйГород”',
    description:
        'Удобная футболка с принтом для настоящих городских искателей.',
    cost: 300,
    asset: AppAssets.shopTshirt,
  ),
];
