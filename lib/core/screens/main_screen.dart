import 'package:flutter/material.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/features/home/presentation/screens/home_screen.dart';
import 'package:walk_city/features/map/presentation/screens/map_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/rating_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_edit_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/login_screen.dart';
import 'package:walk_city/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:walk_city/features/events/presentation/screens/events_screen.dart';
import 'package:walk_city/features/comments/presentation/screens/comments_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _showEvents = false;
  bool _showRating = false;
  bool _showComments = false;
  bool _showProfileData = false;

  // Список страниц.
  // При переключении индексов в навбаре будет показываться нужная страница
  final List<Widget> _screens = const [
    HomeScreen(),
    TasksScreen(),
    MapScreen(),
    SizedBox.shrink(),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop:
          _currentIndex == 0 &&
          !_showEvents &&
          !_showRating &&
          !_showComments &&
          !_showProfileData,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showProfileData) {
          setState(() => _showProfileData = false);
        } else if (!didPop && _showComments) {
          setState(() => _showComments = false);
        } else if (!didPop && _showRating) {
          setState(() => _showRating = false);
        } else if (!didPop && _showEvents) {
          setState(() => _showEvents = false);
        } else if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        // Keep the area around the floating island transparent.
        extendBody: true,
        body: _showProfileData
            ? ProfileEditScreen(
                onBack: () => setState(() => _showProfileData = false),
                onLogout: () => Navigator.of(context, rootNavigator: true)
                    .pushAndRemoveUntil(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                      (_) => false,
                    ),
              )
            : _showComments
            ? CommentsScreen(
                onBack: () => setState(() => _showComments = false),
              )
            : _showRating
            ? RatingScreen(onBack: () => setState(() => _showRating = false))
            : _showEvents
            ? EventsScreen(
                onBack: () => setState(() => _showEvents = false),
                onOpenMap: () => setState(() {
                  _showEvents = false;
                  _currentIndex = 2;
                }),
              )
            : IndexedStack(
                index: _currentIndex,
                children: [
                  HomeScreen(
                    onShowAllEvents: () => setState(() => _showEvents = true),
                    onShowComments: () => setState(() => _showComments = true),
                  ),
                  ..._screens.skip(1),
                  ProfileScreen(
                    onShowRating: () => setState(() => _showRating = true),
                    onEditData: () => setState(() => _showProfileData = true),
                  ),
                ],
              ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == 3) return;
            setState(() {
              _currentIndex = index;
              _showEvents = false;
              _showRating = false;
              _showComments = false;
              _showProfileData = false;
            });
          },
        ),
      ),
    );
  }
}
