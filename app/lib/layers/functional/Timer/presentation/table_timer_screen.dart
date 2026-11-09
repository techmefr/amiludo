import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Timer/presentation/cubit/table_timers_cubit.dart';
import 'package:amiludo/layers/functional/Timer/presentation/cubit/timer_cubit.dart';
import 'package:amiludo/layers/functional/Timer/presentation/hourglass_view.dart';
import 'package:amiludo/layers/functional/Timer/presentation/duel_clock_view.dart';
import 'package:amiludo/layers/functional/Timer/presentation/stopwatch_view.dart';
import 'package:amiludo/layers/functional/Timer/presentation/table_timer_settings.dart';
import 'package:amiludo/layers/functional/Timer/presentation/timer_panel.dart';
import 'package:amiludo/layers/technical/Feedback/device_feedback.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/table_timer_style.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';

class TableTimerScreen extends StatefulWidget {
  const TableTimerScreen({super.key});
  @override
  State<TableTimerScreen> createState() => _TableTimerScreenState();
}

class _TableTimerScreenState extends State<TableTimerScreen> {
  Timer? ticker;
  bool checkingExpiry = false;
  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(TableTimerStyle.tick, (_) => refresh());
  }

  Future<void> refresh() async {
    if (!mounted || checkingExpiry) return;
    final state = context.read<TableTimersCubit>().state;
    final running = switch (state.mode) {
      TableTimerMode.hourglass => state.hourglass.isRunning,
      TableTimerMode.stopwatch => state.stopwatch.isRunning,
      TableTimerMode.duel => state.duel.isRunning,
      TableTimerMode.countdown => false,
    };
    if (!running) return;
    checkingExpiry = true;
    try {
      final expired = await context.read<TableTimersCubit>().settleExpiry();
      if (!mounted) return;
      if (expired) {
        final appearance = context.read<TimerCubit>().state.appearance;
        await DeviceFeedback.expired(
          sound: appearance.sound,
          haptics: appearance.haptics,
        );
      }
      if (mounted) setState(() {});
    } finally {
      checkingExpiry = false;
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  String label(TableTimerMode mode) => switch (mode) {
    TableTimerMode.countdown => context.l10n.tableTimerCountdown,
    TableTimerMode.hourglass => context.l10n.tableTimerHourglass,
    TableTimerMode.stopwatch => context.l10n.tableTimerStopwatch,
    TableTimerMode.duel => context.l10n.tableTimerDuel,
  };
  @override
  Widget build(BuildContext context) {
    final state = context.watch<TableTimersCubit>().state;
    final controller = context.read<TableTimersCubit>();
    final now = controller.time.now;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<TableTimerMode>(
                  key: ValueKey(state.mode),
                  initialValue: state.mode,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.tableTimerMode,
                  ),
                  items: [
                    for (final mode in TableTimerMode.values)
                      DropdownMenuItem(value: mode, child: Text(label(mode))),
                  ],
                  onChanged: (mode) async {
                    if (mode == null || mode == state.mode) return;
                    final shared = context.read<TimerCubit>();
                    if (shared.state.clock.isRunning) await shared.toggle();
                    await controller.select(mode);
                  },
                ),
              ),
              if (state.mode == TableTimerMode.hourglass ||
                  state.mode == TableTimerMode.duel) ...[
                const SizedBox(width: Space.sm),
                IconButton(
                  tooltip: context.l10n.timerTimerSettings,
                  icon: const DeckIcon(Icons.tune),
                  onPressed: () => showTableTimerSettings(context, controller),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: switch (state.mode) {
            TableTimerMode.countdown => const SingleChildScrollView(
              padding: EdgeInsets.all(Space.lg),
              child: TimerPanel(),
            ),
            TableTimerMode.hourglass => HourglassView(
              state: state,
              now: now,
              onFlip: controller.flip,
              onToggle: controller.toggle,
              onReset: controller.reset,
            ),
            TableTimerMode.stopwatch => StopwatchView(
              clock: state.stopwatch,
              now: now,
              onToggle: controller.toggle,
              onLap: controller.lap,
              onReset: controller.reset,
            ),
            TableTimerMode.duel => DuelClockView(
              clock: state.duel,
              now: now,
              onPass: controller.handOver,
              onToggle: controller.toggle,
              onReset: controller.reset,
            ),
          },
        ),
      ],
    );
  }
}
