import 'package:amiludo/layers/technical/Motion/physical_flip_listener.dart';
import 'package:flutter/material.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Timer/presentation/cubit/table_timers_cubit.dart';
import 'package:amiludo/layers/technical/Locale/context_l10n.dart';
import 'package:amiludo/layers/technical/Theme/deck_widgets.dart';
import 'package:amiludo/layers/technical/Theme/tokens/design_tokens.dart';

Future<void> showTableTimerSettings(
  BuildContext context,
  TableTimersCubit controller,
) async {
  final state = controller.state;
  final glass = state.mode == TableTimerMode.hourglass;
  final seconds = TextEditingController(
    text:
        '${(glass ? state.hourglass.durationMs : state.duel.durationMs) ~/ 1000}',
  );
  final increment = TextEditingController(
    text: '${state.duel.incrementMs ~/ 1000}',
  );
  final form = GlobalKey<FormState>();
  var smooth = state.smooth,
      stream = state.stream,
      physicalFlip = state.physicalFlip;
  try {
    final accepted = await showFormDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(context.l10n.timerTimerSettings),
          scrollable: true,
          content: SizedBox(
            width: 400,
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: [
                      for (final minutes in [1, 3, 5, 10, 30, 60])
                        ChoiceChip(
                          label: Text('$minutes min'),
                          selected: seconds.text == '${minutes * 60}',
                          onSelected: (_) =>
                              set(() => seconds.text = '${minutes * 60}'),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.lg),
                  TextFormField(
                    controller: seconds,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.timerDurationInSeconds,
                    ),
                    onChanged: (_) => set(() {}),
                    validator: (value) {
                      final number = int.tryParse(value ?? '');
                      return number == null || number < 1 || number > 86400
                          ? '1–86400'
                          : null;
                    },
                  ),
                  const SizedBox(height: Space.lg),
                  if (!glass)
                    TextFormField(
                      controller: increment,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.l10n.timerIncrementPerTurnSeconds,
                      ),
                      validator: (value) {
                        final number = int.tryParse(value ?? '');
                        return number == null || number < 0 || number > 600
                            ? '0–600'
                            : null;
                      },
                    ),
                  if (glass) ...[
                    if (PhysicalFlipListener.isSupported)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l10n.tableTimerPhysicalFlip),
                        value: physicalFlip,
                        onChanged: (value) => set(() => physicalFlip = value),
                      ),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [
                        ChoiceChip(
                          label: Text(context.l10n.tableTimerSmooth),
                          selected: smooth,
                          onSelected: (_) => set(() => smooth = true),
                        ),
                        ChoiceChip(
                          label: Text(context.l10n.tableTimerAngular),
                          selected: !smooth,
                          onSelected: (_) => set(() => smooth = false),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.lg),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [
                        ChoiceChip(
                          label: Text(context.l10n.tableTimerStream),
                          selected: stream,
                          onSelected: (_) => set(() => stream = true),
                        ),
                        ChoiceChip(
                          label: Text(context.l10n.tableTimerFilling),
                          selected: !stream,
                          onSelected: (_) => set(() => stream = false),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(context.l10n.themeCancel),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(dialog, true);
              },
              child: Text(context.l10n.timerApply),
            ),
          ],
        ),
      ),
    );
    if (accepted == true) {
      await controller.configure(
        int.parse(seconds.text),
        glass ? 0 : int.parse(increment.text),
        smooth,
        stream,
        physicalFlip: physicalFlip,
      );
    }
  } finally {
    seconds.dispose();
    increment.dispose();
  }
}
