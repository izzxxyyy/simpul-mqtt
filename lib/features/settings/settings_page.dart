import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'app_settings.dart';
import 'settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(settingsControllerProvider).value ?? const AppSettings();
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              ListTile(
                title: Text(l10n.theme),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SegmentedButton<ThemeMode>(
                    key: const Key('themeSelector'),
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode_outlined),
                        label: Text(l10n.themeLight),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode_outlined),
                        label: Text(l10n.themeDark),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: const Icon(Icons.settings_suggest_outlined),
                        label: Text(l10n.themeSystem),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (s) =>
                        controller.change((c) => c.copyWith(themeMode: s.first)),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.language),
                subtitle: Text(l10n.languageHint),
                trailing: DropdownButton<AppLanguage>(
                  key: const Key('languageSelector'),
                  value: settings.language,
                  onChanged: (v) => v == null
                      ? null
                      : controller.change((c) => c.copyWith(language: v)),
                  items: [
                    DropdownMenuItem(
                      value: AppLanguage.system,
                      child: Text(l10n.languageSystem),
                    ),
                    DropdownMenuItem(
                      value: AppLanguage.en,
                      child: Text(l10n.languageEnglish),
                    ),
                    DropdownMenuItem(
                      value: AppLanguage.id,
                      child: Text(l10n.languageIndonesian),
                    ),
                  ],
                ),
              ),
              const Divider(),
              _HistoryLimitTile(
                value: settings.historyLimit,
                onSaved: (v) =>
                    controller.change((c) => c.copyWith(historyLimit: v)),
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.timeFormat),
                trailing: DropdownButton<TimeFormat>(
                  value: settings.timeFormat,
                  onChanged: (v) => v == null
                      ? null
                      : controller.change((c) => c.copyWith(timeFormat: v)),
                  items: [
                    DropdownMenuItem(
                      value: TimeFormat.time,
                      child: Text(l10n.timeFormatTime),
                    ),
                    DropdownMenuItem(
                      value: TimeFormat.dateTime,
                      child: Text(l10n.timeFormatDateTime),
                    ),
                  ],
                ),
              ),
              const Divider(),
              SwitchListTile(
                title: Text(l10n.autoConnect),
                subtitle: Text(l10n.autoConnectHint),
                value: settings.autoConnect,
                onChanged: (v) =>
                    controller.change((c) => c.copyWith(autoConnect: v)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Number field that saves only valid limits (on submit or focus loss).
class _HistoryLimitTile extends StatefulWidget {
  const _HistoryLimitTile({required this.value, required this.onSaved});

  final int value;
  final ValueChanged<int> onSaved;

  @override
  State<_HistoryLimitTile> createState() => _HistoryLimitTileState();
}

class _HistoryLimitTileState extends State<_HistoryLimitTile> {
  late final TextEditingController _text =
      TextEditingController(text: widget.value.toString());
  final FocusNode _focus = FocusNode();
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _submit();
    });
  }

  @override
  void didUpdateWidget(_HistoryLimitTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focus.hasFocus) {
      _text.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_text.text.trim());
    final valid = parsed != null && AppSettings.isValidHistoryLimit(parsed);
    setState(() => _invalid = !valid);
    if (valid) widget.onSaved(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      title: Text(l10n.historyLimit),
      subtitle: Text(_invalid ? l10n.historyLimitInvalid : l10n.historyLimitHint,
          style: _invalid
              ? TextStyle(color: Theme.of(context).colorScheme.error)
              : null),
      trailing: SizedBox(
        width: 120,
        child: TextField(
          key: const Key('historyLimitField'),
          controller: _text,
          focusNode: _focus,
          textAlign: TextAlign.end,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: (_) => _submit(),
        ),
      ),
    );
  }
}
