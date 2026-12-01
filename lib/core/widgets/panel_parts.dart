import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// "CONNECTIONS"-style panel title with optional actions on the right.
class PanelHeader extends StatelessWidget {
  const PanelHeader({super.key, required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.72, color: c.muted),
            ),
          ),
          for (final a in actions) ...[const SizedBox(width: 6), a],
        ],
      ),
    );
  }
}

/// Small square icon button with a tinted accent background (the mockup's
/// "+" buttons).
class SoftIconButton extends StatelessWidget {
  const SoftIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? c.accentSoft : c.raised,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: onPressed,
          child: SizedBox.square(dimension: 28, child: Icon(icon, size: 16, color: enabled ? c.accent : c.muted)),
        ),
      ),
    );
  }
}

/// 34×34 bordered icon button used in the header.
class BoxIconButton extends StatelessWidget {
  const BoxIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(dimension: 34, child: Icon(icon, size: 17, color: c.text)),
        ),
      ),
    );
  }
}

/// Selectable list card: tinted background and accent border when selected.
class SelectableCard extends StatelessWidget {
  const SelectableCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(12, 10, 4, 10),
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? c.accentSoft : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: selected ? c.accent : Colors.transparent),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Small rounded label ("Received", "QoS 1", "Retained").
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(color: c.raised, borderRadius: BorderRadius.circular(5)),
      child: Text(text, style: TextStyle(fontSize: 11, color: c.muted)),
    );
  }
}

/// Pill-shaped count ("12").
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(color: c.raised, borderRadius: BorderRadius.circular(999)),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.text),
      ),
    );
  }
}

/// Rounded-square colour swatch for subscriptions.
class Swatch extends StatelessWidget {
  const Swatch(this.color, {super.key, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
  );
}

/// Segmented control drawn as pills on a raised track.
class PillSegments<T> extends StatelessWidget {
  const PillSegments({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.height = 28,
    this.expand = false,
    this.fontSize = 12.5,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Height of each pill.
  final double height;

  /// Stretch to the full width, pills sharing it equally.
  final bool expand;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.raised, borderRadius: BorderRadius.circular(9)),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (var i = 0; i < values.length; i++)
            if (expand) Expanded(child: _pill(context, i)) else _pill(context, i),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, int i) {
    final c = AppColors.of(context);
    final on = values[i] == selected;
    return Padding(
      padding: EdgeInsets.only(left: i == 0 ? 0 : 2),
      child: Material(
        color: on ? c.panel : Colors.transparent,
        elevation: on && expand ? 0.5 : 0,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          key: ValueKey<T>(values[i]),
          borderRadius: BorderRadius.circular(7),
          onTap: () => onChanged(values[i]),
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: on ? c.text : c.muted),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon and label for a popup menu item; [danger] colours it red.
class MenuRow extends StatelessWidget {
  const MenuRow({super.key, required this.icon, required this.label, this.danger = false, this.enabled = true});

  final IconData icon;
  final String label;
  final bool danger;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final color = !enabled ? c.muted : (danger ? c.danger : c.text);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: !enabled ? c.muted : (danger ? c.danger : c.muted)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: color)),
        ),
      ],
    );
  }
}

/// A compact popup menu item holding a [MenuRow].
PopupMenuItem<T> menuItem<T>({
  Key? key,
  required T value,
  required IconData icon,
  required String label,
  bool danger = false,
  bool enabled = true,
}) =>
    PopupMenuItem<T>(
      key: key,
      value: value,
      enabled: enabled,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: MenuRow(icon: icon, label: label, danger: danger, enabled: enabled),
    );

/// Fill for dropdown lists, matching the popup menus (raised in dark mode).
Color menuFill(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? AppColors.of(context).raised : AppColors.of(context).panel;

/// Rounded corners shared by popup menus and dropdown lists.
const menuRadius = BorderRadius.all(Radius.circular(12));
