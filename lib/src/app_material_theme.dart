import 'package:material_ui/material_ui.dart';

import 'apply_theme_settings.dart';
import 'components/buttons/button_bar_theme.dart';
import 'components/buttons/button_theme.dart';
import 'components/buttons/elevated_button_theme.dart';
import 'components/buttons/filled_button_theme.dart';
import 'components/buttons/floating_action_button_theme.dart';
import 'components/buttons/icon_button_theme.dart';
import 'components/buttons/outlined_button_theme.dart';
import 'components/buttons/text_button_theme.dart';
import 'components/collections/carousel_view_theme.dart';
import 'components/collections/data_table_theme.dart';
import 'components/collections/expansion_tile_theme.dart';
import 'components/collections/list_tile_theme.dart';
import 'components/collections/scrollbar_theme.dart';
import 'components/feedback/badge_theme.dart';
import 'components/feedback/banner_theme.dart';
import 'components/feedback/progress_indicator_theme.dart';
import 'components/feedback/snack_bar_theme.dart';
import 'components/feedback/tooltip_theme.dart';
import 'components/icons/icon_theme.dart';
import 'components/inputs/input_decoration_theme.dart';
import 'components/inputs/search_bar_theme.dart';
import 'components/inputs/search_view_theme.dart';
import 'components/inputs/text_selection_theme.dart';
import 'components/menus/dropdown_menu_theme.dart';
import 'components/menus/menu_bar_theme.dart';
import 'components/menus/menu_button_theme.dart';
import 'components/menus/menu_theme.dart';
import 'components/menus/popup_menu_theme.dart';
import 'components/navigation/app_bar_theme.dart';
import 'components/navigation/bottom_app_bar_theme.dart';
import 'components/navigation/bottom_navigation_bar_theme.dart';
import 'components/navigation/navigation_bar_theme.dart';
import 'components/navigation/navigation_drawer_theme.dart';
import 'components/navigation/navigation_rail_theme.dart';
import 'components/navigation/tab_bar_theme.dart';
import 'components/pickers/date_picker_theme.dart';
import 'components/pickers/time_picker_theme.dart';
import 'components/selection/checkbox_theme.dart';
import 'components/selection/chip_theme.dart';
import 'components/selection/radio_theme.dart';
import 'components/selection/segmented_button_theme.dart';
import 'components/selection/slider_theme.dart';
import 'components/selection/switch_theme.dart';
import 'components/selection/toggle_buttons_theme.dart';
import 'components/surfaces/bottom_sheet_theme.dart';
import 'components/surfaces/card_theme.dart';
import 'components/surfaces/dialog_theme.dart';
import 'components/surfaces/divider_theme.dart';
import 'extensions/app_media_colors.dart';
import 'extensions/badge_palette.dart';
import 'extensions/countdown_colors.dart';
import 'extensions/feedback_colors.dart';
import 'foundations/color_scheme.dart';
import 'foundations/colors.dart';
import 'foundations/theme_settings.dart';
import 'foundations/typography.dart';

/// Soft Surface pairs flat cards with rounded controls and coordinated light and dark colors.
abstract final class SoftSurfaceTheme {
  static ThemeData light({ThemeSettings? settings}) =>
      _build(Brightness.light, settings ?? ThemeSettings());
  static ThemeData dark({ThemeSettings? settings}) =>
      _build(Brightness.dark, settings ?? ThemeSettings());

  /// Neutral circular action on the page surface, as used in gallery app bars.
  static ButtonStyle cardIconButtonStyle(BuildContext context) =>
      cardIconStyle(Theme.of(context).colorScheme);

  /// Align the glyph within its 48 dp touch target.
  static ButtonStyle plainIconButtonStyle([
    AlignmentDirectional alignment = AlignmentDirectional.center,
  ]) => plainIconStyle(alignment);

  /// Pass as the builder of showDatePicker for the compact portrait calendar.
  static Widget datePickerBuilder(BuildContext context, Widget? child) =>
      compactDatePicker(context, child);

  /// The secondary tab treatment derives from the active primary tab theme.
  static TabBarThemeData secondaryTabs(ThemeData theme) =>
      secondaryTabTheme(theme);

  static ThemeData _build(Brightness brightness, ThemeSettings settings) {
    final dark = brightness == Brightness.dark;
    final exactScheme = dark ? settings.darkScheme : settings.lightScheme;
    final seed = settings.seedColor;
    final colorScheme =
        exactScheme ??
        (seed == null
            ? presetColorScheme(brightness)
            : ColorScheme.fromSeed(seedColor: seed, brightness: brightness));
    final palette = AppColors(
      colorScheme,
      isPreset: exactScheme == null && seed == null,
    );
    final fontFamily = settings.fontFamily ?? themeFontFamily;
    final typography = textTheme(colorScheme, fontFamily, settings.textTheme);
    final sliders = sliderTheme(
      colorScheme,
      typography.labelMedium!,
      usePresetAccent: palette.isPreset,
    );
    final card = cardTheme(palette);
    final field = inputDecorationTheme(
      palette,
      settings.textTheme,
      settings.fontFamily,
    );
    final dropdown = dropdownMenuTheme(palette, typography.titleMedium, field);
    final countdown = dark ? darkCountdownColors : lightCountdownColors;
    final badges = dark ? darkBadgePalette : lightBadgePalette;
    final base = ThemeData(
      extensions: [
        countdown,
        mediaColors,
        badges,
        feedbackColors(brightness, badges, countdown),
      ],
      fontFamily: fontFamily,
      useMaterial3: true,
      brightness: brightness,
      primaryColor: colorScheme.primary,
      disabledColor: palette.disabled,
      scaffoldBackgroundColor: colorScheme.surface,
      hintColor: palette.hint,
      cardColor: colorScheme.surfaceContainerLow,
      shadowColor: palette.shadow,
      colorScheme: colorScheme,
      textTheme: typography,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      filledButtonTheme: filledButtonTheme,
      // The gallery includes the pinned SDK’s legacy ButtonBar.
      // ignore: deprecated_member_use
      buttonBarTheme: buttonBarTheme,
      buttonTheme: buttonTheme,
      textSelectionTheme: textSelectionTheme(colorScheme),
      menuTheme: menuTheme(dropdown),
      menuBarTheme: menuBarTheme,
      floatingActionButtonTheme: floatingActionButtonTheme,
      progressIndicatorTheme: progressIndicatorTheme(colorScheme, sliders),
      scrollbarTheme: scrollbarTheme(colorScheme),
      sliderTheme: sliders,
      datePickerTheme: datePickerTheme(colorScheme, typography),
      timePickerTheme: timePickerTheme(palette, typography),
      chipTheme: chipTheme(palette, typography.labelLarge!),
      segmentedButtonTheme: segmentedButtonTheme(colorScheme),
      toggleButtonsTheme: toggleButtonsTheme(colorScheme),
      menuButtonTheme: menuButtonTheme(
        colorScheme,
        usePairedInk: !palette.isPreset,
      ),
      // The painted trailing control sits inside its native touch box.
      listTileTheme: listTileTheme,
      badgeTheme: badgeTheme(colorScheme),
      expansionTileTheme: expansionTileTheme(palette, card),
      tooltipTheme: tooltipTheme(palette, typography),
      snackBarTheme: snackBarTheme(palette, typography, card),
      navigationDrawerTheme: navigationDrawerTheme(
        colorScheme,
        typography,
        palette.navigationIndicatorInk,
      ),
      navigationRailTheme: navigationRailTheme(
        colorScheme,
        typography,
        palette.navigationIndicatorInk,
      ),
      navigationBarTheme: navigationBarTheme(
        colorScheme,
        typography,
        palette.navigationIndicatorInk,
      ),
      bottomAppBarTheme: bottomAppBarTheme(colorScheme),
      bottomNavigationBarTheme: bottomNavigationBarTheme(
        colorScheme,
        typography,
      ),
      bannerTheme: bannerTheme(colorScheme, typography),
      radioTheme: radioTheme(palette),
      iconButtonTheme: iconButtonTheme(colorScheme),
      tabBarTheme: tabBarTheme(colorScheme, typography),
      searchBarTheme: searchBarTheme(colorScheme),
      searchViewTheme: searchViewTheme(colorScheme, typography),
      checkboxTheme: checkboxTheme(colorScheme, palette.checkOutline),
      switchTheme: switchTheme(colorScheme, palette.switchThumb),
      iconTheme: iconTheme(palette),
      appBarTheme: appBarTheme(palette, typography),
      elevatedButtonTheme: elevatedButtonThemeData(colorScheme),
      outlinedButtonTheme: outlinedButtonThemeData(colorScheme),
      textButtonTheme: textButtonTheme(colorScheme),
      inputDecorationTheme: field,
      dropdownMenuTheme: dropdown,
      dialogTheme: dialogTheme(palette),
      bottomSheetTheme: bottomSheetTheme(palette),
      dividerTheme: dividerTheme(palette),
      dataTableTheme: dataTableTheme(colorScheme, typography, card),
      cardTheme: card,
      carouselViewTheme: carouselViewTheme(card),
      popupMenuTheme: popupThemeForCard(card),
    );
    return applyThemeSettings(base, settings);
  }
}

/// Compatibility name used by the original local gallery.
typedef AppMaterialTheme = SoftSurfaceTheme;
