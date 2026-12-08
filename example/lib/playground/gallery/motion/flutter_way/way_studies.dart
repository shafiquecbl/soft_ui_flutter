import 'package:material_ui/material_ui.dart';

import 'way_basket.dart';
import 'way_carousel.dart';
import 'way_challenge.dart';
import 'way_choreography.dart';
import 'way_drag.dart';
import 'way_editor.dart';
import 'way_edition.dart';
import 'way_smart_home.dart';
import 'way_trail_pack.dart';

enum WayStudy {
  trailPack(
    'trail-pack',
    'Offline trail pack',
    'Drag the panel, inspect file sizes and save or retry.',
    Icons.download_for_offline_outlined,
    WayTrailPack(),
  ),
  carousel(
    'carousel',
    'Carousel workshop',
    'Infinite slider, swipe-driven dots and photo parallax',
    Icons.view_carousel_outlined,
    WayCarousel(),
  ),
  drag(
    'drag',
    'Task sheet',
    'Drag the task panel between its two layouts',
    Icons.drag_handle,
    WayDrag(),
  ),
  home(
    'smart-home',
    'Smart home',
    'Directional shimmer and linked room controls',
    Icons.lightbulb_outline,
    WaySmartHome(),
  ),
  choreography(
    'choreography',
    'Archive choreography',
    'Archive a print through an opening and restore it',
    Icons.animation,
    WayChoreography(),
  ),
  challenge(
    'challenge',
    'Onboarding challenge',
    'Move between the introduction and the form',
    Icons.flip_to_front,
    WayChallenge(),
  ),
  editor(
    'editor',
    'Field journal',
    'Animated navigation, side menu and save feedback',
    Icons.edit_note,
    WayEditor(),
  ),
  edition(
    'edition',
    'Edition preview',
    'Branded launch, loading shimmer and error recovery',
    Icons.auto_stories_outlined,
    WayEdition(),
  ),
  basket(
    'basket',
    'Market basket',
    'Add items, expand the basket and adjust quantities',
    Icons.shopping_basket_outlined,
    WayBasket(),
  );

  const WayStudy(this.slug, this.title, this.hint, this.icon, this.demo);
  final String slug, title, hint;
  final IconData icon;
  final Widget demo;
  String get route => '/motion/flutter-way/$slug';
}
