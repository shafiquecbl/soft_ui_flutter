import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// A vertical list that animates changes to the caller's ordered [items].
///
/// [itemId] must return a unique, stable ID for each item. Removing an item
/// keeps its last value available to [itemBuilder] during its exit. Restoring
/// its ID during that exit reverses the animation and preserves row state.
class SoftAnimatedList<T> extends StatefulWidget {
  const SoftAnimatedList({
    super.key,
    required this.items,
    required this.itemId,
    required this.itemBuilder,
    this.onReorder,
    this.header,
    this.padding = EdgeInsets.zero,
    this.buildDefaultDragHandles = true,
  });

  final List<T> items;
  final Object Function(T item) itemId;

  /// The index identifies the displayed slot, including any exiting rows.
  /// Pass it to [ReorderableDragStartListener] when building a custom handle.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Receives indexes in [items]. Remove at the first, then insert at the second.
  final ReorderCallback? onReorder;

  /// Scrolls with the rows.
  final Widget? header;
  final EdgeInsetsGeometry padding;

  /// Enables long-press dragging of the entire row when [onReorder] is set.
  /// Set to false when supplying a drag handle in [itemBuilder].
  final bool buildDefaultDragHandles;

  @override
  State<SoftAnimatedList<T>> createState() => _SoftAnimatedListState<T>();
}

class _Row<T> {
  _Row(this.id, this.item);
  final Object id;
  T item;
  final key = GlobalKey();
  AnimationController? size;
  bool exiting = false;
  double offset = 0;
}

class _SoftAnimatedListState<T> extends State<SoftAnimatedList<T>>
    with TickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 260);
  late final _move = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  );
  final _rows = ValueNotifier<List<_Row<T>>>([]);
  List<Object>? _dropOrder;
  SliverReorderableListState? _dragList;
  int _dragSession = 0;
  bool _cancelPending = false;

  double get _remaining => 1 - Curves.easeInOutCubic.transform(_move.value);

  @override
  void initState() {
    super.initState();
    _sync(animate: false);
  }

  @override
  void didUpdateWidget(SoftAnimatedList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(animate: !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _sync(animate: false);
  }

  void _resize(_Row<T> row, {required bool exiting, required double from}) {
    row.exiting = exiting;
    final size = row.size ??= AnimationController(
      vsync: this,
      duration: _duration,
      value: from,
    );
    if (exiting) {
      size.reverse().then((_) {
        if (!mounted ||
            _dragList != null ||
            !row.exiting ||
            !_rows.value.contains(row)) {
          return;
        }
        _rows.value = [..._rows.value]..remove(row);
        size.dispose();
      });
    } else {
      size.forward();
    }
  }

  void _sync({required bool animate}) {
    final previousIds = [
      for (final row in _rows.value)
        if (!row.exiting) row.id,
    ];
    final drag = _dragList;
    if (drag != null &&
        !listEquals(previousIds, widget.items.map(widget.itemId).toList())) {
      // Removing a native drag overlay during build can leave the same row
      // attached twice. Cancel between frames, then apply the latest model.
      if (!_cancelPending) {
        _cancelPending = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _cancelPending = false;
          if (drag.mounted) drag.cancelReorder();
          _dragList = null;
          _sync(animate: !MediaQuery.disableAnimationsOf(context));
        });
      }
      return;
    }
    final byId = {for (final row in _rows.value) row.id: row};
    final live = <_Row<T>>[];
    final ids = <Object>{};
    for (final item in widget.items) {
      final id = widget.itemId(item);
      final unique = ids.add(id);
      assert(
        unique,
        'SoftAnimatedList items must have unique IDs. Duplicate: $id',
      );
      final existing = byId[id];
      final row = existing ?? _Row(id, item);
      row.item = item;
      live.add(row);
      if (animate && (existing == null || row.exiting)) {
        _resize(row, exiting: false, from: 0);
      } else if (!animate) {
        row.exiting = false;
        row.size?.value = 1;
        row.offset = 0;
      }
    }

    // Keep consecutive exits immediately before their next surviving neighbour.
    final before = <Object?, List<_Row<T>>>{};
    Object? neighbour;
    for (final row in _rows.value.reversed) {
      if (ids.contains(row.id)) {
        neighbour = row.id;
      } else if (animate) {
        if (!row.exiting) _resize(row, exiting: true, from: 1);
        (before[neighbour] ??= []).add(row);
      } else {
        row.size?.dispose();
      }
    }
    final next = <_Row<T>>[
      for (final row in live) ...[...?before[row.id]?.reversed, row],
      ...?before[null]?.reversed,
    ];
    if (animate) {
      final survivors = _rows.value
          .where((row) => ids.contains(row.id))
          .toList();
      final reordered = !listEquals(
        survivors,
        live.where((row) => byId.containsKey(row.id)).toList(),
      );
      if (reordered && !listEquals(_dropOrder, ids.toList())) {
        _animateMove(next);
      }
    } else {
      _move.value = 1;
    }
    _dropOrder = null;
    _rows.value = next;
  }

  void _animateMove(List<_Row<T>> next) {
    // Use the actual laid-out heights, including partially collapsed rows.
    final oldTop = <_Row<T>, double>{};
    final heights = <_Row<T>, double>{};
    var top = 0.0;
    final remaining = _remaining;
    for (final row in _rows.value) {
      final box = row.key.currentContext?.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        oldTop[row] = top + row.offset * remaining;
        heights[row] = box.size.height;
        top += box.size.height;
      }
    }
    top = 0;
    for (final row in next) {
      row.offset = (oldTop[row] ?? top) - top;
      top += heights[row] ?? 0;
    }
    _move.forward(from: 0);
  }

  void _reorder(int oldIndex, int newIndex) {
    if (_cancelPending ||
        oldIndex < 0 ||
        newIndex < 0 ||
        oldIndex >= _rows.value.length ||
        newIndex >= _rows.value.length) {
      return;
    }
    final row = _rows.value[oldIndex];
    if (row.exiting) return;
    final live = _rows.value.where((row) => !row.exiting).toList();
    final from = live.indexOf(row);
    final others = [..._rows.value]..removeAt(oldIndex);
    final to = others.take(newIndex).where((row) => !row.exiting).length;
    if (from == to) return;
    live.insert(to, live.removeAt(from));
    _dropOrder = [for (final row in live) row.id];
    _dragList = null;
    widget.onReorder!(from, to);
  }

  void _finishDrag(int session) {
    // Keep fully collapsed exits in their slots until Flutter releases its
    // drag proxy. Removing a slot earlier cancels the native drag.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || session != _dragSession) return;
      _dragList = null;
      final finished = _rows.value
          .where((row) => row.exiting && row.size!.isDismissed)
          .toList();
      if (finished.isEmpty) return;
      _rows.value = _rows.value
          .where((row) => !finished.contains(row))
          .toList();
      for (final row in finished) {
        row.size!.dispose();
      }
    });
  }

  Widget _buildRow(BuildContext context, _Row<T> row, int index) {
    final size = row.size;
    Widget child = widget.itemBuilder(context, row.item, index);
    if (widget.onReorder != null && widget.buildDefaultDragHandles) {
      child = ReorderableDelayedDragStartListener(index: index, child: child);
    }
    return AnimatedBuilder(
      key: row.key,
      animation: Listenable.merge([_move, size]),
      child: ExcludeFocus(
        excluding: row.exiting,
        child: ExcludeSemantics(
          excluding: row.exiting,
          child: IgnorePointer(ignoring: row.exiting, child: child),
        ),
      ),
      builder: (_, child) {
        final amount = Curves.easeInOutCubic.transform(size?.value ?? 1);
        return Transform.translate(
          offset: Offset(0, row.offset * _remaining),
          child: ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: amount,
              child: Opacity(opacity: amount, child: child),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<_Row<T>>>(
    valueListenable: _rows,
    builder: (context, rows, _) {
      if (widget.onReorder != null) {
        return ReorderableListView.builder(
          padding: widget.padding.resolve(Directionality.of(context)),
          header: widget.header,
          buildDefaultDragHandles: false,
          onReorderStart: (index) {
            _dragSession++;
            _dragList = SliverReorderableList.maybeOf(
              rows[index].key.currentContext!,
            );
          },
          proxyDecorator: (child, _, _) => _DragProxy(
            session: _dragSession,
            onDisposed: _finishDrag,
            child: child,
          ),
          onReorderItem: _reorder,
          itemCount: rows.length,
          itemBuilder: (context, index) =>
              _buildRow(context, rows[index], index),
        );
      }
      final header = widget.header;
      final start = header == null ? 0 : 1;
      final slots = {
        for (final (index, row) in rows.indexed) row.key: index + start,
      };
      return ListView.builder(
        findChildIndexCallback: (key) => key == header?.key ? 0 : slots[key],
        padding: widget.padding,
        itemCount: rows.length + start,
        itemBuilder: (context, index) => index < start
            ? header!
            : _buildRow(context, rows[index - start], index - start),
      );
    },
  );

  @override
  void dispose() {
    for (final row in _rows.value) {
      row.size?.dispose();
    }
    _move.dispose();
    _rows.dispose();
    super.dispose();
  }
}

// The native drag proxy is disposed for both drops and canceled gestures.
class _DragProxy extends StatefulWidget {
  const _DragProxy({
    required this.session,
    required this.onDisposed,
    required this.child,
  });
  final int session;
  final ValueChanged<int> onDisposed;
  final Widget child;

  @override
  State<_DragProxy> createState() => _DragProxyState();
}

class _DragProxyState extends State<_DragProxy> {
  @override
  void dispose() {
    widget.onDisposed(widget.session);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Material(type: MaterialType.transparency, child: widget.child);
}
