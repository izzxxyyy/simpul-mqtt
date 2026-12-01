import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Form laid out as in the mockup: a header with the title and a close
/// button, a scrolling body, and a footer with Cancel and the main action.
///
/// On wide screens it is a centered card of [maxWidth]; on phones it fills
/// the screen. Use [FormCard.dialog] inside `showDialog`.
class FormCard extends StatelessWidget {
  const FormCard({
    super.key,
    required this.title,
    required this.closeTooltip,
    required this.onClose,
    required this.children,
    this.actions = const [],
    this.footer,
    this.maxWidth = 720,
    this.dialog = false,
  });

  /// Same layout for use inside `showDialog`.
  const FormCard.dialog({
    super.key,
    required this.title,
    required this.closeTooltip,
    required this.onClose,
    required this.children,
    this.actions = const [],
    this.footer,
    this.maxWidth = 480,
  }) : dialog = true;

  final String title;
  final String closeTooltip;
  final VoidCallback onClose;
  final List<Widget> children;

  /// Footer buttons, right-aligned (Cancel first, main action last).
  final List<Widget> actions;

  /// Shown at the left of the footer (e.g. the app version).
  final Widget? footer;
  final double maxWidth;
  final bool dialog;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= maxWidth + 48;

    final content = Theme(
      // Inputs on the white card are white with a stronger border, as drawn.
      data: theme.copyWith(
        textTheme: theme.textTheme.copyWith(
          bodyLarge: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
          titleMedium: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
        ),
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          hintStyle: TextStyle(fontSize: 14, color: c.muted),
          fillColor: c.panel,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: c.fieldBorder),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: c.fieldBorder),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: dialog || wide ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 14, 14, 14),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text),
                  ),
                ),
                IconButton(
                  tooltip: closeTooltip,
                  icon: Icon(Icons.close, size: 20, color: c.text),
                  onPressed: onClose,
                ),
              ],
            ),
          ),
          Flexible(
            fit: dialog || wide ? FlexFit.loose : FlexFit.tight,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 20), children[i]],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: c.footer,
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (footer != null) Expanded(child: footer!),
                for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(width: 10), actions[i]],
              ],
            ),
          ),
        ],
      ),
    );

    if (dialog) {
      return Dialog(
        backgroundColor: c.panel,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: content,
        ),
      );
    }
    if (!wide) {
      return Scaffold(
        backgroundColor: c.panel,
        body: SafeArea(child: content),
      );
    }
    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Material(
              color: c.panel,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: c.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// 40-px buttons for the form footer.
class FormButtons {
  static Widget cancel({required String label, required VoidCallback onPressed}) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      textStyle: const TextStyle(fontFamily: AppTheme.sans, fontWeight: FontWeight.w600, fontSize: 14),
    ),
    child: Text(label),
  );

  static Widget primary({Key? key, required String label, required VoidCallback? onPressed}) => FilledButton(
    key: key,
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      textStyle: const TextStyle(fontFamily: AppTheme.sans, fontWeight: FontWeight.w600, fontSize: 14),
    ),
    child: Text(label),
  );
}

/// Small label above a field ("Host *"), with an optional hint below it.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child, this.hint});

  final String label;
  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.text),
        ),
        const SizedBox(height: 6),
        child,
        if (hint != null) ...[const SizedBox(height: 6), Text(hint!, style: TextStyle(fontSize: 12, color: c.muted))],
      ],
    );
  }
}

/// Uppercase section title ("GENERAL").
class FormLegend extends StatelessWidget {
  const FormLegend(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.72, color: c.muted),
    );
  }
}

/// A titled group of fields; [boxed] draws it as a bordered fieldset.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.title, required this.children, this.boxed = false, this.trailing});

  final String title;
  final List<Widget> children;
  final bool boxed;

  /// Shown at the right of the title row.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: FormLegend(title)),
            ?trailing,
          ],
        ),
        for (final w in children) ...[const SizedBox(height: 14), w],
      ],
    );
    if (!boxed) return body;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line),
      ),
      child: body,
    );
  }
}

/// Checkbox with its label, both tappable.
class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.label, required this.value, required this.onChanged, this.checkboxKey});

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Key? checkboxKey;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final enabled = onChanged != null;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: enabled ? () => onChanged!(!value) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 18,
              child: Checkbox(
                key: checkboxKey,
                value: value,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                onChanged: enabled ? (v) => onChanged!(v ?? false) : null,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label, style: TextStyle(fontSize: 13, color: enabled ? c.text : c.muted)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Items side by side with equal width on wide forms, stacked when narrow.
class FormRow extends StatelessWidget {
  const FormRow({super.key, required this.children, this.flex, this.breakpoint = 480});

  final List<Widget> children;

  /// Relative widths; equal when omitted.
  final List<int>? flex;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 14), children[i]],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(flex: flex?[i] ?? 1, child: children[i]),
            ],
          ],
        );
      },
    );
  }
}

/// Dashed-outline button for picking a file; shows a check and a clear
/// button once a file is set.
class FilePickButton extends StatelessWidget {
  const FilePickButton({
    super.key,
    required this.label,
    required this.isSet,
    required this.onPick,
    required this.onClear,
    required this.clearTooltip,
    this.enabled = true,
  });

  final String label;
  final bool isSet;
  final VoidCallback onPick;
  final VoidCallback onClear;
  final String clearTooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final color = enabled ? c.text : c.muted;
    return CustomPaint(
      foregroundPainter: isSet ? null : _DashedBorder(color: c.dashed),
      child: Material(
        color: isSet ? c.accentSoft : c.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: isSet ? BorderSide(color: c.accent) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPick : null,
          child: SizedBox(
            height: 40,
            child: Row(
              children: [
                const SizedBox(width: 12),
                if (isSet) ...[Icon(Icons.check_circle, size: 16, color: c.accent), const SizedBox(width: 6)],
                Expanded(
                  child: Text(
                    isSet ? label : '$label…',
                    textAlign: isSet ? TextAlign.start : TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color),
                  ),
                ),
                if (isSet)
                  IconButton(
                    tooltip: clearTooltip,
                    iconSize: 16,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.close, color: c.muted),
                    onPressed: enabled ? onClear : null,
                  )
                else
                  const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)).deflate(0.5));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// Collapsible bordered box ("LAST WILL · OFF").
class CollapsibleBox extends StatelessWidget {
  const CollapsibleBox({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Icon(expanded ? Icons.expand_more : Icons.chevron_right, size: 18, color: c.muted),
                  const SizedBox(width: 6),
                  Expanded(child: FormLegend(title)),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 14), children[i]],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
