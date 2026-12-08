import 'package:material_ui/material_ui.dart';

import 'ambient_demo.dart';
import 'live_data_demo.dart';
import 'loading_demo.dart';
import 'media_demo.dart';
import 'navigation_demo.dart';
import 'notice_demo.dart';
import 'press_samples.dart';
import 'queue_demo.dart';
import 'reveal_demo.dart';
import 'scroll_demo.dart';
import 'selection_demo.dart';
import 'sheet_demo.dart';

enum MotionGroup {
  press(
    'press',
    'Tap, hold & repeat',
    'Compare button presses, release a hold early, then try again.',
    Icons.touch_app_outlined,
    PressSamples(includeHold: true),
  ),
  selection(
    'selection',
    'Selection & toggles',
    'Switch plans twice while the route notes are moving.',
    Icons.toggle_on_outlined,
    SelectionDemo(),
  ),
  reveal(
    'reveal',
    'Menus & reveal',
    'Open a menu, then reverse it before it settles.',
    Icons.unfold_more_rounded,
    RevealDemo(),
  ),
  navigation(
    'navigation',
    'Screen transitions',
    'Open a trail, pull down its photo, then release.',
    Icons.open_in_full_rounded,
    NavigationDemo(),
  ),
  queue(
    'queue',
    'List changes',
    'Drag a deck or use its menu to move it up or down.',
    Icons.format_list_numbered_rounded,
    QueueDemo(),
  ),
  scroll(
    'scroll',
    'Scroll & layout',
    'Scroll down, change direction and resize the view.',
    Icons.view_day_outlined,
    ScrollDemo(),
  ),
  sheet(
    'sheets',
    'Sheets & keyboard',
    'Drag the sheet, scroll its contents and edit a field.',
    Icons.vertical_align_bottom_rounded,
    SheetDemo(),
  ),
  loading(
    'loading',
    'Loading & recovery',
    'Load the coast map, interrupt a slow load or retry a failure.',
    Icons.sync_rounded,
    LoadingDemo(),
  ),
  notices(
    'notices',
    'Notifications & undo',
    'Archive two notes, then undo the first from its notice.',
    Icons.notifications_outlined,
    NoticeDemo(),
  ),
  live(
    'live-data',
    'Text & live values',
    'Interrupt a reply or change the tide while the gauge moves.',
    Icons.show_chart_rounded,
    LiveDataDemo(),
  ),
  media(
    'media',
    'Pan & zoom',
    'Fly between landmarks, then touch the map mid-flight.',
    Icons.zoom_in_map_rounded,
    MediaDemo(),
  ),
  ambient(
    'ambient',
    'Expressive & ambient',
    'Double-tap the coast to save it, then change the wind.',
    Icons.air_rounded,
    AmbientDemo(),
  );

  const MotionGroup(this.slug, this.title, this.hint, this.icon, this.demo);
  final String slug, title, hint;
  final IconData icon;
  final Widget demo;
  String get route => '/motion/$slug';
}
