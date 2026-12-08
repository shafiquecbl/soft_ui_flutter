import 'package:soft_ui_flutter/material.dart';

import 'indicator_demo.dart';
import '../motion_gallery.dart' show MotionScene;
import 'gallery/motion/motion_gallery.dart' show MotionGroup;
import 'gallery/motion/flutter_way/way_studies.dart' show WayStudy;
import 'gallery/motion/reading_library_page.dart';
import 'gallery/motion/reusable_motion_page.dart';
import 'gallery/motion/trail_planner_page.dart';

typedef MotionPreview = ({
  String family,
  String title,
  Widget Function(ValueChanged<Brightness>) page,
});

final motionPreviews = <String, MotionPreview>{
  for (final scene in MotionScene.values)
    scene.name: (
      family: 'Essentials',
      title: scene.api,
      page: (_) => scene.page(),
    ),
  'dots': (
    family: 'Essentials',
    title: 'Animated page dots',
    page: (_) => _demo('Page indicator', const IndicatorDemo()),
  ),
  for (final group in MotionGroup.values)
    'interaction-${group.slug}': (
      family: 'Interaction patterns',
      title: group.title,
      page: (_) => _demo(group.title, group.demo),
    ),
  for (final study in WayStudy.values)
    study.slug: (
      family: 'Motion studies',
      title: study.title,
      page: (_) => _demo(study.title, study.demo),
    ),
  'reading-plan': (
    family: 'Combined examples',
    title: 'Reading plan',
    page: (change) => ReusableMotionPage(onThemeChanged: change),
  ),
  'trail-planner': (
    family: 'Combined examples',
    title: 'Favourite transfer',
    page: (change) => TrailPlannerPage(onThemeChanged: change),
  ),
  'reading-library': (
    family: 'Combined examples',
    title: 'Reading library',
    page: (change) => ReadingLibraryPage(onThemeChanged: change),
  ),
};

Widget _demo(String title, Widget demo) => Scaffold(
  appBar: AppBar(titleSpacing: 20, title: Text(title)),
  body: SafeArea(top: false, child: demo),
);
