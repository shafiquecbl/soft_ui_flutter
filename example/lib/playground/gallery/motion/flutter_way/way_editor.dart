import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

enum _Section {
  draft('Draft', Icons.edit_outlined, Icons.edit),
  saved('Notebook', Icons.bookmark_border, Icons.bookmark),
  activity('Activity', Icons.history_outlined, Icons.history);

  const _Section(this.label, this.icon, this.active);
  final String label;
  final IconData icon, active;
}

class WayEditor extends StatefulWidget {
  const WayEditor({super.key});

  @override
  State<WayEditor> createState() => _WayEditorState();
}

class _WayEditorState extends State<WayEditor> {
  final _text = TextEditingController(text: 'Morning on the coast');
  final _editorFocus = FocusNode();
  final _changes = ValueNotifier(<String>[]);
  final _section = ValueNotifier(_Section.draft);
  final _save = ValueNotifier(SoftActionState.idle);
  Timer? _request;
  final _menu = ValueNotifier(false);
  final _simulateFailure = ValueNotifier(false);
  final _motion = ValueNotifier(true);

  void _select(_Section next) {
    FocusManager.instance.primaryFocus?.unfocus();
    _section.value = next;
    _menu.value = false;
  }

  void _submit() {
    if (_save.value == SoftActionState.working || _text.text.trim().isEmpty) {
      return;
    }
    final draft = _text.text.trim();
    final fail = _simulateFailure.value;
    _editorFocus.unfocus();
    _save.value = SoftActionState.working;
    _simulateFailure.value = false;
    _request = Timer(const Duration(milliseconds: 720), () {
      _save.value = fail ? SoftActionState.failure : SoftActionState.success;
      if (!fail) {
        _changes.value = [draft, ..._changes.value];
      }
    });
  }

  @override
  void dispose() {
    _editorFocus.dispose();
    _text.dispose();
    _request?.cancel();
    _section.dispose();
    _changes.dispose();
    _save.dispose();
    _menu.dispose();
    _simulateFailure.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: ValueListenableBuilder(
                  valueListenable: _menu,
                  builder: (_, menu, _) => IconButton(
                    tooltip: menu ? 'Close journal menu' : 'Open journal menu',
                    icon: Icon(menu ? Icons.close : Icons.menu_book_outlined),
                    onPressed: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      _menu.value = !_menu.value;
                    },
                  ),
                ),
                title: Text(
                  'Coastal notebook',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              ListenableBuilder(
                listenable: Listenable.merge([_section, _menu, _motion]),
                builder: (_, _) {
                  final animate =
                      _motion.value && !MediaQuery.disableAnimationsOf(context);
                  final duration = animate
                      ? const Duration(milliseconds: 300)
                      : Duration.zero;
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final drawerWidth = math.min(
                        constraints.maxWidth * .68,
                        230.0,
                      );
                      return ClipRect(
                        child: Stack(
                          alignment: AlignmentDirectional.topStart,
                          children: [
                            if (_menu.value)
                              SizedBox(
                                width: drawerWidth,
                                child: Column(
                                  children: [
                                    for (final item in _Section.values)
                                      ListTile(
                                        leading: Icon(item.icon),
                                        title: Text(item.label),
                                        selected: item == _section.value,
                                        onTap: () => _select(item),
                                      ),
                                  ],
                                ),
                              ),
                            TweenAnimationBuilder<double>(
                              tween: Tween(end: _menu.value ? 1.0 : 0.0),
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              builder: (context, t, child) {
                                final sign =
                                    Directionality.of(context) ==
                                        TextDirection.ltr
                                    ? 1
                                    : -1;
                                return Transform.translate(
                                  offset: Offset(drawerWidth * t * sign, 0),
                                  child: Transform.scale(
                                    scale: 1 - .06 * t,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: child,
                                  ),
                                );
                              },
                              child: ExcludeFocus(
                                excluding: _menu.value,
                                child: ExcludeSemantics(
                                  excluding: _menu.value,
                                  child: IgnorePointer(
                                    ignoring: _menu.value,
                                    child: Material(
                                      color: c.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(20),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 205,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: switch (_section.value) {
                                            _Section.draft => ListenableBuilder(
                                              listenable: Listenable.merge([
                                                _text,
                                                _save,
                                              ]),
                                              builder: (_, _) => Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                children: [
                                                  TextField(
                                                    controller: _text,
                                                    focusNode: _editorFocus,
                                                    readOnly:
                                                        _save.value ==
                                                        SoftActionState.working,
                                                    maxLines: 2,
                                                    minLines: 1,
                                                    decoration:
                                                        const InputDecoration(
                                                          labelText:
                                                              'Entry title',
                                                        ),
                                                    onChanged: (_) =>
                                                        _save.value =
                                                            SoftActionState
                                                                .idle,
                                                  ),
                                                  const SizedBox(height: 16),
                                                  MediaQuery(
                                                    data: MediaQuery.of(context)
                                                        .copyWith(
                                                          disableAnimations:
                                                              !animate,
                                                        ),
                                                    child: SoftActionFeedback(
                                                      state: _save.value,
                                                      idleLabel: 'Save entry',
                                                      workingLabel: 'Saving…',
                                                      successLabel:
                                                          'Entry saved',
                                                      failureLabel:
                                                          'Retry save',
                                                      onPressed:
                                                          _save.value ==
                                                                  SoftActionState
                                                                      .success ||
                                                              _text.text
                                                                  .trim()
                                                                  .isEmpty
                                                          ? null
                                                          : _submit,
                                                    ),
                                                  ),
                                                  if (_save.value ==
                                                      SoftActionState.failure)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: 8,
                                                          ),
                                                      child: Text(
                                                        'Save failed. Your draft is here.',
                                                        style: theme
                                                            .textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                              color: c.error,
                                                            ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            _Section.saved =>
                                              ValueListenableBuilder(
                                                valueListenable: _changes,
                                                builder: (_, changes, _) =>
                                                    ListTile(
                                                      leading: const Icon(
                                                        Icons.bookmark_outline,
                                                      ),
                                                      title: Text(
                                                        changes.firstOrNull ??
                                                            'No saved entries',
                                                      ),
                                                      subtitle: changes.isEmpty
                                                          ? null
                                                          : const Text(
                                                              'Latest entry',
                                                            ),
                                                    ),
                                              ),
                                            _Section.activity =>
                                              ValueListenableBuilder(
                                                valueListenable: _changes,
                                                builder: (_, changes, _) => Column(
                                                  children: [
                                                    if (changes.isEmpty)
                                                      const ListTile(
                                                        title: Text(
                                                          'No saves yet',
                                                        ),
                                                      ),
                                                    for (final item in changes)
                                                      ListTile(
                                                        leading: const Icon(
                                                          Icons
                                                              .check_circle_outline,
                                                        ),
                                                        title: Text(item),
                                                        subtitle: const Text(
                                                          'Saved to notebook',
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListenableBuilder(
                  listenable: Listenable.merge([_section, _motion]),
                  builder: (_, _) {
                    final animate =
                        _motion.value &&
                        !MediaQuery.disableAnimationsOf(context);
                    final duration = animate
                        ? const Duration(milliseconds: 300)
                        : Duration.zero;
                    return Row(
                      children: [
                        for (final item in _Section.values)
                          Expanded(
                            child: Semantics(
                              selected: _section.value == item,
                              button: true,
                              child: InkWell(
                                onTap: () => _select(item),
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    children: [
                                      TweenAnimationBuilder<double>(
                                        tween: Tween(
                                          end: _section.value == item
                                              ? 1.0
                                              : 0.0,
                                        ),
                                        duration: duration,
                                        builder: (_, t, _) =>
                                            Transform.translate(
                                              offset: Offset(
                                                0,
                                                -3 * math.sin(math.pi * t),
                                              ),
                                              child: Icon(
                                                _section.value == item
                                                    ? item.active
                                                    : item.icon,
                                                color: Color.lerp(
                                                  c.onSurfaceVariant,
                                                  c.primary,
                                                  t,
                                                ),
                                              ),
                                            ),
                                      ),
                                      Text(
                                        item.label,
                                        style: theme.textTheme.labelMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _motion,
          builder: (_, motion, _) => SwitchListTile(
            title: const Text('Animate navigation and actions'),
            value: motion,
            onChanged: (v) => _motion.value = v,
          ),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_simulateFailure, _save]),
          builder: (_, _) => SwitchListTile(
            title: const Text('Fail next save'),
            value: _simulateFailure.value,
            onChanged: _save.value == SoftActionState.working
                ? null
                : (v) {
                    _simulateFailure.value = v;
                    if (_save.value == SoftActionState.success) {
                      _save.value = SoftActionState.idle;
                    }
                  },
          ),
        ),
      ],
    );
  }
}
