import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../mqtt/mqtt5_types.dart';

/// Editable name–value rows (MQTT 5 user properties). Rows with an empty
/// name are left out of [onChanged].
class UserPropertiesEditor extends StatefulWidget {
  const UserPropertiesEditor({super.key, required this.initial, required this.onChanged, this.keyPrefix = 'prop'});

  final List<UserProperty> initial;
  final ValueChanged<List<UserProperty>> onChanged;

  /// Prefix for the fields' keys (`<prefix>Name0`, `<prefix>Value0`, …).
  final String keyPrefix;

  @override
  State<UserPropertiesEditor> createState() => _UserPropertiesEditorState();
}

class _Row {
  _Row(String name, String value)
      : name = TextEditingController(text: name),
        value = TextEditingController(text: value);

  final TextEditingController name;
  final TextEditingController value;

  void dispose() {
    name.dispose();
    value.dispose();
  }
}

class _UserPropertiesEditorState extends State<UserPropertiesEditor> {
  late final List<_Row> _rows = [for (final p in widget.initial) _Row(p.name, p.value)];

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _emit() => widget.onChanged([
        for (final r in _rows)
          if (r.name.text.trim().isNotEmpty) UserProperty(r.name.text.trim(), r.value.text),
      ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.userProperties, style: theme.textTheme.labelLarge),
        for (var i = 0; i < _rows.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: Key('${widget.keyPrefix}Name$i'),
                    controller: _rows[i].name,
                    decoration: InputDecoration(isDense: true, labelText: l10n.propertyName),
                    onChanged: (_) => _emit(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: Key('${widget.keyPrefix}Value$i'),
                    controller: _rows[i].value,
                    decoration: InputDecoration(isDense: true, labelText: l10n.propertyValue),
                    onChanged: (_) => _emit(),
                  ),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () {
                    setState(() => _rows.removeAt(i).dispose());
                    _emit();
                  },
                ),
              ],
            ),
          ),
        TextButton.icon(
          key: Key('${widget.keyPrefix}Add'),
          onPressed: () => setState(() => _rows.add(_Row('', ''))),
          icon: const Icon(Icons.add),
          label: Text(l10n.addUserProperty),
        ),
      ],
    );
  }
}

/// Parses an optional whole number: empty → null, junk → -1 (so range
/// validation reports it).
int? parseOptionalInt(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  return int.tryParse(t) ?? -1;
}
