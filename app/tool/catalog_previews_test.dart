import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amiludo/dependencies.dart';
import 'package:amiludo/main.dart';
import 'package:amiludo/router.dart';
import 'package:amiludo/layers/technical/Storage/store_database.dart';
import 'package:amiludo/layers/functional/Workspace/domain/gateways/workspace_gateway.dart';

void main() {
  testWidgets('capture home and tools in the new visual style', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (family, files) in [
      (
        'LilGrotesk',
        [
          'assets/fonts/LilGrotesk-Regular.ttf',
          'assets/fonts/LilGrotesk-Bold.ttf',
        ],
      ),
      (
        'BricolageGrotesque',
        [
          'assets/fonts/BricolageGrotesque-Medium.ttf',
          'assets/fonts/BricolageGrotesque-Bold.ttf',
        ],
      ),
      ('MaterialIcons', ['fonts/MaterialIcons-Regular.otf']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load(file));
      }
      await loader.load();
    }
    final db = StoreDatabase.forTesting(NativeDatabase.memory());
    configureDependencies(db);
    addTearDown(getIt.reset);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: boundary, child: const AmiludoApp()),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    await tester.runAsync(() async {
      await Future.wait([
        for (final kind in [
          'dice',
          'pawns',
          'numbers',
          'cards',
          'hourglass',
          'scores',
          'wheel',
          'coins',
          'bag',
          'table',
        ])
          precacheImage(
            AssetImage('assets/illustrations/3d/$kind.png'),
            context,
          ),
      ]);
    });
    final workspace = getIt<WorkspaceGateway>();
    for (final (size, mode, route, name) in [
      (const Size(390, 844), 'light', '/tools', 'tools-mobile-light'),
      (const Size(390, 844), 'light', '/', 'home-mobile-light'),
      (const Size(1440, 1000), 'light', '/tools', 'tools-desktop-light'),
      (const Size(1440, 1000), 'light', '/', 'home-desktop-light'),
      (const Size(390, 844), 'dark', '/tools', 'tools-mobile-dark'),
      (const Size(390, 844), 'dark', '/', 'home-mobile-dark'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      tester.view.physicalSize = size;
      await workspace.save(
        workspace.current.copyWith(
          appearance: workspace.current.appearance.copyWith(mode: mode),
        ),
      );
      router.go(route);
      await tester.pumpWidget(
        RepaintBoundary(key: boundary, child: const AmiludoApp()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: name);
      await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('../artifacts/style-3d/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    await db.close();
  });
}
