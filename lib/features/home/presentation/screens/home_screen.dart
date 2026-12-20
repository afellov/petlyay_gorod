import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/home/presentation/widgets/add_legend_sheet.dart';
import 'package:walk_city/features/home/presentation/widgets/events_preview_section.dart';
import 'package:walk_city/features/home/presentation/widgets/legend_section.dart';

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
        LegendSection(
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
        ShareLegendBanner(
          r: r,
          onAdd: () => showAddLegendSheet(context),
        ),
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
                  child: SideRailInset(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(flex: 11, child: legendBlock),
                                      const SizedBox(width: 24),
                                      Expanded(
                                        flex: 10,
                                        child: EventsSection(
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
                                      EventsSection(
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
              ),
            ],
          ),
        ],
      ),
    );
  }
}
