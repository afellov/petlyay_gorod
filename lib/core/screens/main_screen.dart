import 'dart:async';

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/route_intro_overlay.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/evraz/presentation/widgets/evraz_widgets.dart';
import 'package:walk_city/features/home/presentation/screens/home_screen.dart';
import 'package:walk_city/features/map/presentation/screens/map_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/favorites_gallery_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/support_chat_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/rating_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_edit_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/change_password_screen.dart';
import 'package:walk_city/features/qr/presentation/screens/qr_code_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/login_screen.dart';
import 'package:walk_city/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:walk_city/features/events/presentation/screens/events_screen.dart';
import 'package:walk_city/features/comments/presentation/screens/comments_screen.dart';
import 'package:walk_city/features/mini_game/screens/cat_city_game_screen.dart';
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
  bool _showChangePassword = false;
  bool _showQr = false;
  bool _showFavorites = false;
  bool _showSupport = false;
  bool _showMiniGame = false;
  bool _showRouteIntro = false;
  bool _showEvrazSplash = false;
  bool _didPreloadRouteIntro = false;
  final ValueNotifier<bool> _mapReadyNotifier = ValueNotifier(false);
  final ValueNotifier<int> _evrazLaunchNotifier = ValueNotifier<int>(0);

  static final Map<Key, int> _overlayDepths = <Key, int>{
    const ValueKey('overlay_none'): 0,
    const ValueKey('overlay_profile_data'): 1,
    const ValueKey('overlay_change_password'): 2,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPreloadRouteIntro) {
      _didPreloadRouteIntro = true;
      final bindingName = WidgetsBinding.instance.runtimeType.toString();
      if (!bindingName.contains('Test')) {
        unawaited(RouteIntroOverlay.preload(context).then((_) {}, onError: (_) {}));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            unawaited(_warmImageCache());
          }
        });
      }
    }
  }

  Future<void> _warmImageCache() async {
    final warmup = <({String asset, int width})>[
      (asset: AppAssets.legendFortress, width: 960),
      (asset: AppAssets.evrazRouteBanner, width: 960),
      (asset: AppAssets.evrazTaskThumb, width: 480),
      (asset: AppAssets.profilePodiumDark, width: 640),
      (asset: AppAssets.profilePodiumLight, width: 640),
      (asset: AppAssets.profileAvatarGlowOuter, width: 720),
      (asset: AppAssets.profileAvatarSample, width: 420),
      (asset: AppAssets.profileAvatarSample, width: 160),
      (asset: AppAssets.ratingRow5, width: 160),
      (asset: AppAssets.shopSurfCoffee, width: 540),
      (asset: AppAssets.shopBardak, width: 540),
      (asset: AppAssets.shopHoodie, width: 540),
      (asset: AppAssets.shopTshirt, width: 540),
    ];
    for (final entry in warmup) {
      if (!mounted) return;
      await precacheImage(
        ResizeImage.resizeIfNeeded(entry.width, null, AssetImage(entry.asset)),
        context,
      ).then((_) {}, onError: (_) {});
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
  }

  @override
  void dispose() {
    _mapReadyNotifier.dispose();
    _evrazLaunchNotifier.dispose();
    super.dispose();
  }

  void _openMapWithIntro() {
    if (_showRouteIntro || _showEvrazSplash) return;
    setState(() => _showRouteIntro = true);
  }

  void _openEvrazRouteWithSplash() {
    if (_showEvrazSplash || _showRouteIntro) return;
    setState(() => _showEvrazSplash = true);
  }

  void _switchToMapTab() {
    if (!mounted) return;
    setState(() {
      _showEvents = false;
      _initialEventIndex = null;
      _showRating = false;
      _showComments = false;
      _showProfileData = false;
      _showChangePassword = false;
      _showQr = false;
      _showFavorites = false;
      _showSupport = false;
      _showMiniGame = false;
      _currentIndex = 2;
    });
  }

  String get _activeTitle {
    if (_showChangePassword) return 'ИЗМЕНИТЬ ПАРОЛЬ';
    if (_showProfileData) return 'ДАННЫЕ';
    if (_showComments) return 'КОММЕНТАРИИ';
    if (_showQr) return 'QR-КОД';
    if (_showFavorites) return 'ПОНРАВИВШЕЕСЯ';
    if (_showSupport) return 'ПОДДЕРЖКА';
    if (_showMiniGame) return 'ИГРА';
    if (_showRating) return 'РЕЙТИНГ';
    if (_showEvents) return 'АФИША';
    return switch (_currentIndex) {
      0 => 'ГЛАВНАЯ',
      1 => 'ЗАДАНИЯ',
      2 => 'КАРТА',
      3 => 'МАГАЗИН',
      _ => 'ПРОФИЛЬ',
    };
  }

  bool get _hasOverlay =>
      _showChangePassword ||
      _showProfileData ||
      _showComments ||
      _showQr ||
      _showFavorites ||
      _showSupport ||
      _showMiniGame ||
      _showRating ||
      _showEvents;

  @override
  Widget build(BuildContext context) {
    final isLandscape = CustomBottomNavBar.isLandscapeDock(context);
    final navClearance = CustomBottomNavBar.clearanceHeight(
      context,
      MediaQuery.paddingOf(context).bottom,
    );
    final sideRailClearance = CustomBottomNavBar.sideRailWidth(context);
    final navWidget = CustomBottomNavBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        setState(() {
          _currentIndex = index;
          _showEvents = false;
          _initialEventIndex = null;
          _showRating = false;
          _showComments = false;
          _showProfileData = false;
          _showChangePassword = false;
          _showQr = false;
          _showFavorites = false;
          _showSupport = false;
          _showMiniGame = false;
        });
      },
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
              !_showProfileData &&
              !_showChangePassword &&
              !_showQr &&
              !_showFavorites &&
              !_showSupport &&
              !_showMiniGame,
          onPopInvokedWithResult: (didPop, _) {
            if (_showRouteIntro) return;
            if (!didPop && _showChangePassword) {
              setState(() => _showChangePassword = false);
            } else if (!didPop && _showProfileData) {
              setState(() => _showProfileData = false);
            } else if (!didPop && _showQr) {
              setState(() => _showQr = false);
            } else if (!didPop && _showFavorites) {
              setState(() => _showFavorites = false);
            } else if (!didPop && _showSupport) {
              setState(() => _showSupport = false);
            } else if (!didPop && _showMiniGame) {
              setState(() => _showMiniGame = false);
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
        body: SharedAppBarScope(
          hosted: true,
          child: ValueListenableBuilder<bool>(
              valueListenable: CustomBottomNavBar.dockOnRightNotifier,
              builder: (context, dockOnRight, child) => BottomNavClearance(
                pillTopFromBottom: navClearance,
                leftRailClearance: isLandscape && !dockOnRight
                    ? sideRailClearance
                    : 0.0,
                rightRailClearance: isLandscape && dockOnRight
                    ? sideRailClearance
                    : 0.0,
                child: child!,
              ),
              child: Column(
                children: [
                  if (!isLandscape)
                    CustomAppBar(
                      title: _activeTitle,
                      showUnreadDot: _currentIndex == 0 && !_hasOverlay,
                      hosted: true,
                    ),
                  if (isLandscape)
                    SizedBox(
                      height: MediaQuery.paddingOf(context).top >
                              MediaQuery.viewPaddingOf(context).top
                          ? MediaQuery.paddingOf(context).top
                          : MediaQuery.viewPaddingOf(context).top,
                    ),
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        TickerMode(
                enabled:
                    !_showProfileData &&
                    !_showChangePassword &&
                    !_showQr &&
                    !_showFavorites &&
                    !_showSupport &&
                    !_showMiniGame &&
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
                      onOpenEvraz: _openEvrazRouteWithSplash,
                      onOpenShop: () => setState(() => _currentIndex = 3),
                    ),
                    MapScreen(
                      evrazLaunchTrigger: _evrazLaunchNotifier,
                      active:
                          _currentIndex == 2 &&
                          !_showProfileData &&
                          !_showChangePassword &&
                          !_showQr &&
                          !_showFavorites &&
                          !_showSupport &&
                          !_showMiniGame &&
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
                      onShowQr: () => setState(() => _showQr = true),
                      onShowFavorites: () =>
                          setState(() => _showFavorites = true),
                      onSupport: () => setState(() => _showSupport = true),
                      onOpenGame: () => setState(() => _showMiniGame = true),
                    ),
                  ],
                ),
              ),
              FluidOverlaySwitcher(
                depths: _overlayDepths,
                child: _showChangePassword
                    ? ChangePasswordScreen(
                        key: const ValueKey('overlay_change_password'),
                        onBack: () =>
                            setState(() => _showChangePassword = false),
                      )
                    : _showProfileData
                    ? ProfileEditScreen(
                        key: const ValueKey('overlay_profile_data'),
                        onBack: () => setState(() => _showProfileData = false),
                        onChangePassword: () =>
                            setState(() => _showChangePassword = true),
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
                    : _showQr
                    ? QrCodeScreen(
                        key: const ValueKey('overlay_qr'),
                        onBack: () => setState(() => _showQr = false),
                      )
                    : _showFavorites
                    ? FavoritesGalleryScreen(
                        key: const ValueKey('overlay_favorites'),
                        onBack: () => setState(() => _showFavorites = false),
                      )
                    : _showSupport
                    ? SupportScreen(
                        key: const ValueKey('overlay_support'),
                        onBack: () => setState(() => _showSupport = false),
                      )
                    : _showMiniGame
                    ? CatCityGameScreen(
                        key: const ValueKey('overlay_mini_game'),
                        onBack: () => setState(() => _showMiniGame = false),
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
              if (isLandscape)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: navWidget,
                ),
            ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        bottomNavigationBar: isLandscape ? null : navWidget,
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
        if (_showEvrazSplash)
          EvrazSplashOverlay(
            isMapReady: _mapReadyNotifier,
            onSwitchToMap: () {
              _switchToMapTab();
              _evrazLaunchNotifier.value++;
            },
            onFinished: () {
              if (mounted) {
                setState(() => _showEvrazSplash = false);
              }
            },
          ),
      ],
    );
  }
}