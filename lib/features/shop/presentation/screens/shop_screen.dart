import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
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
        message: 'Недостаточно баллов! Проходите задания, чтобы накопить больше.',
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
                  child: LayoutBuilder(
                    builder: (context, viewport) {
                      final scale =
                          ((viewport.maxWidth - 32) / 408).clamp(.72, 1.0);
                      return Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              24 * scale,
                              16,
                              16 * scale,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ShopTab(
                                    label: 'Скидки',
                                    scale: scale,
                                    selected: !_showMerch,
                                    onTap: () =>
                                        setState(() => _showMerch = false),
                                  ),
                                ),
                                SizedBox(width: 12 * scale),
                                Expanded(
                                  child: _ShopTab(
                                    label: 'Мерч',
                                    scale: scale,
                                    selected: _showMerch,
                                    onTap: () =>
                                        setState(() => _showMerch = true),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                124,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _BalanceCard(
                                    balanceText: _formatBalance(_balance),
                                    scale: scale,
                                  ),
                                  SizedBox(height: 16 * scale),
                                  if (!_showMerch) ...[
                                    _SearchAndFilterBar(
                                      scale: scale,
                                      isDark: isDark,
                                      filterActive: _maxPriceFilter > 0,
                                      onSearchChanged: (v) =>
                                          setState(() => _searchQuery = v),
                                      onFilterTap: () => setState(() {
                                        _maxPriceFilter =
                                            _maxPriceFilter == 0 ? 350 : 0;
                                      }),
                                    ),
                                    SizedBox(height: 14 * scale),
                                    for (final item in _filteredDiscounts) ...[
                                      _DiscountCard(
                                        item: item,
                                        scale: scale,
                                        onRedeem: () =>
                                            _redeem(item.title, item.cost),
                                      ),
                                      SizedBox(height: 12 * scale),
                                    ],
                                    if (_filteredDiscounts.isEmpty)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 32,
                                        ),
                                        child: Text(
                                          'Предложения не найдены',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: visuals.muted,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                  ] else ...[
                                    for (var i = 0; i < _merchItems.length; i++) ...[
                                      _MerchCard(
                                        item: _merchItems[i],
                                        scale: scale,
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
                                      SizedBox(height: 12 * scale),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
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
    required this.scale,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double scale;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final radius = BorderRadius.circular(25);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: !visuals.dark && !selected
            ? const [BoxShadow(color: Color(0x24000000), blurRadius: 5)]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              height: 40 * scale,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: visuals.dark
                    ? (selected
                          ? _darkSurface.withValues(alpha: .85)
                          : _darkChip.withValues(alpha: .78))
                    : (selected ? visuals.pill : visuals.card),
                borderRadius: radius,
                border: visuals.dark
                    ? Border.all(
                        color: Colors.white.withValues(alpha: .10),
                        width: .5,
                      )
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontWeight: FontWeight.w700,
                  fontSize: 17 * scale,
                  color: selected ? _pink : visuals.heading,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balanceText, required this.scale});

  final String balanceText;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    return Container(
      height: 102 * scale,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(12),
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
            right: -12,
            top: -14,
            bottom: -14,
            width: 155 * scale,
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
              horizontal: 18 * scale,
              vertical: 14 * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'БАЛАНС:',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: 15 * scale,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: 6 * scale),
                Text(
                  balanceText,
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: 21 * scale,
                    fontWeight: FontWeight.w700,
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
    required this.scale,
    required this.isDark,
    required this.filterActive,
    required this.onSearchChanged,
    required this.onFilterTap,
  });

  final double scale;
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
            height: 42 * scale,
            decoration: BoxDecoration(
              color: isDark
                  ? _darkChip.withValues(alpha: .85)
                  : Colors.white.withValues(alpha: .9),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
            ),
            child: TextField(
              onChanged: onSearchChanged,
              style: TextStyle(fontSize: 14 * scale, color: visuals.heading),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10 * scale),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20 * scale,
                  color: visuals.heading,
                ),
                hintText: 'Поиск предложений...',
                hintStyle: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? const Color(0xFFCCCCCC)
                      : const Color(0xFF4D4D4D),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 12 * scale),
        GestureDetector(
          onTap: onFilterTap,
          child: Container(
            width: 50 * scale,
            height: 42 * scale,
            decoration: BoxDecoration(
              color: filterActive
                  ? (isDark ? _darkSurface : visuals.pill)
                  : (isDark
                        ? _darkChip.withValues(alpha: .85)
                        : Colors.white.withValues(alpha: .9)),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              AppAssets.filter,
              width: 22 * scale,
              height: 22 * scale,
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
    required this.scale,
    required this.onRedeem,
  });

  final _DiscountItem item;
  final double scale;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      height: 188 * scale,
      padding: EdgeInsets.all(8 * scale),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 168 * scale,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SvgPicture.asset(item.asset, fit: BoxFit.cover),
                  Positioned(
                    left: 6 * scale,
                    top: 6 * scale,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7 * scale,
                        vertical: 3 * scale,
                      ),
                      decoration: BoxDecoration(
                        color: visuals.card,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.venue,
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: 9 * scale,
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6 * scale,
                    top: 6 * scale,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7 * scale,
                        vertical: 3 * scale,
                      ),
                      decoration: BoxDecoration(
                        color: _pink,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.discount,
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: 9 * scale,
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
          SizedBox(width: 12 * scale),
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
                    fontSize: 15 * scale,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: 5 * scale),
                Expanded(
                  child: Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 11.5 * scale,
                      height: 1.25,
                      color: visuals.body,
                    ),
                  ),
                ),
                Text(
                  '${item.cost} баллов',
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.w700,
                    color: _pink,
                  ),
                ),
                SizedBox(height: 6 * scale),
                SizedBox(
                  height: 30 * scale,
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
                          fontSize: 12 * scale,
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
    required this.scale,
    required this.selectedSize,
    required this.onSelectSize,
    required this.onRedeem,
  });

  final _MerchItem item;
  final double scale;
  final String selectedSize;
  final ValueChanged<String> onSelectSize;
  final VoidCallback onRedeem;

  static const _sizes = ['S', 'M', 'L', 'XL'];

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Container(
      height: 248 * scale,
      padding: EdgeInsets.all(9 * scale),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 170 * scale,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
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
                    Icon(item.icon, size: 74 * scale, color: _pink),
                    SizedBox(height: 8 * scale),
                    Text(
                      'ГУЛЯЙ ГОРОД',
                      style: TextStyle(
                        fontFamily: 'UNCAGE',
                        fontSize: 11 * scale,
                        fontWeight: FontWeight.w700,
                        color: visuals.heading,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 12 * scale),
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
                    fontSize: 15 * scale,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: 5 * scale),
                Expanded(
                  child: Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 11.5 * scale,
                      height: 1.25,
                      color: visuals.body,
                    ),
                  ),
                ),
                Text(
                  '${item.cost} баллов',
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.w700,
                    color: _pink,
                  ),
                ),
                SizedBox(height: 4 * scale),
                Text(
                  'Размер:',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: 11.5 * scale,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: 4 * scale),
                Row(
                  children: [
                    for (var i = 0; i < _sizes.length; i++) ...[
                      if (i > 0) SizedBox(width: 5 * scale),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => onSelectSize(_sizes[i]),
                          child: Container(
                            height: 24 * scale,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selectedSize == _sizes[i]
                                  ? (isDark ? _darkSurface : visuals.pill)
                                  : (isDark ? _darkChip : Colors.white),
                              borderRadius: BorderRadius.circular(5),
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
                                fontSize: 11 * scale,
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
                SizedBox(height: 8 * scale),
                SizedBox(
                  height: 28 * scale,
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
                          fontSize: 12 * scale,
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
