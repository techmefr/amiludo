import 'package:flutter/material.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/stopwatch_clock.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/table_timer_style.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';

class StopwatchView extends StatelessWidget {
  const StopwatchView({
    super.key,
    required this.clock,
    required this.now,
    required this.onToggle,
    required this.onLap,
    required this.onReset,
  });
  final StopwatchClock clock;
  final int now;
  final VoidCallback onToggle, onLap, onReset;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Space.lg),
    child: Column(
      children: [
        Expanded(
          flex: 2,
          child: Center(
            child: Semantics(
              label: context.l10n.tableTimerElapsed,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  elapsedText(clock.elapsedAt(now)),
                  key: const ValueKey('stopwatch-readout'),
                  style: TableTimerStyle.readout(context),
                ),
              ),
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            FilledButton.icon(
              onPressed: onToggle,
              icon: DeckIcon(clock.isRunning ? Icons.pause : Icons.play_arrow),
              label: Text(
                clock.isRunning
                    ? context.l10n.timerPause
                    : context.l10n.timerStart,
              ),
            ),
            OutlinedButton(
              onPressed: clock.isRunning ? onLap : null,
              child: Text(context.l10n.tableTimerLap),
            ),
            IconButton(
              onPressed: onReset,
              tooltip: context.l10n.appearanceReset,
              icon: const DeckIcon(Icons.restart_alt),
            ),
          ],
        ),
        if (clock.laps.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          Text(
            context.l10n.tableTimerLaps,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Expanded(
            flex: 3,
            child: ListView.builder(
              itemCount: clock.laps.length,
              itemBuilder: (context, reverseIndex) {
                final index = clock.laps.length - 1 - reverseIndex;
                final previous = index == 0 ? 0 : clock.laps[index - 1];
                return ListTile(
                  leading: Text('${index + 1}'),
                  title: Text(elapsedText(clock.laps[index] - previous)),
                  trailing: Text(elapsedText(clock.laps[index])),
                );
              },
            ),
          ),
        ],
      ],
    ),
  );
}
