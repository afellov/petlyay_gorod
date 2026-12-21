import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PendingMapTarget {
  const PendingMapTarget({
    required this.spotId,
    this.autoStartRoute = false,
    this.nonce = 0,
  });

  final String spotId;
  final bool autoStartRoute;
  final int nonce;
}

/// Shared client-side frontend state for XP, points, completed spots,
/// favorites, walked distance, and cross-tab navigation to Map routes.
/// Designed so backend sync can plug cleanly into these getters/mutations later.
class AppProgressController extends ChangeNotifier {
  AppProgressController._();

  static final AppProgressController instance = AppProgressController._();

  static const _kXpKey = 'walk_city_xp_v1';
  static const _kPointsKey = 'walk_city_points_v1';
  static const _kWalkedMetersKey = 'walk_city_walked_m_v1';
  static const _kCompletedSpotsKey = 'walk_city_completed_spots_v1';
  static const _kFavoriteSpotsKey = 'walk_city_favorite_spots_v1';
  static const _kPurchasedRewardsKey = 'walk_city_purchased_rewards_v1';

  int _xp = 70;
  int _points = 2300;
  int _walkedMeters = 350000;
  final Set<String> _completedSpotIds = {'fortress'};
  final Set<String> _favoriteSpotIds = {'evraz', 'writer'};
  final Set<String> _purchasedRewardIds = {};
  bool _initialized = false;
  int _launchNonce = 0;

  final ValueNotifier<PendingMapTarget?> pendingMapTarget = ValueNotifier(null);

  int get xp => _xp;
  int get points => _points;
  int get walkedMeters => _walkedMeters;
  int get completedRoutesCount => 139 + _completedSpotIds.length;
  int get purchasesCount => 3 + _purchasedRewardIds.length;
  Set<String> get completedSpotIds => Set.unmodifiable(_completedSpotIds);
  Set<String> get favoriteSpotIds => Set.unmodifiable(_favoriteSpotIds);
  Set<String> get purchasedRewardIds => Set.unmodifiable(_purchasedRewardIds);

  int get level => 1 + (_xp ~/ 100);
  int get rankPlace => (36 - (_xp ~/ 100)).clamp(1, 35);

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _xp = prefs.getInt(_kXpKey) ?? _xp;
      _points = prefs.getInt(_kPointsKey) ?? _points;
      _walkedMeters = prefs.getInt(_kWalkedMetersKey) ?? _walkedMeters;
      final completed = prefs.getStringList(_kCompletedSpotsKey);
      if (completed != null) {
        _completedSpotIds
          ..clear()
          ..addAll(completed);
      }
      final favorites = prefs.getStringList(_kFavoriteSpotsKey);
      if (favorites != null) {
        _favoriteSpotIds
          ..clear()
          ..addAll(favorites);
      }
      final purchases = prefs.getStringList(_kPurchasedRewardsKey);
      if (purchases != null) {
        _purchasedRewardIds
          ..clear()
          ..addAll(purchases);
      }
      notifyListeners();
    } catch (_) {}
  }

  void requestOpenSpotOnMap(String spotId, {bool autoStartRoute = true}) {
    _launchNonce++;
    pendingMapTarget.value = PendingMapTarget(
      spotId: spotId,
      autoStartRoute: autoStartRoute,
      nonce: _launchNonce,
    );
  }

  bool isSpotFavorite(String spotId) => _favoriteSpotIds.contains(spotId);

  bool isSpotCompleted(String spotId) => _completedSpotIds.contains(spotId);

  void toggleFavoriteSpot(String spotId) {
    if (!_favoriteSpotIds.add(spotId)) {
      _favoriteSpotIds.remove(spotId);
    }
    notifyListeners();
    _persist();
  }

  void recordRouteProgress({
    required String spotId,
    required int gainedXp,
    required int gainedPoints,
    int walkedMetersDelta = 0,
    bool completed = false,
  }) {
    _xp += gainedXp;
    _points += gainedPoints;
    if (walkedMetersDelta > 0) {
      _walkedMeters += walkedMetersDelta;
    }
    if (completed) {
      _completedSpotIds.add(spotId);
    }
    notifyListeners();
    _persist();
  }

  bool spendPointsForReward(String rewardId, int cost) {
    if (_points < cost) return false;
    _points -= cost;
    _purchasedRewardIds.add(rewardId);
    notifyListeners();
    _persist();
    return true;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kXpKey, _xp);
      await prefs.setInt(_kPointsKey, _points);
      await prefs.setInt(_kWalkedMetersKey, _walkedMeters);
      await prefs.setStringList(
        _kCompletedSpotsKey,
        _completedSpotIds.toList(growable: false),
      );
      await prefs.setStringList(
        _kFavoriteSpotsKey,
        _favoriteSpotIds.toList(growable: false),
      );
      await prefs.setStringList(
        _kPurchasedRewardsKey,
        _purchasedRewardIds.toList(growable: false),
      );
    } catch (_) {}
  }
}
