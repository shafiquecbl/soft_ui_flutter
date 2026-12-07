import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../extensions/feedback_colors.dart';

/// The semantic treatment of a message icon.
enum DialogTone { neutral, information, warning, error, success }

/// Material's free-form dialog, with an optional structured message layout.
class Dialog extends material.Dialog {
  const Dialog({
    super.key,
    super.backgroundColor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.insetAnimationDuration,
    super.insetAnimationCurve,
    super.insetPadding,
    super.clipBehavior,
    super.shape,
    super.alignment,
    super.child,
    super.semanticsRole,
    super.constraints,
  });
  const Dialog.fullscreen({
    super.key,
    super.backgroundColor,
    super.insetAnimationDuration,
    super.insetAnimationCurve,
    super.child,
    super.semanticsRole,
  }) : super.fullscreen();

  factory Dialog.message({
    Key? key,
    required Widget icon,
    required Widget title,
    required Widget content,
    required Widget action,
    DialogTone tone = DialogTone.neutral,
  }) => Dialog(
    key: key,
    constraints: const BoxConstraints(maxWidth: 380),
    child: Builder(
      builder: (context) {
        final text = Theme.of(context).textTheme;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DialogMessageIcon(tone: tone, icon: icon),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                namesRoute: true,
                child: DefaultTextStyle.merge(
                  style: text.headlineSmall,
                  textAlign: TextAlign.center,
                  child: title,
                ),
              ),
              const SizedBox(height: 8),
              DefaultTextStyle.merge(
                style: text.bodyMedium,
                textAlign: TextAlign.center,
                child: content,
              ),
              const SizedBox(height: 24),
              Align(alignment: AlignmentDirectional.centerEnd, child: action),
            ],
          ),
        );
      },
    ),
  );
}

class DialogMessageIcon extends StatelessWidget {
  const DialogMessageIcon({super.key, required this.tone, required this.icon});
  final DialogTone tone;
  final Widget icon;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final feedback = theme.extension<FeedbackColors>();
    final (fill, ink) = switch (tone) {
      DialogTone.neutral => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      DialogTone.information => (
        feedback?.information ?? scheme.primaryContainer,
        feedback?.onInformation ?? scheme.onPrimaryContainer,
      ),
      DialogTone.warning => (
        feedback?.warning ?? scheme.tertiaryContainer,
        feedback?.onWarning ?? scheme.onTertiaryContainer,
      ),
      DialogTone.success => (
        feedback?.success ?? scheme.secondaryContainer,
        feedback?.onSuccess ?? scheme.onSecondaryContainer,
      ),
      DialogTone.error => (scheme.errorContainer, scheme.onErrorContainer),
    };
    return Center(
      child: CircleAvatar(
        radius: 24,
        backgroundColor: fill,
        foregroundColor: ink,
        child: icon,
      ),
    );
  }
}
