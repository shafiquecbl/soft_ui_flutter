import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

typedef _Article = ({String title, String subject, String summary});

const _articles = <_Article>[
  (
    title: 'Where the tide leaves a mark',
    subject: 'Coastal ecology',
    summary: 'At low tide, each pool becomes a small habitat. Its depth and distance from the water shape which animals stay until the sea returns.',
  ),
  (
    title: 'Reading the ridgeline',
    subject: 'Field navigation',
    summary: 'Contour lines show how quickly the ground rises. Crossing widely spaced lines usually means a gentler climb than heading straight up the slope.',
  ),
  (
    title: 'The night sky in autumn',
    subject: 'Astronomy',
    summary: 'Start with one familiar constellation. Trace a line between its brightest stars and follow that direction to find a nearby star pattern.',
  ),
  (
    title: 'A salt marsh at work',
    subject: 'Coastal ecology',
    summary: 'Marsh grasses slow the tide and trap sediment. Small creeks carry nutrients into the marsh and shelter young fish as the water rises.',
  ),
];

/// A second application of the list, async feedback and reply interactions.
class ReadingLibraryPage extends StatefulWidget {
  const ReadingLibraryPage({super.key, required this.onThemeChanged});
  final ValueChanged<Brightness> onThemeChanged;

  @override
  State<ReadingLibraryPage> createState() => _ReadingLibraryPageState();
}

class _ReadingLibraryPageState extends State<ReadingLibraryPage> {
  final _saved = ValueNotifier([0, 1]);
  final _suggestion = ValueNotifier(2);
  final _loading = ValueNotifier(false);
  final _error = ValueNotifier<String?>(null);
  Timer? _request;
  Timer? _stream;
  final _summary =
      ValueNotifier<({int article, int replyId, String text, bool streaming})?>(
        null,
      );

  void _refresh({bool fail = false}) {
    _request?.cancel();
    _loading.value = true;
    _error.value = null;
    _request = Timer(const Duration(milliseconds: 850), () {
      _loading.value = false;
      if (fail) {
        _error.value = 'Couldn’t refresh suggestion';
      } else {
        _suggestion.value = (_suggestion.value + 1) % _articles.length;
      }
    });
  }

  void _summarize(int article) {
    _stream?.cancel();
    final words = _articles[article].summary.split(' ');
    var count = 1;
    final id = (_summary.value?.replyId ?? 0) + 1;
    _summary.value = (
      article: article,
      replyId: id,
      text: words.first,
      streaming: true,
    );
    _stream = Timer.periodic(const Duration(milliseconds: 105), (timer) {
      count++;
      final streaming = count < words.length;
      if (!streaming) timer.cancel();
      _summary.value = (
        article: article,
        replyId: id,
        text: words.take(count).join(' '),
        streaming: streaming,
      );
    });
  }

  void _remove(int id) {
    final index = _saved.value.indexOf(id);
    if (index < 0) return;
    final successor = index + 1 < _saved.value.length
        ? _saved.value[index + 1]
        : null;
    _saved.value = [..._saved.value]..removeAt(index);
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed “${_articles[id].title}”'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted || _saved.value.contains(id)) return;
            final before = successor == null
                ? -1
                : _saved.value.indexOf(successor);
            _saved.value = [..._saved.value]
              ..insert(
                before < 0 ? index.clamp(0, _saved.value.length) : before,
                id,
              );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _request?.cancel();
    _stream?.cancel();
    _saved.dispose();
    _suggestion.dispose();
    _loading.dispose();
    _error.dispose();
    _summary.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading library'),
        actions: [
          IconButton(
            tooltip: light ? 'Switch to dark mode' : 'Switch to light mode',
            icon: Icon(
              light ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            ),
            onPressed: () => widget.onThemeChanged(theme.brightness),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ValueListenableBuilder(
              valueListenable: _saved,
              builder: (_, savedIds, _) => SoftAnimatedList<int>(
                padding: const EdgeInsets.all(16),
                items: savedIds,
                buildDefaultDragHandles: false,
                itemId: (id) => id,
                onReorder: (from, to) {
                  final reordered = [..._saved.value];
                  final id = reordered.removeAt(from);
                  reordered.insert(to, id);
                  _saved.value = reordered;
                },
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        _suggestion,
                        _loading,
                        _error,
                      ]),
                      builder: (_, _) => SoftAsyncContent<int>(
                        data: _suggestion.value,
                        isLoading: _loading.value,
                        error: _error.value,
                        progressBuilder: (_, _) => const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text('Refreshing suggestion…'),
                        ),
                        errorBuilder: (_, error, _) => Row(
                          children: [
                            Expanded(child: Text(error.toString())),
                            TextButton(
                              onPressed: _refresh,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                        contentBuilder: (_, data, feedback) {
                          final article = _articles[data!];
                          final saved = savedIds.contains(data);
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Suggested reading',
                                          style: theme.textTheme.labelLarge,
                                        ),
                                      ),
                                      PopupMenuButton<bool>(
                                        tooltip: 'Refresh options',
                                        icon: const Icon(Icons.refresh),
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(
                                            value: false,
                                            child: Text('Refresh suggestion'),
                                          ),
                                          PopupMenuItem(
                                            value: true,
                                            child: Text(
                                              'Simulate failed refresh',
                                            ),
                                          ),
                                        ],
                                        onSelected: (fail) =>
                                            _refresh(fail: fail),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    article.title,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  Text(article.subject),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: FilledButton.tonalIcon(
                                      icon: Icon(
                                        saved
                                            ? Icons.bookmark
                                            : Icons.bookmark_add_outlined,
                                      ),
                                      onPressed: saved
                                          ? null
                                          : () => _saved.value = [
                                              data,
                                              ..._saved.value,
                                            ],
                                      label: Text(
                                        saved ? 'Saved' : 'Save article',
                                      ),
                                    ),
                                  ),
                                  ?feedback,
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: _summary,
                      builder: (_, summary, _) {
                        if (summary == null) return const SizedBox.shrink();
                        final id = summary.article;
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Summary',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                    if (summary.streaming)
                                      TextButton(
                                        onPressed: () {
                                          _stream?.cancel();
                                          _summary.value = (
                                            article: summary.article,
                                            replyId: summary.replyId,
                                            text: summary.text,
                                            streaming: false,
                                          );
                                        },
                                        child: const Text('Stop'),
                                      ),
                                  ],
                                ),
                                Text(
                                  _articles[id].title,
                                  style: theme.textTheme.labelLarge,
                                ),
                                const SizedBox(height: 6),
                                SoftStreamingText(
                                  replyId: summary.replyId,
                                  text: summary.text,
                                  isStreaming: summary.streaming,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                      child: Text(
                        'Saved articles · ${savedIds.length}',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                itemBuilder: (_, id, index) => Card(
                  key: ValueKey('article-$id'),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: ReorderableDragStartListener(
                      index: index,
                      child: const Icon(Icons.drag_indicator),
                    ),
                    title: Text(_articles[id].title),
                    subtitle: const Text('Read summary'),
                    onTap: () => _summarize(id),
                    trailing: IconButton(
                      tooltip: 'Remove ${_articles[id].title}',
                      icon: const Icon(Icons.bookmark_remove_outlined),
                      onPressed: () => _remove(id),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
