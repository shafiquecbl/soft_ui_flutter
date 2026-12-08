import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import 'application_name.dart' if (dart.library.io) 'application_name_io.dart';

String aboutApplicationName(BuildContext context, String? name) =>
    name ??
    context.findAncestorWidgetOfExactType<Title>()?.title ??
    executableName;

class LicensePage extends material.LicensePage {
  const LicensePage({
    super.key,
    super.applicationName,
    super.applicationVersion,
    super.applicationIcon,
    super.applicationLegalese,
  });
  @override
  State<LicensePage> createState() => _LicensePageState();
}

class _LicensePageState extends State<LicensePage> {
  late final packages = loadPackages();
  Future<Map<String, List<LicenseEntry>>> loadPackages() async {
    final result = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final name in entry.packages) {
        (result[name] ??= []).add(entry);
      }
    }
    return result;
  }

  AppBar _pageBar(String title) => AppBar(
    leadingWidth: 64,
    leading: const Padding(
      padding: EdgeInsetsDirectional.only(start: 16),
      child: Center(child: BackButton()),
    ),
    titleSpacing: 12,
    title: Text(title),
  );

  void openPackage(String name, List<LicenseEntry> entries) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: _pageBar(name),
          body: SafeArea(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const Divider(height: 32),
              itemBuilder: (_, i) => SelectableText(
                entries[i].paragraphs.map((p) => p.text).join('\n\n'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Keep the Material master/details view on wide windows.
    if (MediaQuery.sizeOf(context).width >= 720) {
      return material.LicensePage(
        applicationName: widget.applicationName,
        applicationVersion: widget.applicationVersion,
        applicationIcon: widget.applicationIcon,
        applicationLegalese: widget.applicationLegalese,
      );
    }
    return Scaffold(
      appBar: _pageBar(MaterialLocalizations.of(context).licensesPageTitle),
      body: SafeArea(
        child: FutureBuilder<Map<String, List<LicenseEntry>>>(
          future: packages,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Licenses could not be loaded.'));
            }
            final data = snapshot.data;
            if (data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final names = [
              if (data.isNotEmpty) data.keys.first,
              ...(data.keys.skip(1).toList()
                ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()))),
            ];
            final name = aboutApplicationName(context, widget.applicationName);
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: names.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                if (index == 0) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      ?widget.applicationIcon,
                      if (name.isNotEmpty)
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      if (widget.applicationVersion != null)
                        Text(widget.applicationVersion!),
                      if (widget.applicationLegalese != null)
                        Text(
                          widget.applicationLegalese!,
                          textAlign: TextAlign.center,
                        ),
                    ],
                  );
                }
                final i = index - 1;
                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    title: Text(names[i]),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => openPackage(names[i], data[names[i]]!),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

void showLicensePage({
  required BuildContext context,
  String? applicationName,
  String? applicationVersion,
  Widget? applicationIcon,
  String? applicationLegalese,
  bool useRootNavigator = false,
}) {
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );
  Navigator.of(context, rootNavigator: useRootNavigator).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => themes.wrap(
        LicensePage(
          applicationName: applicationName,
          applicationVersion: applicationVersion,
          applicationIcon: applicationIcon,
          applicationLegalese: applicationLegalese,
        ),
      ),
    ),
  );
}
