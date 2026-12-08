import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class WayTrailPack extends StatefulWidget {
  const WayTrailPack({super.key});

  @override
  State<WayTrailPack> createState() => _WayTrailPackState();
}

class _WayTrailPackState extends State<WayTrailPack> {
  static const _files = [
    (name: 'Walking map', mb: 12),
    (name: 'Field recordings', mb: 18),
    (name: 'Trail guide', mb: 4),
  ];
  final _selected = ValueNotifier({0, 2});
  final _showSizes = ValueNotifier(false);
  final _failNext = ValueNotifier(false);
  final _state = ValueNotifier(SoftActionState.idle);
  Timer? _request;

  void _save() {
    if (_selected.value.isEmpty ||
        _state.value == SoftActionState.working ||
        _state.value == SoftActionState.success) {
      return;
    }
    final fail = _failNext.value;
    _failNext.value = false;
    _state.value = SoftActionState.working;
    // The gallery supplies a local result so both outcomes can be replayed offline.
    _request = Timer(const Duration(milliseconds: 1100), () {
      _state.value = fail ? SoftActionState.failure : SoftActionState.success;
    });
  }

  @override
  void dispose() {
    _request?.cancel();
    _selected.dispose();
    _showSizes.dispose();
    _failNext.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SoftDragPanel(
              expandTooltip: 'Expand pack contents',
              collapseTooltip: 'Collapse pack contents',
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/coast.jpg',
                    height: 102,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Text(
                      'Headland walk',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              title: const Text('Pack contents'),
              bodyBuilder: (context, controller) => ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ValueListenableBuilder(
                      valueListenable: _showSizes,
                      builder: (_, showSizes, _) => TextButton.icon(
                        onPressed: () => _showSizes.value = !_showSizes.value,
                        icon: SoftShimmerHint(
                          direction: showSizes
                              ? AxisDirection.up
                              : AxisDirection.down,
                          child: Icon(
                            showSizes
                                ? Icons.keyboard_double_arrow_up
                                : Icons.keyboard_double_arrow_down,
                          ),
                        ),
                        label: Text(
                          showSizes ? 'Hide file sizes' : 'Show file sizes',
                        ),
                      ),
                    ),
                  ),
                  for (final (i, file) in _files.indexed)
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        _showSizes,
                        _selected,
                        _state,
                      ]),
                      builder: (_, _) => CheckboxListTile(
                        title: Text(file.name),
                        subtitle: _showSizes.value
                            ? Text('${file.mb} MB')
                            : null,
                        value: _selected.value.contains(i),
                        onChanged: _state.value == SoftActionState.working
                            ? null
                            : (checked) {
                                _selected.value = checked == true
                                    ? {..._selected.value, i}
                                    : ({..._selected.value}..remove(i));
                                _state.value = SoftActionState.idle;
                              },
                      ),
                    ),
                  const Divider(),
                  ListenableBuilder(
                    listenable: Listenable.merge([_failNext, _state]),
                    builder: (_, _) => SwitchListTile(
                      title: const Text('Fail next save'),
                      value: _failNext.value,
                      onChanged: _state.value == SoftActionState.working
                          ? null
                          : (value) {
                              _failNext.value = value;
                              if (_state.value == SoftActionState.success) {
                                _state.value = SoftActionState.idle;
                              }
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          ListenableBuilder(
            listenable: Listenable.merge([_selected, _state]),
            builder: (_, _) {
              final megabytes = _selected.value.fold<int>(
                0,
                (total, i) => total + _files[i].mb,
              );
              return SoftActionFeedback(
                state: _state.value,
                idleLabel: _selected.value.isEmpty
                    ? 'Select a file'
                    : 'Save pack · $megabytes MB',
                workingLabel: 'Saving pack…',
                successLabel: 'Pack saved',
                failureLabel: 'Retry save',
                onPressed:
                    _selected.value.isEmpty ||
                        _state.value == SoftActionState.success
                    ? null
                    : _save,
              );
            },
          ),
        ],
      ),
    );
  }
}
