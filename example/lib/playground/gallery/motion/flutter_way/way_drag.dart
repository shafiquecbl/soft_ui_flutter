import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class WayDrag extends StatefulWidget {
  const WayDrag({super.key});

  @override
  State<WayDrag> createState() => _WayDragState();
}

class _WayDragState extends State<WayDrag> {
  static const _tasks = [
    ('Pack the field recorder', 'Equipment'),
    ('Print the tide table', 'Navigation'),
    ('Check the wind forecast', 'Weather'),
    ('Charge the spare battery', 'Equipment'),
  ];
  final _checked = ValueNotifier(<int>{});

  @override
  void dispose() {
    _checked.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SoftDragPanel(
        header: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Icon(
                  Icons.graphic_eq,
                  size: 40,
                  color: colors.onTertiaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dawn soundwalk',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onTertiaryContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'North pier · 06:30',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onTertiaryContainer,
                ),
              ),
              const SizedBox(height: 18),
              ValueListenableBuilder(
                valueListenable: _checked,
                builder: (_, checked, _) => Text(
                  '${checked.length} of ${_tasks.length} ready',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onTertiaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        title: const Text('Packing list'),
        expandTooltip: 'Expand task panel',
        collapseTooltip: 'Collapse task panel',
        bodyBuilder: (context, controller) => ListView.builder(
          controller: controller,
          padding: const EdgeInsets.only(bottom: 12),
          itemCount: _tasks.length,
          itemBuilder: (context, index) => ValueListenableBuilder(
            valueListenable: _checked,
            builder: (_, checked, _) => CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(_tasks[index].$1),
              subtitle: Text(_tasks[index].$2),
              value: checked.contains(index),
              onChanged: (value) {
                _checked.value = value == true
                    ? {..._checked.value, index}
                    : ({..._checked.value}..remove(index));
              },
            ),
          ),
        ),
      ),
    );
  }
}
