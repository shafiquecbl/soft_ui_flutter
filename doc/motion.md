# Motion

Import optional interactions from `package:soft_ui_flutter/motion.dart`. They work with either Soft Surface or your existing Material theme and respect the system's reduced-motion preference.

```dart
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget saveButton(VoidCallback? onSave) => SoftPress(
  builder: (_, states) => FilledButton(
    statesController: states,
    onPressed: onSave,
    child: const Text('Save'),
  ),
);
```

| Interaction | Usage |
|---|---|
| `SoftPress` | Pass its states controller to the regular button. The button still owns activation, focus and hit testing. |
| `SoftSwipePanels` | Give it a bounded width, a selected index and a list of panels. Update the same index from your tabs and its `onIndexChanged` callback. |
| `SoftPageIndicator` | Supply the same `PageController` as your `PageView` and an item count. Choose a stretching pill or an active dot. It follows partial swipes in both directions. |
| `SoftCarousel` | Supply `itemCount` and an `itemBuilder`. Enable `loop` for first/last wrap, choose page or deck presentation, and optionally provide thumbnails and accessible item names. Dots, previous/next controls and thumbnail selection share one position. |
| `SoftDragPanel` | Place the panel in a bounded area, such as an `Expanded`. Supply a header and title, then attach the controller from `bodyBuilder` to your scrolling list. The handle supports drag and button activation. |
| `SoftShimmerHint` | Wrap the icon inside an existing control and supply an `AxisDirection`. The highlight runs once on appearance and again when direction changes. The enclosing button keeps its original action and semantics. |
| `SoftActionFeedback` | Pass a `SoftActionState`, four localized labels and your callback. Set `working` as the operation begins, then `success` or `failure` from its result. Tapping the failure state calls the same callback to retry. |
| `SoftReveal` | Set `expanded` and supply one section or several rows. Keep persistent input values in the parent when closing a section. |
| `SoftExpandCard` | Supply a cover, title and detail body. A stable item key allows the transition to find the same card on return. The detail route provides the surrounding scroll view. |
| `SoftAnimatedValue` | Set a numeric target. Use the builder's displayed value for both the number and its graphic so they move together. |
| `SoftAnimatedList<T>` | Provide items, a stable ID and a row builder. Update the same list to insert, remove or undo. Supply `onReorder` for draggable rows. |
| `SoftAsyncContent<T>` | Pass the last good data, loading flag and error. Place the feedback slot alongside your content. Brief requests skip the loading indicator, and a refresh can show progress or retry alongside existing data. The app owns the request. |
| `SoftStreamingText` | Pass a reply ID, cumulative text and streaming flag. Incoming text is revealed in place. Change the ID for a replacement reply or set `isStreaming` to false on stop or completion. |
| `SoftHoldToConfirm` | Supply a label and `onConfirmed`. Releasing early cancels. The screen owns the confirmed state and decides what happens next. |
| `SoftHoldToRepeat` | Supply an icon, tooltip and `onStep`. Tap for one step or hold for repeated steps. Pass null at the limit to disable the control. |
| `SoftFavouriteTransfer` | Give the destination control a stable global key. Pass that key and the saved state to the source. When the user saves, update the state and call the builder's flight callback. Unsave to cancel a flight. |

### Paging and photo motion

For an existing pager, place `SoftPageIndicator(controller: pages, itemCount: photos.length)` below its `PageView`. The screen owns and disposes `pages`. For a carousel that owns paging and controls, pass builders instead:

```dart
Widget postcards(List<({String name, String asset})> photos) => SoftCarousel(
  itemCount: photos.length,
  itemLabel: (i) => photos[i].name,
  loop: true,
  layout: SoftCarouselLayout.deck,
  indicator: SoftDotStyle.stretch,
  thumbnailBuilder: (_, i) => Image.asset(photos[i].asset, fit: BoxFit.cover),
  itemBuilder: (_, i) => Image.asset(photos[i].asset, fit: BoxFit.cover),
);
```

For a scrolling photo behind a stationary caption, use `SoftCarouselLayout.page` and wrap just the image in `SoftCarouselParallax(child: ...)`. The crop also works with reduced motion. `onIndexChanged` reports indices into your original collection when the selection changes, including at a loop boundary.
