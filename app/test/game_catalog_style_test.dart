import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amiludo/layers/technical/Theme/components/game_tool_card.dart';
import 'package:amiludo/layers/technical/Theme/game_art_3d.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';

void main() {
  test('colored tiles retain readable foreground contrast', () {
    for (final kind in [
      'dice',
      'picker',
      'scores',
      'timer',
      'teams',
      'wheel',
      'coin',
      'order',
      'number',
      'bag',
      'roles',
      'character',
    ]) {
      final background = GameCardStyle.background(kind).computeLuminance();
      final foreground = GameCardStyle.foreground(
        GameCardStyle.background(kind),
      ).computeLuminance();
      final contrast =
          (background > foreground ? background + .05 : foreground + .05) /
          (background > foreground ? foreground + .05 : background + .05);
      expect(contrast, greaterThanOrEqualTo(4.5), reason: kind);
    }
  });
  testWidgets('the tile opens its tool while favorite toggles independently', (
    tester,
  ) async {
    var opened = 0, favorites = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 220,
            child: GameToolCard(
              kind: 'dice',
              title: 'Lancer les dés',
              description: 'Dés multiples',
              onTap: () => opened++,
              onFavorite: () => favorites++,
              favoriteLabel: 'Favori',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favori'));
    expect(favorites, 1);
    expect(opened, 0);
    await tester.tap(find.text('Lancer les dés'));
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });
  testWidgets('mobile grid displays two colored tool tiles per row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: ResponsiveGrid(
              minimumWidth: 155,
              children: [
                for (final kind in ['dice', 'teams'])
                  GameToolCard(
                    kind: kind,
                    title: kind,
                    description: kind,
                    onTap: () {},
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final cards = find.byType(GameToolCard);
    expect(tester.getTopLeft(cards.first).dy, tester.getTopLeft(cards.last).dy);
    expect(
      tester.getTopLeft(cards.last).dx,
      greaterThan(tester.getTopLeft(cards.first).dx),
    );
    expect(tester.takeException(), isNull);
  });
}
