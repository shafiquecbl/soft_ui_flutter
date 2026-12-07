import 'package:material_ui/material_ui.dart';

CarouselViewThemeData carouselViewTheme(CardThemeData card) =>
    CarouselViewThemeData(
      backgroundColor: card.color,
      shape: card.shape as OutlinedBorder?,
      elevation: card.elevation,
      itemClipBehavior: card.clipBehavior,
    );
