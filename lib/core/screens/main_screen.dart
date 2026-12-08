import 'dart:async';

import 'package:flutter/material.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/route_intro_overlay.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/home/presentation/screens/home_screen.dart';
import 'package:walk_city/features/map/presentation/screens/map_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/rating_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_edit_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/login_screen.dart';
import 'package:walk_city/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:walk_city/features/events/presentation/screens/events_screen.dart';
import 'package:walk_city/features/comments/presentation/screens/comments_screen.dart';
import 'package:walk_city/features/shop/presentation/screens/shop_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _showEvents = false;
  int? _initialEventIndex;
  bool _showRating = false;
  bool _showComments = false;
  bool _showProfileData = false;
  bool _showRouteIntro = false;
  bool _didPreloadRouteIntro = false;
  final ValueNotifier<bool> _mapReadyNotifier = ValueNotifier(false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPreloadRouteIntro) {
      _didPreloadRouteIntro = true;
      final bindingName = WidgetsBinding.instance.runtimeType.toString();
      if (!bindingName.contains('Test')) {
        unawaited(RouteIntroOverlay.preload(context).then((_) {}, onError: (_) {}));
      }
    }
  }

  @override
  void dispose() {
    _mapReadyNotifier.dispose();
    super.dispose();
  }

  void _openMapWithIntro() {
    if (_showRouteIntro) return;
    setState(() => _showRouteIntro = true);
  }

  void _switchToMapTab() {
    if (!mounted) return;
    setState(() {
      _showEvents = false;
      _initialEventIndex = null;
      _showRating = false;
      _showComments = false;
      _showProfileData = false;
      _currentIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final navClearance = CustomBottomNavBar.clearanceHeight(
      context,
      MediaQuery.paddingOf(context).bottom,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        PopScope(
          canPop:
              !_showRouteIntro &&
              _currentIndex == 0 &&
              !_showEvents &&
              !_showRating &&
              !_showComments &&
              !_showProfileData,
          onPopInvokedWithResult: (didPop, _) {
            if (_showRouteIntro) return;
            if (!didPop && _showProfileData) {
              setState(() => _showProfileData = false);
            } else if (!didPop && _showComments) {
              setState(() => _showComments = false);
            } else if (!didPop && _showRating) {
              setState(() => _showRating = false);
            } else if (!didPop && _showEvents) {
              setState(() {
                _showEvents = false;
                _initialEventIndex = null;
              });
            } else if (!didPop && _currentIndex != 0) {
              setState(() => _currentIndex = 0);
            }
          },
          child: Scaffold(
        extendBody: true,
        body: BottomNavClearance(
          pillTopFromBottom: navClearance,
          child: Stack(
            fit: StackFit.expand,
            children: [
              TickerMode(
                enabled:
                    !_showProfileData &&
                    !_showComments &&
                    !_showRating &&
                    !_showEvents,
                child: FluidTabStack(
                  index: _currentIndex,
                  children: [
                    HomeScreen(
                      onShowAllEvents: () => setState(() {
                        _initialEventIndex = null;
                        _showEvents = true;
                      }),
                      onOpenEvent: (index) => setState(() {
                        _initialEventIndex = index;
                        _showEvents = true;
                      }),
                      onShowComments: () =>
                          setState(() => _showComments = true),
                    ),
                    TasksScreen(
                      onOpenMap: _openMapWithIntro,
                      onOpenShop: () => setState(() => _currentIndex = 3),
                    ),
                    MapScreen(
                      active:
                          _currentIndex == 2 &&
                          !_showProfileData &&
                          !_showComments &&
                          !_showRating &&
                          !_showEvents,
                      onMapReady: () => _mapReadyNotifier.value = true,
                    ),
                    ShopScreen(
                      onOpenMap: _openMapWithIntro,
                    ),
                    ProfileScreen(
                      onShowRating: () => setState(() => _showRating = true),
                      onEditData: () =>
                          setState(() => _showProfileData = true),
                    ),
                  ],
                ),
              ),
              FluidOverlaySwitcher(
                child: _showProfileData
                    ? ProfileEditScreen(
                        key: const ValueKey('overlay_profile_data'),
                        onBack: () => setState(() => _showProfileData = false),
                        onLogout: () =>
                            Navigator.of(context, rootNavigator: true)
                                .pushAndRemoveUntil(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                  (_) => false,
                                ),
                      )
                    : _showComments
                    ? CommentsScreen(
                        key: const ValueKey('overlay_comments'),
                        onBack: () => setState(() => _showComments = false),
                      )
                    : _showRating
                    ? RatingScreen(
                        key: const ValueKey('overlay_rating'),
                        onBack: () => setState(() => _showRating = false),
                      )
                    : _showEvents
                    ? EventsScreen(
                        key: ValueKey('overlay_events_${_initialEventIndex ?? -1}'),
                        initialExpandedIndex: _initialEventIndex,
                        onBack: () => setState(() {
                          _showEvents = false;
                          _initialEventIndex = null;
                        }),
                        onOpenMap: _openMapWithIntro,
                      )
                    : const SizedBox.shrink(key: ValueKey('overlay_none')),
              ),
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
              _showEvents = false;
              _initialEventIndex = null;
              _showRating = false;
              _showComments = false;
              _showProfileData = false;
            });
          },
        ),
          ),
        ),
        if (_showRouteIntro)
          RouteIntroOverlay(
            isMapReady: _mapReadyNotifier,
            onSwitchToMap: _switchToMapTab,
            onFinished: () {
              if (mounted) {
                setState(() => _showRouteIntro = false);
              }
            },
          ),
      ],
    );
  }
}
