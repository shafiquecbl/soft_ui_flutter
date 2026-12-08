import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

import 'hold_controls.dart';

class PressSamples extends StatefulWidget {
  const PressSamples({super.key, this.includeHold = false});
  final bool includeHold;

  @override
  State<PressSamples> createState() => _PressSamplesState();
}

class _PressSamplesState extends State<PressSamples> {
  final _activations = ValueNotifier(0);

  void _activate() => _activations.value++;

  @override
  void dispose() {
    _activations.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Current Material', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                FilledButton(onPressed: _activate, child: const Text('Save')),
                const SizedBox(height: 24),
                Text('Subtle press', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SoftPress(
                  builder: (context, states) => FilledButton(
                    statesController: states,
                    onPressed: _activate,
                    child: const Text('Save'),
                  ),
                ),
                const SizedBox(height: 32),
                Text('IconButton.filled', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final subtle in [false, true])
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              subtle ? 'Subtle press' : 'Current Material',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            if (subtle)
                              SoftPress(
                                builder: (_, states) => _addButton(states),
                              )
                            else
                              _addButton(),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                ValueListenableBuilder(
                  valueListenable: _activations,
                  builder: (_, activations, _) => Text(
                    'Completed taps · $activations',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                if (widget.includeHold) const HoldControls(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _addButton([WidgetStatesController? controller]) => IconButton.filled(
    statesController: controller,
    tooltip: 'Add',
    icon: const Icon(Icons.add),
    onPressed: _activate,
  );
}
