import 'package:amiludo/layers/technical/Motion/physical_flip_listener.dart';
import 'package:flutter/material.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/game_clock.dart';
import 'package:amiludo/layers/technical/Theme/hourglass_artwork.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/table_timer_style.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';

class HourglassView extends StatefulWidget {
  const HourglassView({
    super.key,
    required this.state,
    required this.now,
    required this.onFlip,
    required this.onToggle,
    required this.onReset,
  });
  final TableTimers state;
  final int now;
  final VoidCallback onFlip, onToggle, onReset;
  @override
  State<HourglassView> createState() => _HourglassViewState();
}

class _HourglassViewState extends State<HourglassView> {
  double drag = 0;
  bool sensorAvailable = PhysicalFlipListener.isSupported;
  bool permissionDenied = false;
  Future<void> enableMotion() async {
    final granted = await PhysicalFlipListener.requestPermission();
    if (!mounted) return;
    setState(() {
      permissionDenied = !granted;
      sensorAvailable = granted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state, clock = state.hourglass;
    final remaining = clock.remainingAt(widget.now);
    final fraction = remaining / clock.durationMs;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final readout = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        clockText(
          state.flips == 0 && remaining == 0 ? clock.durationMs : remaining,
        ),
        key: const ValueKey('hourglass-readout'),
        style: Theme.of(context).textTheme.headlineLarge,
      ),
    );
    final sand = Semantics(
      button: true,
      label: context.l10n.tableTimerFlip,
      onTap: widget.onFlip,
      child: GestureDetector(
        key: const ValueKey('hourglass-touch-area'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.onFlip,
        onVerticalDragStart: (_) => drag = 0,
        onVerticalDragUpdate: (event) => drag += event.primaryDelta ?? 0,
        onVerticalDragEnd: (event) {
          if (drag.abs() >= TableTimerStyle.flipDistance ||
              (event.primaryVelocity ?? 0).abs() >=
                  TableTimerStyle.flipVelocity) {
            widget.onFlip();
          }
        },
        child: Center(
          child: AspectRatio(
            aspectRatio: .7,
            child: AnimatedRotation(
              key: const ValueKey('hourglass-rotation'),
              turns: state.flips / 2,
              duration: Motion.of(context, Motion.slow),
              curve: Motion.curve,
              child: HourglassArtwork(
                fraction: state.flips.isOdd ? 1 - fraction : fraction,
                running: clock.isRunning,
                inverted: state.flips.isOdd,
                smooth: state.smooth,
                stream: state.stream && !reduce,
                phase: reduce ? 0 : (widget.now % 900) / 900,
              ),
            ),
          ),
        ),
      ),
    );
    final hint = Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Text(
        state.physicalFlip && sensorAvailable && PhysicalFlipListener.hasAccess
            ? context.l10n.tableTimerPhysicalHint
            : context.l10n.tableTimerFlipHint,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
    final controls = Padding(
      padding: const EdgeInsets.all(Space.lg),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          if (state.physicalFlip &&
              PhysicalFlipListener.isSupported &&
              !PhysicalFlipListener.hasAccess)
            OutlinedButton(
              onPressed: enableMotion,
              child: Text(context.l10n.tableTimerEnableMotion),
            ),
          FilledButton(
            onPressed: widget.onFlip,
            child: Text(context.l10n.tableTimerFlip),
          ),
          if (remaining > 0)
            OutlinedButton(
              onPressed: widget.onToggle,
              child: Text(
                clock.isRunning
                    ? context.l10n.timerPause
                    : context.l10n.timerStart,
              ),
            ),
          IconButton(
            onPressed: widget.onReset,
            tooltip: context.l10n.appearanceReset,
            icon: const DeckIcon(Icons.restart_alt),
          ),
        ],
      ),
    );
    final motionStatus =
        state.physicalFlip && (permissionDenied || !sensorAvailable)
        ? Padding(
            padding: const EdgeInsets.all(Space.sm),
            child: Text(
              permissionDenied
                  ? context.l10n.tableTimerMotionDenied
                  : context.l10n.tableTimerMotionUnavailable,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          )
        : const SizedBox.shrink();
    return PhysicalFlipListener(
      enabled: state.physicalFlip,
      onFlip: widget.onFlip,
      onUnavailable: () => setState(() => sensorAvailable = false),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > constraints.maxHeight) {
            return Row(
              children: [
                Expanded(child: sand),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [readout, hint, motionStatus, controls],
                    ),
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              readout,
              Expanded(child: sand),
              hint,
              motionStatus,
              controls,
            ],
          );
        },
      ),
    );
  }
}
