import 'package:flutter/material.dart';
import 'package:amiludo/layers/technical/Theme/game_art.dart';

String gameArtworkAsset(String kind) =>
    'assets/illustrations/3d/${switch (kind) {
      'picker' || 'teams' || 'lobby' || 'join' => 'pawns',
      'order' || 'number' => 'numbers',
      'roles' || 'character' || 'templates' || 'library' => 'cards',
      'timer' => 'hourglass',
      'scores' => 'scores',
      'wheel' => 'wheel',
      'coin' => 'coins',
      'bag' => 'bag',
      'table' => 'table',
      _ => 'dice',
    }}.png';

class GameArt3D extends StatelessWidget {
  const GameArt3D({
    super.key,
    required this.kind,
    this.height = 144,
    this.alignment = Alignment.center,
  });
  final String kind;
  final double height;
  final Alignment alignment;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      child: Image.asset(
        gameArtworkAsset(kind),
        fit: BoxFit.contain,
        alignment: alignment,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stack) =>
            GameArt(tool: kind, height: height),
      ),
    ),
  );
}

abstract final class GameCardStyle {
  static Color background(String kind) => switch (kind) {
    'dice' || 'roles' => const Color(0xff7650DB),
    'picker' || 'character' => const Color(0xffEE8A64),
    'teams' || 'number' => const Color(0xff53B3E6),
    'scores' || 'bag' => const Color(0xff4DC6AC),
    'timer' || 'coin' => const Color(0xffF4C958),
    'wheel' => const Color(0xffDE8BB6),
    'order' => const Color(0xff9B8AE8),
    _ => const Color(0xff7650DB),
  };
  static Color foreground(Color background) =>
      1.05 / (background.computeLuminance() + .05) >= 4.5
      ? const Color(0xffFFFFFF)
      : const Color(0xff252138);
  static Color highlight(Color background) =>
      Color.lerp(background, const Color(0xffFFFFFF), .13)!;
}
