import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class HoldControls extends StatefulWidget {
  const HoldControls({super.key});

  @override
  State<HoldControls> createState() => _HoldControlsState();
}

class _HoldControlsState extends State<HoldControls> {
  final _quantity = ValueNotifier(1);
  final _unlocked = ValueNotifier(false);

  @override
  void dispose() {
    _quantity.dispose();
    _unlocked.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Text('Deliberate hold', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        ValueListenableBuilder(
          valueListenable: _unlocked,
          builder: (_, unlocked, _) => unlocked
              ? FilledButton.tonalIcon(
                  icon: const Icon(Icons.lock_open_outlined),
                  label: const Text('Lock again'),
                  onPressed: () => _unlocked.value = false,
                )
              : SoftHoldToConfirm(
                  label: 'Hold to unlock',
                  holdingLabel: 'Keep holding…',
                  onConfirmed: () => _unlocked.value = true,
                ),
        ),
        const SizedBox(height: 24),
        Text('Quantity', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        const Text('Tap once or hold to repeat.'),
        const SizedBox(height: 8),
        ValueListenableBuilder(
          valueListenable: _quantity,
          builder: (_, quantity, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SoftHoldToRepeat(
                icon: const Icon(Icons.remove),
                tooltip: 'Decrease quantity',
                onStep: quantity <= 1
                    ? null
                    : () {
                        if (_quantity.value > 1) _quantity.value--;
                      },
              ),
              SizedBox(
                width: 64,
                child: Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              SoftHoldToRepeat(
                icon: const Icon(Icons.add),
                tooltip: 'Increase quantity',
                onStep: quantity >= 20
                    ? null
                    : () {
                        if (_quantity.value < 20) _quantity.value++;
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
