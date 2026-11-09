import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:amiludo/layers/functional/Workspace/domain/entities/game_setup_request.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/game_art_3d.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';

class HomeHero extends StatelessWidget {
  const HomeHero({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final background = GameCardStyle.background('dice');
      final foreground = GameCardStyle.foreground(background);
      final wide = constraints.maxWidth > 650;
      final button = FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: foreground,
          foregroundColor: background,
        ),
        onPressed: () => context.push(GameSetupRequest.path),
        icon: const DeckIcon(Icons.add, size: 20),
        label: Text(context.l10n.workspaceNewGame),
      );
      final title = Text(
        context.l10n.workspaceYourFriendsYourTableLet,
        style: theme.textTheme.headlineMedium?.copyWith(color: foreground),
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: Space.lg),
            child: Material(
              color: background,
              borderRadius: BorderRadius.circular(Radii.pill),
              clipBehavior: Clip.antiAlias,
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [background, GameCardStyle.highlight(background)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Space.xl),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  title,
                                  const SizedBox(height: Space.md),
                                  Text(
                                    context
                                        .l10n
                                        .workspaceScoresChanceAndTimingKeep,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: foreground,
                                    ),
                                  ),
                                  const SizedBox(height: Space.xl),
                                  button,
                                ],
                              ),
                            ),
                            const SizedBox(width: Space.xl),
                            const SizedBox(
                              width: 320,
                              child: GameArt3D(kind: 'table', height: 240),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(child: title),
                                SizedBox(
                                  width: constraints.maxWidth * .42,
                                  height: 128,
                                ),
                              ],
                            ),
                            const SizedBox(height: Space.lg),
                            button,
                          ],
                        ),
                ),
              ),
            ),
          ),
          if (!wide)
            Positioned(
              top: 0,
              right: -Space.sm,
              width: constraints.maxWidth * .54,
              child: const IgnorePointer(
                child: GameArt3D(kind: 'table', height: 184),
              ),
            ),
        ],
      );
    },
  );
}
