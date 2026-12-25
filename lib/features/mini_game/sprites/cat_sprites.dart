import 'package:flutter/material.dart';

/// Draws an ASCII pixel-art matrix onto [canvas] with crisp nearest-neighbor
/// blocks (`isAntiAlias = false`).
void drawPixelMatrix({
  required Canvas canvas,
  required List<String> rows,
  required Map<String, Color> palette,
  required double x,
  required double y,
  double pixelSize = 1.0,
  bool flipX = false,
}) {
  if (rows.isEmpty) return;
  final width = rows.first.length;
  final paint = Paint()..isAntiAlias = false;
  final baseX = x.roundToDouble();
  final baseY = y.roundToDouble();

  for (var r = 0; r < rows.length; r++) {
    final row = rows[r];
    for (var c = 0; c < row.length; c++) {
      final ch = row[c];
      if (ch == '.') continue;
      final color = palette[ch];
      if (color == null) continue;
      paint.color = color;
      final drawCol = flipX ? (width - 1 - c) : c;
      canvas.drawRect(
        Rect.fromLTWH(
          baseX + drawCol * pixelSize,
          baseY + r * pixelSize,
          pixelSize,
          pixelSize,
        ),
        paint,
      );
    }
  }
}

/// Crisp pixel-art sprites for the WalkCity mascot cat & golden coins.
abstract final class CatSprites {
  static const Map<String, Color> catPalette = {
    'K': Color(0xFF0E0B10),
    'D': Color(0xFF211A24),
    'G': Color(0xFF3A3140),
    'B': Color(0xFF594B61),
    'W': Color(0xFFFDFBFC),
    'P': Color(0xFFDC3978),
    'L': Color(0xFFFF7DB0),
    'S': Color(0xFF8C7A96),
  };

  static const List<String> idle0 = [
    '..KK..........KK..',
    '.KPKK........KKPK.',
    '.KPKKK..WB..KKKPK.',
    '.KKKKKKBWWBKKKKKK.',
    '.KKKPKKKKKKKKKKKK.',
    'KKPK.PKKKKWWWWKKK.',
    'KK.LPKKKKWWKKWWKK.',
    'KKPK.PKKKWWKKWWKK.',
    'KKKPKKKKKKWWWWKKK.',
    '.KKKKKKKKKKKKKKKK.',
    '..KDDDDDBDDDDDDK..',
    '.KDDDDDBWWDDDDDDK.',
    '.KDDKDDDBDDDDKDDK.',
    '.KDDKDDDKBSDKDDDK.',
    '..KKKDDDKKSSKDDKK.',
    'KKK.KDDDDDDDDDK...',
    '.KKK.DDDD.DDDD....',
    '..KK.KKK...KKK....',
    '.....KKK...KKK....',
    '.....PPP...PPP....',
  ];

  static const List<String> idle1 = [
    '..KK..........KK..',
    '.KPKK........KKPK.',
    '.KPKKK..WB..KKKPK.',
    '.KKKKKKBWWBKKKKKK.',
    '.KKKPKKKKKKKKKKKK.',
    'KKPK.PKKKKWWWWKKK.',
    'KK.LPKKKKWDDDDWKK.',
    'KKPK.PKKKWWKKWWKK.',
    'KKKPKKKKKKWWWWKKK.',
    '.KKKKKKKKKKKKKKKK.',
    '..KDDDDDBDDDDDDK..',
    '.KDDDDDBWWDDDDDDK.',
    '.KDDKDDDBDDDDKDDK.',
    '.KDDKDDDKBSDKDDDK.',
    'KKK.KDDDKKSSKDDKK.',
    '.KK.KDDDDDDDDDK...',
    '.....DDDD.DDDD....',
    '.....KKK...KKK....',
    '.....KKK...KKK....',
    '.....PPP...PPP....',
  ];

  static const List<String> walk0 = [
    '..KK..........KK..',
    '.KPKK........KKPK.',
    '.KPKKK..WB..KKKPK.',
    '.KKKKKKBWWBKKKKKK.',
    '.KKKPKKKKKKKKKKKK.',
    'KKPK.PKKKKWWWWKKK.',
    'KK.LPKKKKWWKKWWKK.',
    'KKPK.PKKKWWKKWWKK.',
    'KKKPKKKKKKWWWWKKK.',
    '.KKKKKKKKKKKKKKKK.',
    '..KDDDDDBDDDDDDK..',
    '.KDDDDDBWWDDDDDDK.',
    'KDDK.DDDBDDDD.KDDK',
    '.KK..DDDKBSDK..KK.',
    'KK..KDDDKKSSKDK...',
    '.KK.KDDDDDDDDDK...',
    '..KK..DDD..DDD....',
    '.....KKK....KKK...',
    '....KKK......KKK..',
    '....PPP......PPP..',
  ];

  static const List<String> walk1 = [
    '..................',
    '..KK..........KK..',
    '.KPKK........KKPK.',
    '.KPKKK..WB..KKKPK.',
    '.KKKKKKBWWBKKKKKK.',
    '.KKKPKKKKKKKKKKKK.',
    'KKPK.PKKKKWWWWKKK.',
    'KK.LPKKKKWWKKWWKK.',
    'KKPK.PKKKWWKKWWKK.',
    'KKKPKKKKKKWWWWKKK.',
    '.KKKKKKKKKKKKKKKK.',
    '..KDDDDDBDDDDDDK..',
    '.KDDDDDBWWDDDDDDK.',
    '.KDDKDDDBDDDDKDDK.',
    '..KKKDDDKBSDKDDK..',
    'KK..KDDDKKSSKDK...',
    '.KKK.DDDD.DDDD....',
    '.....KKK...KKK....',
    '.....PPP...PPP....',
    '..................',
  ];

  static const List<String> jump = [
    '..KK..........KK..',
    '.KPKK........KKPK.',
    '.KPKKK..WB..KKKPK.',
    '.KKKKKKBWWBKKKKKK.',
    '.KKKPKKKKKKKKKKKK.',
    'KKPK.PKKKKWWWWKKK.',
    'KK.LPKKKKWWKKWWKK.',
    'KKPK.PKKKWWKKWWKK.',
    'KKKPKKKKKKWWWWKKK.',
    '.KKKKKKKKKKKKKKKK.',
    'KDDKDDDDDBDDDDKDDK',
    '.KKDDDDDBWWDDDDKK.',
    '...KDDDDDBDDDDK...',
    '...KDDDDKBSDKDK...',
    'KKKKDDDDKKSSKDK...',
    '.KKK.DDDD.DDDD....',
    '.....KKK...KKK....',
    '.....PPP...PPP....',
    '..................',
    '..................',
  ];

  static const Map<String, Color> coinPalette = {
    'O': Color(0xFF7D4B00),
    'Y': Color(0xFFFFCA28),
    'L': Color(0xFFFFF59D),
    'D': Color(0xFFF57F17),
  };

  static const List<String> coin0 = [
    '..OOOOO..',
    '.OYYYYYO.',
    'OYYLLLYYO',
    'OYLYDDYYO',
    'OYLYDDYYO',
    'OYLYDDYYO',
    'OYYYDDYYO',
    '.OYYYYYO.',
    '..OOOOO..',
  ];

  static const List<String> coin1 = [
    '...OOO...',
    '..OYYYO..',
    '.OYLLYYO.',
    '.OYLDYYO.',
    '.OYLDYYO.',
    '.OYLDYYO.',
    '.OYYDYYO.',
    '..OYYYO..',
    '...OOO...',
  ];

  static const List<String> coin2 = [
    '....O....',
    '...OYO...',
    '...OYO...',
    '...OLO...',
    '...OLO...',
    '...ODO...',
    '...OYO...',
    '...OYO...',
    '....O....',
  ];
}
