import 'package:material_ui/material_ui.dart';

/// Identifies the Flutter constructor.
class WidgetSample extends StatelessWidget {
  const WidgetSample(this.constructor, this.child, {super.key});

  final String constructor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(constructor, style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}
