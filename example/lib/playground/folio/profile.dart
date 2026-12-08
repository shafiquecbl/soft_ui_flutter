import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, SystemUiOverlayStyle;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

import 'record_layout.dart';
import 'studio.dart';

class Profile extends StatelessWidget {
  const Profile({super.key, required this.person});
  final Colleague person;
  static Future<void> open(BuildContext source, Colleague person) {
    final navigator = Navigator.of(source);
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    Rect? sourceRect() {
      if (!source.mounted) return null;
      final box = source.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return null;
      return box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    }

    final themes = InheritedTheme.capture(from: source, to: navigator.context);
    final start = sourceRect();
    final reduced = MediaQuery.disableAnimationsOf(source);
    FocusManager.instance.primaryFocus?.unfocus();
    return navigator.push<void>(
      PageRouteBuilder<void>(
        settings: RouteSettings(name: '/folio/people/${person.name}'),
        transitionDuration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 420),
        reverseTransitionDuration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => themes.wrap(Profile(person: person)),
        transitionsBuilder: (context, animation, _, child) {
          if (reduced || start == null || animation.isCompleted) return child;
          return LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              final t = Curves.easeInOutCubic.transform(animation.value);
              final bounds = Rect.lerp(
                sourceRect() ?? start,
                Offset.zero & size,
                t,
              )!;
              return Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: .12 * t),
                    ),
                  ),
                  Positioned.fromRect(
                    rect: bounds,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16 * (1 - t)),
                      child: FittedBox(
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.topCenter,
                        clipBehavior: Clip.hardEdge,
                        child: SizedBox.fromSize(size: size, child: child),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _sheet(BuildContext context, bool cv) {
    final t = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(cv ? 'Résumé' : 'Contact', style: t.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(person.fullName, style: t.textTheme.titleLarge),
              if (cv) ...[
                Text(person.role),
                const SizedBox(height: 16),
                Text(person.bio),
                const Divider(height: 32),
                Text(person.company, style: t.textTheme.titleMedium),
                Text('${person.pastRole} · ${person.period}'),
                const SizedBox(height: 20),
                SoftPress(
                  builder: (_, states) => FilledButton.tonal(
                    statesController: states,
                    onPressed: () => Navigator.pop(c),
                    child: const Text('Close'),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                SelectableText(person.email),
                const SizedBox(height: 16),
                SoftPress(
                  builder: (_, states) => FilledButton.icon(
                    statesController: states,
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: person.email),
                      );
                      if (!c.mounted) return;
                      Navigator.pop(c);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Email address copied')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy email'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = person;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.25,
                child: Image.asset(
                  p.photo,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -.48),
                ),
              ),
              const Positioned.fill(
                child: IgnorePointer(
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle.light,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: FractionallySizedBox(
                        widthFactor: 1,
                        heightFactor: .36,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x66000000), Colors.transparent],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + 8,
                start: 16,
                child: SoftPress(
                  builder: (_, states) => IconButton.filled(
                    statesController: states,
                    tooltip: 'Back',
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: t.colorScheme.surfaceContainerLow,
                      foregroundColor: t.colorScheme.onSurface,
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.fullName, style: t.textTheme.headlineMedium),
                Text('${p.role} · ${p.team}', style: t.textTheme.bodyLarge),
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: SoftPress(
                            builder: (_, states) => FilledButton.icon(
                              statesController: states,
                              onPressed: () => _sheet(context, false),
                              icon: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 19,
                              ),
                              label: const Text('Contact'),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: SoftPress(
                            builder: (_, states) => FilledButton.tonalIcon(
                              statesController: states,
                              onPressed: () => _sheet(context, true),
                              icon: const Icon(
                                Icons.description_outlined,
                                size: 19,
                              ),
                              label: const Text('View CV'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('About', style: t.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(p.bio),
                const SizedBox(height: 20),
                Text('Experience', style: t.textTheme.titleMedium),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    contentPadding: isFlushPageRecord(context)
                        ? EdgeInsets.zero
                        : null,
                    leading: const Icon(Icons.work_outline_rounded),
                    title: Text(p.company),
                    subtitle: Text('${p.pastRole} · ${p.period}'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
