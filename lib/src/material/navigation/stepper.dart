import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart' as m;

/// Material stepper with a flush leading edge and themed step markers.
class Stepper extends m.Stepper {
  const Stepper({
    super.key,
    required super.steps,
    super.controller,
    super.physics,
    super.type,
    super.currentStep,
    super.onStepTapped,
    super.onStepContinue,
    super.onStepCancel,
    super.controlsBuilder,
    super.elevation,
    super.margin,
    super.connectorColor,
    super.connectorThickness = 1,
    super.stepIconBuilder,
    super.stepIconHeight = 28,
    super.stepIconWidth = 28,
    super.stepIconMargin = m.EdgeInsets.zero,
    super.clipBehavior,
    super.headerPadding,
    super.contentPadding,
  });
  @override
  m.State<m.Stepper> createState() => _SoftStepperState();
}

class _SoftStepperState extends m.State<Stepper> {
  @override
  m.Widget build(m.BuildContext context) {
    final theme = m.Theme.of(context);
    final colors = theme.colorScheme;
    final vertical = widget.type == m.StepperType.vertical;
    m.Step themedStep(int i, m.Step step) {
      final active =
          step.isActive ||
          i == widget.currentStep ||
          step.state == m.StepState.complete;
      return m.Step(
        title: step.title,
        subtitle: step.subtitle,
        content: step.content,
        state: step.state,
        label: step.label,
        isActive: step.isActive,
        stepStyle: m.StepStyle(
          color: active ? colors.primary : theme.scaffoldBackgroundColor,
          border: active ? null : m.Border.all(color: colors.outlineVariant),
          indexStyle: theme.textTheme.labelLarge?.copyWith(
            color: active ? colors.onPrimary : colors.onSurfaceVariant,
          ),
        ).merge(step.stepStyle),
      );
    }

    final stepper = m.Stepper(
      controller: widget.controller,
      physics: widget.physics,
      type: widget.type,
      currentStep: widget.currentStep,
      onStepTapped: widget.onStepTapped,
      onStepContinue: widget.onStepContinue,
      onStepCancel: widget.onStepCancel,
      elevation: widget.elevation,
      margin: widget.margin,
      connectorThickness: widget.connectorThickness,
      stepIconHeight: widget.stepIconHeight,
      stepIconWidth: widget.stepIconWidth,
      stepIconMargin: widget.stepIconMargin,
      clipBehavior: widget.clipBehavior,
      headerPadding: widget.headerPadding,
      steps: [
        for (final (i, step) in widget.steps.indexed) themedStep(i, step),
      ],
      connectorColor:
          widget.connectorColor ??
          m.WidgetStatePropertyAll(
            colors.outlineVariant.withValues(alpha: .65),
          ),
      stepIconBuilder:
          widget.stepIconBuilder ??
          (_, state) => state == m.StepState.complete
              ? m.Icon(m.Icons.check_rounded, size: 18, color: colors.onPrimary)
              : null,
      contentPadding:
          widget.contentPadding ??
          (vertical
              ? const m.EdgeInsetsDirectional.fromSTEB(64, 0, 16, 8)
              : null),
      controlsBuilder:
          widget.controlsBuilder ??
          (_, details) {
            final labels = m.MaterialLocalizations.of(context);
            return m.Padding(
              padding: const m.EdgeInsets.only(top: 8),
              child: m.Align(
                alignment: m.AlignmentDirectional.centerEnd,
                child: m.Wrap(
                  spacing: 12,
                  crossAxisAlignment: m.WrapCrossAlignment.center,
                  children: [
                    m.TextButton(
                      onPressed: details.onStepCancel,
                      child: m.Text(labels.cancelButtonLabel),
                    ),
                    m.FilledButton(
                      onPressed: details.onStepContinue,
                      child: m.Text(labels.continueButtonLabel),
                    ),
                  ],
                ),
              ),
            );
          },
    );
    if (!vertical || widget.headerPadding != null || widget.margin != null) {
      return stepper;
    }
    return m.LayoutBuilder(
      builder: (_, constraints) {
        if (!constraints.hasBoundedWidth) return stepper;
        final width = constraints.maxWidth + 24;
        return m.ClipRect(
          child: m.OverflowBox(
            fit: OverflowBoxFit.deferToChild,
            alignment: m.AlignmentDirectional.centerEnd,
            minWidth: width,
            maxWidth: width,
            child: stepper,
          ),
        );
      },
    );
  }
}
