import 'package:material_ui/material_ui.dart' hide AlertDialog, showLicensePage;
import 'package:material_ui/material_ui.dart' as material;

import 'alert_dialog.dart';
import 'license_page.dart' show aboutApplicationName, showLicensePage;

class AboutListTile extends material.AboutListTile {
  const AboutListTile({
    super.key,
    super.icon,
    super.child,
    super.applicationName,
    super.applicationVersion,
    super.applicationIcon,
    super.applicationLegalese,
    super.aboutBoxChildren,
    super.dense,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ListTile(
      shape: const RoundedRectangleBorder(),
      tileColor: Colors.transparent,
      leading: icon ?? const Icon(Icons.info_outline_rounded),
      title:
          child ??
          Text(
            MaterialLocalizations.of(context).aboutListTileTitle(
              aboutApplicationName(context, applicationName),
            ),
          ),
      dense: dense,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => showAboutDialog(
        context: context,
        applicationName: applicationName,
        applicationVersion: applicationVersion,
        applicationIcon: applicationIcon,
        applicationLegalese: applicationLegalese,
        children: aboutBoxChildren,
      ),
    ),
  );
}

class AboutDialog extends material.AboutDialog {
  const AboutDialog({
    super.key,
    super.applicationName,
    super.applicationVersion,
    super.applicationIcon,
    super.applicationLegalese,
    super.children,
  }) : _adaptive = false;
  const AboutDialog.adaptive({
    super.key,
    super.applicationName,
    super.applicationVersion,
    super.applicationIcon,
    super.applicationLegalese,
    super.children,
  }) : _adaptive = true;
  final bool _adaptive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_adaptive &&
        (theme.platform == TargetPlatform.iOS ||
            theme.platform == TargetPlatform.macOS)) {
      return material.AboutDialog.adaptive(
        applicationName: applicationName,
        applicationVersion: applicationVersion,
        applicationIcon: applicationIcon,
        applicationLegalese: applicationLegalese,
        children: children,
      );
    }
    final local = MaterialLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      icon: applicationIcon == null
          ? null
          : Center(
              child: CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                child: applicationIcon,
              ),
            ),
      title: Text(
        aboutApplicationName(context, applicationName),
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          if (applicationVersion?.isNotEmpty ?? false)
            Text(
              applicationVersion!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          for (final child in children ?? const <Widget>[])
            DefaultTextStyle.merge(textAlign: TextAlign.center, child: child),
          if (applicationLegalese?.isNotEmpty ?? false)
            Text(
              applicationLegalese!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.pop(context),
          child: Text(local.closeButtonLabel),
        ),
        FilledButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: applicationName,
            applicationVersion: applicationVersion,
            applicationIcon: applicationIcon,
            applicationLegalese: applicationLegalese,
          ),
          child: Text(
            local.viewLicensesButtonLabel,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

void showAboutDialog({
  required BuildContext context,
  String? applicationName,
  String? applicationVersion,
  Widget? applicationIcon,
  String? applicationLegalese,
  List<Widget>? children,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
}) {
  showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    builder: (BuildContext context) {
      return AboutDialog(
        applicationName: applicationName,
        applicationVersion: applicationVersion,
        applicationIcon: applicationIcon,
        applicationLegalese: applicationLegalese,
        children: children,
      );
    },
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
  );
}

void showAdaptiveAboutDialog({
  required BuildContext context,
  String? applicationName,
  String? applicationVersion,
  Widget? applicationIcon,
  String? applicationLegalese,
  List<Widget>? children,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
}) {
  showAdaptiveDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    builder: (BuildContext context) {
      return AboutDialog.adaptive(
        applicationName: applicationName,
        applicationVersion: applicationVersion,
        applicationIcon: applicationIcon,
        applicationLegalese: applicationLegalese,
        children: children,
      );
    },
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
  );
}
