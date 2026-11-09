import 'package:flutter/material.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/duel_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/game_clock.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/table_timer_style.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';

class DuelClockView extends StatelessWidget {
  const DuelClockView({
    super.key,
    required this.clock,
    required this.now,
    required this.onPass,
    required this.onToggle,
    required this.onReset,
  });
  final DuelClock clock;
  final int now;
  final ValueChanged<int> onPass;
  final VoidCallback onToggle, onReset;
  Widget panel(BuildContext context, int side) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final remaining = clock.remainingAt(side, now);
    final active = clock.active == side && clock.isRunning;
    final name = side == 0
        ? context.l10n.tableTimerPlayerOne
        : context.l10n.tableTimerPlayerTwo;
    return RotatedBox(
      key: ValueKey('duel-orientation-$side'),
      quarterTurns: side == 1 ? 2 : 0,
      child: Material(
        color: remaining == 0
            ? colors.errorContainer
            : active
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Radii.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('duel-side-$side'),
          onTap: active ? () => onPass(side) : null,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        clockText(remaining),
                        key: ValueKey('duel-readout-$side'),
                        style: TableTimerStyle.readout(context),
                      ),
                    ),
                  ),
                ),
                Text(
                  remaining == 0
                      ? context.l10n.tableTimerFinished
                      : active
                      ? context.l10n.tableTimerTapToPass
                      : context.l10n.tableTimerWaiting,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: LayoutBuilder(
            builder: (context, constraints) => Flex(
              direction: constraints.maxWidth > constraints.maxHeight
                  ? Axis.horizontal
                  : Axis.vertical,
              spacing: Space.sm,
              children: [
                Expanded(child: panel(context, 1)),
                Expanded(child: panel(context, 0)),
              ],
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.md,
          runSpacing: Space.sm,
          children: [
            FilledButton.icon(
              onPressed: clock.expiredAt(now) ? null : onToggle,
              icon: DeckIcon(clock.isRunning ? Icons.pause : Icons.play_arrow),
              label: Text(
                clock.isRunning
                    ? context.l10n.timerPause
                    : context.l10n.timerStart,
              ),
            ),
            IconButton(
              onPressed: onReset,
              tooltip: context.l10n.appearanceReset,
              icon: const DeckIcon(Icons.restart_alt),
            ),
          ],
        ),
      ),
    ],
  );
}
