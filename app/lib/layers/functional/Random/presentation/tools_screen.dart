import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/components/game_tool_card.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';
import 'package:amiludo/layers/functional/Random/presentation/cubit/random_cubit.dart';
import 'package:amiludo/layers/functional/Random/domain/entities/tool_catalog.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key, this.initialTool});
  final String? initialTool;
  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  String category = 'Tous';
  @override
  void initState() {
    super.initState();
    if (widget.initialTool != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) open(widget.initialTool!);
      });
    }
  }

  Future<void> open(String id) async {
    context.push('/tools/$id');
  }

  Widget toolCard(ToolDefinition tool, bool favorite) => GameToolCard(
    kind: tool.id,
    title: tool.title,
    description: tool.subtitle,
    onTap: () => open(tool.id),
    favorite: favorite,
    favoriteLabel: context.l10n.randomFavorite,
    onFavorite: () => context.read<RandomCubit>().toggleFavorite(tool.id),
  );

  @override
  Widget build(BuildContext context) {
    final ws = context.watch<RandomCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeckHeading(
          eyebrow: context.l10n.randomYourToolboxWithinReach,
          title: context.l10n.workspaceTools,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Tous', 'Hasard', 'Partie', 'Temps']
              .map(
                (c) => ChoiceChip(
                  label: Text(c),
                  selected: category == c,
                  onSelected: (_) => setState(() => category = c),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        ResponsiveGrid(
          minimumWidth: MediaQuery.sizeOf(context).width < 600 ? 155 : 250,
          gap: Space.lg,
          children: toolDefinitions
              .where((t) => category == 'Tous' || t.category == category)
              .map((t) => toolCard(t, ws.favorites.contains(t.id)))
              .toList(),
        ),
      ],
    );
  }
}
