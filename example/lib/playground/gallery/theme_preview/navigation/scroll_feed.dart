part of '../navigation.dart';

class _ScrollFeed extends StatefulWidget {
  const _ScrollFeed();

  @override
  State<_ScrollFeed> createState() => _ScrollFeedState();
}

class _ScrollFeedState extends State<_ScrollFeed> {
  final _scroll = ScrollController();
  int _revision = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (mounted) setState(() => _revision++);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 212,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          trackVisibility: true,
          child: ListView(
            controller: _scroll,
            primary: false,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ListTile(
                title: Text(
                  _revision == 0
                      ? 'Pull to refresh'
                      : 'Refresh count: $_revision',
                ),
              ),
              for (final topic in _topics) ListTile(title: Text(topic)),
            ],
          ),
        ),
      ),
    ),
  );
}
