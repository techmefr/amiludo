import 'dart:async';

import 'package:flutter/material.dart';

import 'package:amiludo/layers/technical/Feedback/device_feedback.dart';

import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/finger_style.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';
import 'package:amiludo/layers/functional/Random/domain/entities/random_tools.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';

class FingerTool extends StatefulWidget {
  const FingerTool({
    super.key,
    required this.names,
    this.haptics = true,
    this.fullscreen = false,
  });
  final bool haptics, fullscreen;
  final List<String> names;
  @override
  State<FingerTool> createState() => _FingerToolState();
}

class _FingerToolState extends State<FingerTool>
    with SingleTickerProviderStateMixin {
  final contacts = <int, Offset>{};
  final random = RandomTools();
  final slots = <int, int>{};
  late final colors = AnimationController(
    vsync: this,
    duration: FingerStyle.cycle,
  );
  Timer? countdown;
  int? winner;
  String? chosen;
  bool drawn = false;
  void schedule() {
    countdown?.cancel();
    if (contacts.isNotEmpty && !drawn) {
      countdown = Timer(const Duration(milliseconds: 1600), () {
        if (!mounted || contacts.isEmpty) return;
        setState(() {
          winner = contacts.keys.elementAt(
            random.integer(0, contacts.length - 1),
          );
          drawn = true;
          colors.stop();
        });
        DeviceFeedback.selection(haptics: widget.haptics);
      });
    }
  }

  @override
  void dispose() {
    countdown?.cancel();
    colors.dispose();
    super.dispose();
  }

  void onDown(PointerDownEvent e) {
    setState(() {
      contacts[e.pointer] = e.localPosition;
      var slot = 0;
      while (slots.containsValue(slot)) {
        slot++;
      }
      slots[e.pointer] = slot;
      if (contacts.length == 1) {
        drawn = false;
        winner = null;
      }
    });
    if (!drawn && !MediaQuery.disableAnimationsOf(context)) colors.repeat();
    schedule();
  }

  void onMove(PointerMoveEvent e) {
    if (contacts.containsKey(e.pointer)) {
      setState(() => contacts[e.pointer] = e.localPosition);
    }
  }

  void release(PointerEvent event) {
    setState(() {
      contacts.remove(event.pointer);
      slots.remove(event.pointer);
      if (contacts.isEmpty) {
        drawn = false;
        winner = null;
      }
    });
    if (contacts.isEmpty) {
      countdown?.cancel();
      colors.stop();
    } else if (!drawn) {
      schedule();
    }
  }

  String hint() => winner != null
      ? context.l10n.randomTheChosenContactIsHighlighted
      : contacts.isEmpty
      ? context.l10n.randomPlaceYourFingersHere
      : context.l10n.randomChoosing;

  Widget contact(ThemeData theme, MapEntry<int, Offset> entry) {
    final selected = winner == entry.key;
    final diameter = selected
        ? FingerStyle.winnerDiameter
        : FingerStyle.diameter;
    final color = selected
        ? FingerStyle.colors[2]
        : FingerStyle.ringColor(slots[entry.key]!, colors.value);
    return Positioned(
      left: entry.value.dx - diameter / 2,
      top: entry.value.dy - diameter / 2,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: drawn && !selected ? .25 : 1,
          duration: Motion.of(context, Motion.fast),
          child: Container(
            key: ValueKey('finger-ring-${entry.key}'),
            width: diameter,
            height: diameter,
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.all(Space.sm),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: selected ? .25 : .12),
              border: Border.all(color: color, width: selected ? 8 : 4),
            ),
            child: selected
                ? DeckIcon(Icons.check, color: theme.colorScheme.onSurface)
                : null,
          ),
        ),
      ),
    );
  }

  Widget area(ThemeData theme) => AnimatedBuilder(
    animation: colors,
    builder: (context, _) => Listener(
      onPointerDown: onDown,
      onPointerMove: onMove,
      onPointerUp: release,
      onPointerCancel: release,
      child: Container(
        key: const ValueKey('finger-area'),
        height: widget.fullscreen ? double.infinity : 280,
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Center(
              child: IgnorePointer(
                child: Semantics(
                  liveRegion: true,
                  child: Text(hint(), textAlign: TextAlign.center),
                ),
              ),
            ),
            for (final entry in contacts.entries) contact(theme, entry),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final namePicker = Padding(
      padding: const EdgeInsets.all(Space.lg),
      child: Wrap(
        spacing: Space.lg,
        runSpacing: Space.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton(
            onPressed: widget.names.isEmpty
                ? null
                : () => setState(
                    () => chosen = widget
                        .names[random.integer(0, widget.names.length - 1)],
                  ),
            child: Text(context.l10n.randomPickAPlayer),
          ),
          if (chosen != null)
            Semantics(
              liveRegion: true,
              child: Text(chosen!, style: theme.textTheme.titleLarge),
            ),
        ],
      ),
    );
    return Column(
      mainAxisSize: widget.fullscreen ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.fullscreen) Expanded(child: area(theme)) else area(theme),
        if (widget.names.isNotEmpty) namePicker,
      ],
    );
  }
}
