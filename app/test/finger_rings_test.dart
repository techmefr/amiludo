import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amiludo/l10n/app_localizations.dart';
import 'package:amiludo/layers/functional/Random/presentation/finger_tool.dart';
import 'package:amiludo/layers/technical/Appearance/appearance.dart';
import 'package:amiludo/layers/technical/Theme/deck_theme.dart';

Widget host({bool reducedMotion = false}) => MaterialApp(
  theme: deckTheme(const Appearance(), Brightness.light),
  locale: const Locale('fr'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(disableAnimations: reducedMotion),
      child: const FingerTool(names: [], haptics: false, fullscreen: true),
    ),
  ),
);

void main() {
  testWidgets('rings change color, follow fingers and reveal one winner', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    final origin = tester.getTopLeft(find.byKey(const ValueKey('finger-area')));
    final first = await tester.startGesture(
      origin + const Offset(120, 160),
      pointer: 11,
    );
    final second = await tester.startGesture(
      origin + const Offset(320, 160),
      pointer: 12,
    );
    await tester.pump();
    final ring = find.byKey(const ValueKey('finger-ring-11'));
    Color color() =>
        ((tester.widget<Container>(ring).decoration as BoxDecoration).border
                as Border)
            .top
            .color;
    final initial = color();
    await tester.pump(const Duration(milliseconds: 300));
    expect(color(), isNot(initial));
    final position = tester.getCenter(ring);
    await first.moveBy(const Offset(25, 30));
    await tester.pump();
    expect(tester.getCenter(ring), position + const Offset(25, 30));
    await tester.pump(const Duration(milliseconds: 1400));
    final sizes = [
      ring,
      find.byKey(const ValueKey('finger-ring-12')),
    ].map((finder) => tester.getSize(finder).width).toList()..sort();
    expect(sizes, [96, 128]);
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('finger-ring-11')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion keeps rings still and still selects a winner', (
    tester,
  ) async {
    await tester.pumpWidget(host(reducedMotion: true));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      const Offset(150, 200),
      pointer: 21,
    );
    await tester.pump();
    final ring = find.byKey(const ValueKey('finger-ring-21'));
    final initial = tester.widget<Container>(ring).decoration;
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Container>(ring).decoration, initial);
    await tester.pump(const Duration(milliseconds: 1400));
    expect(tester.getSize(ring).width, 128);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
