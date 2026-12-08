import 'package:material_ui/material_ui.dart';

class NoticeDemo extends StatefulWidget {
  const NoticeDemo({super.key});

  @override
  State<NoticeDemo> createState() => _NoticeDemoState();
}

class _NoticeDemoState extends State<NoticeDemo> {
  static const _notes = ['Tidal pools', 'Salt marsh', 'Sand dunes'];
  final _archived = ValueNotifier(<String>{});
  final _notices = ValueNotifier(<String>[]);
  final _list = GlobalKey<AnimatedListState>();

  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 220);

  void _archive(String note) {
    if (_archived.value.contains(note)) return;
    _archived.value = {..._archived.value, note};
    _notices.value = [note, ..._notices.value];
    _list.currentState!.insertItem(0, duration: _duration);
  }

  void _remove(String note, {required bool undo}) {
    final index = _notices.value.indexOf(note);
    if (index < 0) return;
    _notices.value = [..._notices.value]..removeAt(index);
    if (undo) _archived.value = {..._archived.value}..remove(note);
    _list.currentState!.removeItem(
      index,
      (_, animation) => ExcludeSemantics(
        child: IgnorePointer(child: _notice(note, animation)),
      ),
      duration: _duration,
    );
  }

  Widget _notice(String note, Animation<double> animation) {
    final travel = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return SizeTransition(
      alignment: Alignment.topCenter,
      sizeFactor: travel,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, -.18),
          end: Offset.zero,
        ).animate(travel),
        child: FadeTransition(
          opacity: animation,
          child: Card.filled(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 4, 6),
              child: Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text('$note archived'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _remove(note, undo: true),
                    child: Text(
                      'Undo',
                      semanticsLabel: 'Undo archive of $note',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Dismiss notice for $note',
                    onPressed: () => _remove(note, undo: false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _archived.dispose();
    _notices.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Survey inbox', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text(
            'Archive several notes in a row. Undo a specific archive or dismiss its notice.',
          ),
          const SizedBox(height: 20),
          ValueListenableBuilder(
            valueListenable: _archived,
            builder: (_, archived, _) {
              final remaining = _notes
                  .where((note) => !archived.contains(note))
                  .toList();
              return Card.outlined(
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: ClipRect(
                    child: AnimatedSwitcher(
                      duration: _duration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [
                          for (final old in previous)
                            ExcludeSemantics(child: old),
                          ?current,
                        ],
                      ),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, .45),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        remaining.isEmpty ? 'Inbox clear' : remaining.first,
                        key: ValueKey(remaining.firstOrNull),
                      ),
                    ),
                  ),
                  subtitle: Text(
                    '${remaining.length} ${remaining.length == 1 ? 'note' : 'notes'} remaining',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: Listenable.merge([_archived, _notices]),
            builder: (_, _) {
              final remaining = _notes
                  .where((note) => !_archived.value.contains(note))
                  .toList();
              return Wrap(
                spacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: remaining.isEmpty
                        ? null
                        : () => _archive(remaining.first),
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('Archive next note'),
                  ),
                  if (remaining.isEmpty && _notices.value.isEmpty)
                    TextButton(
                      onPressed: () => _archived.value = {},
                      child: const Text('Restore inbox'),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          AnimatedList(
            key: _list,
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (_, index, animation) =>
                _notice(_notices.value[index], animation),
          ),
        ],
      ),
    );
  }
}
