import 'package:flutter/material.dart';
import 'package:amiludo/layers/technical/Theme/deck_icon.dart';
import 'package:amiludo/layers/technical/Theme/game_art_3d.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';

class GameToolCard extends StatelessWidget {
  const GameToolCard({
    super.key,
    required this.kind,
    required this.title,
    required this.description,
    required this.onTap,
    this.favorite = false,
    this.onFavorite,
    this.favoriteLabel,
  });
  final String kind, title, description;
  final VoidCallback onTap;
  final bool favorite;
  final VoidCallback? onFavorite;
  final String? favoriteLabel;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = GameCardStyle.background(kind);
    final foreground = GameCardStyle.foreground(background);
    final radius = BorderRadius.circular(Radii.pill);
    return Tooltip(
      message: description,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: Space.lg),
            child: Material(
              color: background,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                      colors: [background, GameCardStyle.highlight(background)],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.lg,
                      104,
                      Space.lg,
                      Space.lg,
                    ),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            left: 28,
            child: IgnorePointer(
              child: GameArt3D(
                kind: kind,
                height: 128,
                alignment: Alignment.topRight,
              ),
            ),
          ),
          if (onFavorite != null)
            Positioned(
              top: Space.xl,
              left: Space.sm,
              child: IconButton.filledTonal(
                tooltip: favoriteLabel,
                isSelected: favorite,
                onPressed: onFavorite,
                style: IconButton.styleFrom(
                  backgroundColor: foreground.withValues(
                    alpha: favorite ? .18 : .08,
                  ),
                  foregroundColor: foreground,
                ),
                icon: const DeckIcon(Icons.star_outline, size: 20),
                selectedIcon: const Icon(Icons.star, size: 20),
              ),
            ),
        ],
      ),
    );
  }
}
