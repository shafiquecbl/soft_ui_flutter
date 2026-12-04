import 'package:material_ui/material_ui.dart';

import '../../foundations/app_radius.dart';

CarouselViewThemeData carouselViewTheme(CardThemeData card) =>
    CarouselViewThemeData(
      backgroundColor: card.color,
      shape: AppRadius.r16Shape,
      elevation: card.elevation,
      itemClipBehavior: card.clipBehavior,
    );
