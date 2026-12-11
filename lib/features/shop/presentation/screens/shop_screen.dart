import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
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
  int _balance = 2300;
  String _searchQuery = '';
  int _maxPriceFilter = 0; // 0 = all, 350 = <=350, 500 = <=500
  final Map<int, String> _selectedSizes = {0: 'L', 1: 'L'};

  void _redeem(String itemTitle, int cost, {String? size}) {
    if (_balance < cost) {
      showPinkAlert(
        context,
        message:
            'Недостаточно баллов! Проходите задания, чтобы накопить больше.',
      );
      return;
    }
    setState(() => _balance -= cost);
    final sizeInfo = size != null ? ' (размер $size)' : '';
    showPinkAlert(
      context,
      message: 'Вы обменяли $cost баллов на «$itemTitle»$sizeInfo!',
    );
  }

  String _formatBalance(int value) {
    final s = value.toString();
    if (s.length <= 3) return '$s баллов';
    final prefix = s.substring(0, s.length - 3);
    final suffix = s.substring(s.length - 3);
    return '$prefix $suffix баллов';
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
                              _BalanceCard(
                                balanceText: _formatBalance(_balance),
                                r: r,
                              ),
                              SizedBox(height: r.y(24)),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 260),
                                reverseDuration: const Duration(
                                  milliseconds: 200,
                                ),
                                switchInCurve: kFluidCurve,
                                switchOutCurve: Curves.easeOut,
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
                                              onRedeem: () => _redeem(
                                                _filteredDiscounts[i].title,
                                                _filteredDiscounts[i].cost,
                                              ),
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
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        visuals.page.withValues(alpha: 0.78),
                                        visuals.page.withValues(alpha: 0.35),
                                        visuals.page.withValues(alpha: 0.0),
                                      ],
                                      stops: const [0.0, 0.55, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                sidePad,
                                r.y(32),
                                sidePad,
                                r.y(16),
                              ),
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
                          ],
                        ),
                      ),
                    ],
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
              ? _darkSurface.withValues(alpha: .88)
              : _darkChip.withValues(alpha: .78))
        : (selected ? visuals.pill : visuals.card.withValues(alpha: .85));

    return PressScale(
      onTap: onTap,
      pressedScale: 0.96,
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(r.s(50)),
        fillColor: fillColor,
        frostBlur: 5.0,
        refraction: false,
        child: SizedBox(
          height: r.y(40),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              curve: kFluidCurve,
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
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balanceText, required this.r});

  final String balanceText;
  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    return Container(
      height: r.y(102),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(10)),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? const Color(0xFF452032).withValues(alpha: .8)
                : const Color(0xFFF7D6E3),
            blurRadius: 6,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -r.x(12),
            top: -r.y(14),
            bottom: -r.y(14),
            width: r.x(155),
            child: Opacity(
              opacity: isDark ? 0.45 : 0.75,
              child: Image.asset(
                'assets/images/onboarding/halftone_bg.png',
                fit: BoxFit.cover,
                color: _pink,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.x(18),
              vertical: r.y(14),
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
                    fontWeight: FontWeight.w700,
                    letterSpacing: r.f(0.48),
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: r.y(6)),
                Text(
                  balanceText,
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: r.f(22),
                    fontWeight: FontWeight.w700,
                    letterSpacing: r.f(0.48),
                    color: visuals.heading,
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
    return Row(
      children: [
        Expanded(
          child: Container(
            height: r.y(40),
            decoration: BoxDecoration(
              color: isDark
                  ? _darkChip.withValues(alpha: .85)
                  : Colors.white.withValues(alpha: .9),
              borderRadius: BorderRadius.circular(r.s(15)),
              boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
            ),
            child: TextField(
              onChanged: onSearchChanged,
              style: TextStyle(fontSize: r.f(14), color: visuals.heading),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: r.y(10)),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: r.s(22),
                  color: visuals.heading,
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
        SizedBox(width: r.x(12)),
        GestureDetector(
          onTap: onFilterTap,
          child: Container(
            width: r.x(50),
            height: r.y(40),
            decoration: BoxDecoration(
              color: filterActive
                  ? (isDark ? _darkSurface : visuals.pill)
                  : (isDark
                        ? _darkChip.withValues(alpha: .85)
                        : Colors.white.withValues(alpha: .9)),
              borderRadius: BorderRadius.circular(r.s(15)),
              boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
            ),
            alignment: Alignment.center,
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
      ],
    );
  }
}

class _DiscountCard extends StatelessWidget {
  const _DiscountCard({
    required this.item,
    required this.r,
    required this.onRedeem,
  });

  final _DiscountItem item;
  final AppResponsive r;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      height: r.y(188),
      padding: EdgeInsets.fromLTRB(r.x(8), r.y(8), r.x(12), r.y(8)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(10)),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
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
                  SvgPicture.asset(item.asset, fit: BoxFit.cover),
                  Positioned(
                    left: r.x(5),
                    top: r.y(5),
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
                          fontSize: r.f(10),
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: r.x(6),
                    top: r.y(5),
                    child: Container(
                      height: r.y(16),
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
                    height: 1.05,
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
                      color: visuals.body,
                    ),
                  ),
                ),
                Text(
                  '${item.cost} баллов',
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: r.f(22),
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: _pink,
                  ),
                ),
                SizedBox(height: r.y(8)),
                SizedBox(
                  height: r.y(30),
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onRedeem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pink,
                      foregroundColor: Colors.white,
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
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: r.x(208),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(r.s(8)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF371727), Color(0xFF1F1A20)]
                        : const [Color(0xFFFCE4ED), Color(0xFFF7D6E3)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, size: r.s(74), color: _pink),
                    SizedBox(height: r.y(8)),
                    Text(
                      'ГУЛЯЙ ГОРОД',
                      style: TextStyle(
                        fontFamily: 'UNCAGE',
                        fontSize: r.f(11),
                        fontWeight: FontWeight.w700,
                        color: visuals.heading,
                      ),
                    ),
                  ],
                ),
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
                    height: 1.15,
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
                      color: visuals.body,
                    ),
                  ),
                ),
                Text(
                  '${item.cost} баллов',
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: r.f(22),
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: _pink,
                  ),
                ),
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
                                  : [
                                      BoxShadow(
                                        color: visuals.shadow,
                                        blurRadius: 3,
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
                      foregroundColor: Colors.white,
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
    required this.discount,
    required this.title,
    required this.description,
    required this.cost,
    required this.asset,
  });

  final String venue;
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
    required this.icon,
  });

  final String title;
  final String description;
  final int cost;
  final IconData icon;
}

const _discounts = [
  _DiscountItem(
    venue: 'surf coffee',
    discount: '-20%',
    title: 'Скидка в Surf Coffee',
    description:
        'Скидка 20% на всё меню кофе и десертов в любой кофейне сети Surf Coffee.',
    cost: 450,
    asset: 'assets/images/tasks/surf_placeholder.svg',
  ),
  _DiscountItem(
    venue: 'бардак',
    discount: '-10%',
    title: 'Скидка в Бардак',
    description: 'Скидка 10% на всё меню и напитков в баре Бардак.',
    cost: 300,
    asset: 'assets/images/tasks/bardak_placeholder.svg',
  ),
];

const _merchItems = [
  _MerchItem(
    title: 'Худи “Городской исследователь”',
    description:
        'Удобное худи с капюшоном и принтом для настоящих городских искателей.',
    cost: 450,
    icon: Icons.checkroom_rounded,
  ),
  _MerchItem(
    title: 'Футболка “ГуляйГород”',
    description:
        'Удобная футболка с принтом для настоящих городских искателей.',
    cost: 300,
    icon: Icons.dry_cleaning_rounded,
  ),
];
