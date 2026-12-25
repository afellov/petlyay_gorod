import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk_city/features/mini_game/data/game_venues.dart';
import 'package:walk_city/features/mini_game/models/game_models.dart';
import 'package:walk_city/features/mini_game/screens/cat_city_game_screen.dart';
import 'package:walk_city/features/mini_game/state/game_controller.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_screen.dart';

void main() {
  test('Full Cafe chain: drawer -> key -> cabinet -> recipe -> barista -> QR bonus', () {
    final c = GameController(venues: kGameVenues, syncWithAppProgress: false);
    expect(kGameVenues.length, 3);
    for (final v in kGameVenues) {
      expect(v.name.toLowerCase(), isNot(contains('surf')));
    }

    // Enter Cafe
    c.enterVenue(0);
    expect(c.isInsideVenue, isTrue);

    // Shelf is locked before getting key from drawer
    final shelf = c.activeVenue.hotspots.firstWhere((h) => h.id == 'cafe_shelf');
    c.interactWithHotspot(shelf);
    expect(c.isHotspotOpened('cafe_shelf'), isFalse);

    // Open drawer -> obtain key
    final drawer = c.activeVenue.hotspots.firstWhere((h) => h.id == 'cafe_drawer');
    c.interactWithHotspot(drawer);
    expect(c.inventory, contains('cafe_key'));

    // Unlock shelf using key -> coin revealed + recipe obtained
    c.interactWithHotspot(shelf);
    expect(c.isHotspotOpened('cafe_shelf'), isTrue);
    expect(c.inventory, contains('cafe_recipe'));
    expect(c.inventory, isNot(contains('cafe_key')));

    // Give recipe to barista -> unlocks QR plaque
    final barista = c.activeVenue.hotspots.firstWhere((h) => h.id == 'cafe_barista');
    c.interactWithHotspot(barista);
    expect(c.isHotspotOpened('cafe_barista'), isTrue);

    // Scan QR plaque -> bonus claimed
    final qr = c.activeVenue.hotspots.firstWhere((h) => h.id == 'cafe_qr');
    c.interactWithHotspot(qr);
    expect(c.activeDialog?.canScanQr, isTrue);
    c.openQrScannerFromDialog('cafe_qr');
    expect(c.pendingQrHotspot?.id, 'cafe_qr');
    c.claimPendingQrReward();
    expect(c.isQrClaimed('cafe_qr'), isTrue);
    expect(c.totalQrClaimed, 1);

    // Collect hidden coin inside shelf
    final shelfCoin = c.activeVenue.coins.firstWhere(
      (coin) => coin.hiddenBehindHotspotId == 'cafe_shelf',
    );
    expect(c.isCoinRevealed(shelfCoin), isTrue);
    expect(c.tapInteriorFrac(shelfCoin.xFrac, shelfCoin.yFrac), isTrue);
    expect(c.coinsFoundIn(0), 1);

    // Ensure Museum & Art-bistro also contain interactive QR hotspots
    for (final v in kGameVenues) {
      expect(v.hotspots.any((h) => h.kind == HotspotKind.qr), isTrue);
      expect(v.hotspots.any((h) => h.kind == HotspotKind.npc), isTrue);
    }
  });

  testWidgets('ProfileScreen opens CatCityGameScreen cleanly with no overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(440, 956));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    final btn = find.text('Кот и тайны Новокузнецка');
    expect(btn, findsOneWidget);
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(CatCityGameScreen), findsOneWidget);
    expect(find.textContaining('1. Кафе'), findsOneWidget);
    expect(find.textContaining('2. Музей'), findsOneWidget);
    expect(find.textContaining('3. Арт-бистро'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Прыжок'), findsOneWidget);
  });
}
