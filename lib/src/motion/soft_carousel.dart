import 'package:material_ui/material_ui.dart';

import 'soft_carousel_deck.dart';
import 'soft_carousel_parallax.dart';
import 'soft_page_indicator.dart';

/// Display full-width pages or a layered deck with the selected card in front.
enum SoftCarouselLayout { page, deck }

/// A swipeable collection with one logical selection shared by its arrows,
/// thumbnails, and dots. Builders receive indices in [0, itemCount).
///
/// [height] sizes the paging area. Navigation and thumbnails are below it.
/// An empty collection takes no space. Looping requires at least two items.
class SoftCarousel extends StatefulWidget {
  const SoftCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.loop = false,
    this.layout = SoftCarouselLayout.page,
    this.indicator = SoftDotStyle.stretch,
    this.thumbnailBuilder,
    this.itemLabel,
    this.onIndexChanged,
    this.height = 240,
  }) : assert(itemCount >= 0),
       assert(height > 0 && height < double.infinity);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool loop;
  final SoftCarouselLayout layout;
  final SoftDotStyle indicator;
  final IndexedWidgetBuilder? thumbnailBuilder;

  /// An accessible display name such as a product or destination name.
  final String Function(int index)? itemLabel;

  /// Called once per logical selection change, including a clamped selection
  /// after items are removed. Empty collections have no selection.
  final ValueChanged<int>? onIndexChanged;
  final double height;

  @override
  State<SoftCarousel> createState() => _SoftCarouselState();
}

class _SoftCarouselState extends State<SoftCarousel> {
  final _thumbnails = ScrollController();
  static const double _thumbExtent = 66;
  final _index = ValueNotifier(0);
  bool get _loop => widget.loop && widget.itemCount > 1;
  int get _pageCount => widget.itemCount + (_loop ? 2 : 0);
  late PageController _pages = _newController();
  PageController _newController() => PageController(
    initialPage: _index.value + (_loop ? 1 : 0),
    keepPage: false,
  );
  int _logical(int page) => _loop ? (page - 1) % widget.itemCount : page;
  String _label(int index) => widget.itemLabel?.call(index) ?? '${index + 1}';

  @override
  void didUpdateWidget(SoftCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount == widget.itemCount &&
        oldWidget.loop == widget.loop &&
        oldWidget.layout == widget.layout) {
      return;
    }
    final previous = _index.value;
    _index.value = widget.itemCount == 0
        ? 0
        : _index.value.clamp(0, widget.itemCount - 1);
    final oldController = _pages;
    _pages = _newController();
    oldController.dispose();
    if (widget.itemCount > 0 && previous != _index.value) {
      final expected = _pages;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages == expected) {
          widget.onIndexChanged?.call(_index.value);
        }
      });
    }
    _showThumbnail();
  }

  @override
  void dispose() {
    _thumbnails.dispose();
    _pages.dispose();
    _index.dispose();
    super.dispose();
  }

  void _showThumbnail() {
    if (widget.thumbnailBuilder == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_thumbnails.hasClients) return;
      final position = _thumbnails.position;
      final start = _index.value * _thumbExtent;
      if (start >= position.pixels &&
          start + _thumbExtent <=
              position.pixels + position.viewportDimension) {
        return;
      }
      final target = (start - (position.viewportDimension - _thumbExtent) / 2)
          .clamp(0.0, position.maxScrollExtent);
      if (MediaQuery.disableAnimationsOf(context)) {
        _thumbnails.jumpTo(target);
      } else {
        _thumbnails.animateTo(
          target,
          duration: const Duration(milliseconds: 210),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool _onScroll(ScrollNotification notice) {
    if (notice.depth != 0 ||
        notice.metrics.axis != Axis.horizontal ||
        !_pages.hasClients ||
        widget.itemCount == 0) {
      return false;
    }
    final page = carouselPage(_pages);
    final physical = page.round().clamp(0, _pageCount - 1);
    final next = _logical(physical);
    if (next != _index.value) {
      _index.value = next;
      widget.onIndexChanged?.call(next);
      _showThumbnail();
    }
    if (notice is ScrollEndNotification &&
        _loop &&
        (physical == 0 || physical == _pageCount - 1)) {
      final controller = _pages;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _pages == controller &&
            controller.hasClients &&
            !controller.position.isScrollingNotifier.value &&
            (carouselPage(controller) - physical).abs() < .001) {
          controller.jumpToPage(next + 1);
        }
      });
    }
    return false;
  }

  void _go(int page) {
    if (!_pages.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 310),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _step(int direction) {
    var page = carouselPage(_pages).round().clamp(0, _pageCount - 1);
    if (_loop && (page == 0 || page == _pageCount - 1)) {
      page = _logical(page) + 1;
      _pages.jumpToPage(page);
    }
    _go((page + direction).clamp(0, _pageCount - 1));
  }

  void _selectThumbnail(int index) {
    var target = index + (_loop ? 1 : 0);
    final current = carouselPage(_pages);
    if (_loop &&
        index == 0 &&
        (_pageCount - 1 - current).abs() < (target - current).abs()) {
      target = _pageCount - 1;
    }
    if (_loop &&
        index == widget.itemCount - 1 &&
        current.abs() < (target - current).abs()) {
      target = 0;
    }
    _go(target);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemCount == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = MaterialLocalizations.of(context);
    final multiple = widget.itemCount > 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: widget.height,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: KeyedSubtree(
              key: ObjectKey(_pages),
              child: widget.layout == SoftCarouselLayout.deck
                  ? CarouselDeck(
                      controller: _pages,
                      pageCount: _pageCount,
                      logicalIndex: _logical,
                      itemBuilder: widget.itemBuilder,
                      loop: _loop,
                    )
                  : PageView.builder(
                      controller: _pages,
                      itemCount: _pageCount,
                      physics: multiple
                          ? null
                          : const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, page) => CarouselItemPosition(
                        controller: _pages,
                        page: page,
                        child: Builder(
                          builder: (context) =>
                              widget.itemBuilder(context, _logical(page)),
                        ),
                      ),
                    ),
            ),
          ),
        ),
        if (widget.thumbnailBuilder case final builder? when multiple)
          SizedBox(
            height: 56,
            child: ListView.builder(
              controller: _thumbnails,
              scrollDirection: Axis.horizontal,
              itemExtent: _thumbExtent,
              itemCount: widget.itemCount,
              itemBuilder: (context, i) => ValueListenableBuilder<int>(
                valueListenable: _index,
                child: builder(context, i),
                builder: (context, index, thumbnail) => Semantics(
                  selected: i == index,
                  child: IconButton(
                    tooltip: 'Show ${_label(i)}',
                    onPressed: () => _selectThumbnail(i),
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      side: BorderSide(
                        color: i == index
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        width: i == index ? 3 : 1,
                      ),
                    ),
                    icon: thumbnail!,
                  ),
                ),
              ),
            ),
          ),
        if (multiple || widget.itemLabel != null)
          ValueListenableBuilder<int>(
            valueListenable: _index,
            builder: (context, index, _) {
              final label = widget.itemLabel?.call(index);
              return Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        [
                          if (label != null) label,
                          if (multiple) '${index + 1} of ${widget.itemCount}',
                        ].join(' · '),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  if (multiple) ...[
                    IconButton(
                      tooltip: l10n.previousPageTooltip,
                      onPressed: _loop || index > 0 ? () => _step(-1) : null,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    IconButton(
                      tooltip: l10n.nextPageTooltip,
                      onPressed: _loop || index < widget.itemCount - 1
                          ? () => _step(1)
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                    ),
                  ],
                ],
              );
            },
          ),
        if (multiple)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ExcludeSemantics(
              child: buildCarouselIndicator(
                controller: _pages,
                itemCount: widget.itemCount,
                style: widget.indicator,
                loop: _loop,
              ),
            ),
          ),
      ],
    );
  }
}
