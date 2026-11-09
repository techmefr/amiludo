import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:amiludo/layers/functional/Random/domain/entities/tool_catalog.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';
import 'package:amiludo/layers/technical/Theme/components/game_tool_card.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';

double tileWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 760 ? 150 : 200;

class HomeWaysToPlay extends StatelessWidget {
  const HomeWaysToPlay({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final colors = Theme.of(context).colorScheme;
      final actions = [
        ('/tools', Icons.casino_outlined, context.l10n.workspaceFreeMode),
        (
          '/templates',
          Icons.dashboard_outlined,
          context.l10n.workspaceMyGameCompanions,
        ),
        ('/lobby', Icons.wifi_tethering, context.l10n.workspaceOpenALobby),
        ('/join', Icons.login, context.l10n.workspaceJoinAGame),
      ];
      return Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final (route, icon, label) in actions)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: ActionChip(
                backgroundColor: colors.surfaceContainerHighest,
                side: BorderSide.none,
                avatar: DeckIcon(icon, size: 20, color: colors.primary),
                label: Text(label),
                onPressed: () => context.go(route),
              ),
            ),
        ],
      );
    },
  );
}

class HomeFavoriteTools extends StatelessWidget {
  const HomeFavoriteTools({super.key, required this.tools});
  final List<ToolDefinition> tools;
  @override
  Widget build(BuildContext context) => ResponsiveGrid(
    minimumWidth: tileWidth(context),
    children: [
      for (final tool in tools)
        GameToolCard(
          kind: tool.id,
          title: tool.title,
          description: tool.subtitle,
          onTap: () => context.push('/tools/${tool.id}'),
        ),
    ],
  );
}
