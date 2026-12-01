import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_info.dart';
import '../../app/theme.dart';
import '../../core/widgets/form_parts.dart';
import '../../core/widgets/panel_parts.dart';
import '../../l10n/app_localizations.dart';
import 'app_settings.dart';
import 'settings_controller.dart';

/// Settings as in the mockup: one card of rows (label and hint on the left,
/// control on the right), then About.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final settings = ref.watch(settingsControllerProvider).value ?? const AppSettings();
    final controller = ref.read(settingsControllerProvider.notifier);

    // The time-format options show what a timestamp will look like.
    final sample = DateTime(2026, 11, 30, 10, 42, 1, 120);
    String timeSample(TimeFormat f) =>
        DateFormat(f == TimeFormat.time ? 'HH:mm:ss.SSS' : 'yyyy-MM-dd HH:mm:ss').format(sample);

    return FormCard(
      title: l10n.settings,
      closeTooltip: l10n.close,
      onClose: () => context.pop(),
      maxWidth: 560,
      footer: Text('${AppInfo.name} v${AppInfo.version}', style: TextStyle(fontSize: 12.5, color: c.muted)),
      children: [
        _Rows(
          children: [
            _StackedRow(
              title: l10n.theme,
              child: PillSegments<ThemeMode>(
                key: const Key('themeSelector'),
                values: const [ThemeMode.light, ThemeMode.dark, ThemeMode.system],
                labels: [l10n.themeLight, l10n.themeDark, l10n.themeSystem],
                selected: settings.themeMode,
                expand: true,
                height: 34,
                fontSize: 13,
                onChanged: (m) => controller.change((s) => s.copyWith(themeMode: m)),
              ),
            ),
            _SettingRow(
              title: l10n.language,
              hint: l10n.languageHint,
              control: _BoxedDropdown<AppLanguage>(
                key: const Key('languageSelector'),
                value: settings.language,
                items: {
                  AppLanguage.system: l10n.languageSystem,
                  AppLanguage.en: l10n.languageEnglish,
                  AppLanguage.id: l10n.languageIndonesian,
                },
                onChanged: (v) => controller.change((s) => s.copyWith(language: v)),
              ),
            ),
            _HistoryLimitRow(
              value: settings.historyLimit,
              onSaved: (v) => controller.change((s) => s.copyWith(historyLimit: v)),
            ),
            _SettingRow(
              title: l10n.timeFormat,
              control: _BoxedDropdown<TimeFormat>(
                key: const Key('timeFormatSelector'),
                value: settings.timeFormat,
                mono: true,
                items: {for (final f in TimeFormat.values) f: timeSample(f)},
                onChanged: (v) => controller.change((s) => s.copyWith(timeFormat: v)),
              ),
            ),
            _SettingRow(
              title: l10n.autoConnect,
              hint: l10n.autoConnectHint,
              onTap: () => controller.change((s) => s.copyWith(autoConnect: !settings.autoConnect)),
              control: Switch(
                key: const Key('autoConnectSwitch'),
                value: settings.autoConnect,
                onChanged: (v) => controller.change((s) => s.copyWith(autoConnect: v)),
              ),
            ),
          ],
        ),
        const _AboutSection(),
      ],
    );
  }
}

/// Rows separated by hairlines.
class _Rows extends StatelessWidget {
  const _Rows({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: i == children.length - 1
                ? null
                : BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.raised)),
                  ),
            child: children[i],
          ),
      ],
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles({required this.title, this.hint, this.hintIsError = false});

  final String title;
  final String? hint;
  final bool hintIsError;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.text),
        ),
        if (hint != null) ...[
          const SizedBox(height: 3),
          Text(hint!, style: TextStyle(fontSize: 12.5, color: hintIsError ? c.danger : c.muted)),
        ],
      ],
    );
  }
}

/// Title (and hint) on the left, the control on the right.
class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.title, required this.control, this.hint, this.hintIsError = false, this.onTap});

  final String title;
  final String? hint;
  final bool hintIsError;
  final Widget control;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Expanded(
          child: _Titles(title: title, hint: hint, hintIsError: hintIsError),
        ),
        const SizedBox(width: 16),
        control,
      ],
    );
    return onTap == null ? row : InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8), child: row);
  }
}

/// Title above a full-width control.
class _StackedRow extends StatelessWidget {
  const _StackedRow({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Titles(title: title),
      const SizedBox(height: 10),
      child,
    ],
  );
}

/// 38-px bordered select, as drawn in the mockup.
class _BoxedDropdown<T> extends StatelessWidget {
  const _BoxedDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.mono = false,
  });

  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      height: 38,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.fieldBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          // Styled like the popup menus: rounded, raised fill, soft shadow.
          dropdownColor: menuFill(context),
          borderRadius: menuRadius,
          elevation: 8,
          menuMaxHeight: 360,
          value: value,
          isDense: true,
          focusColor: Colors.transparent,
          style: TextStyle(fontFamily: mono ? AppTheme.mono : AppTheme.sans, fontSize: mono ? 13 : 14, color: c.text),
          items: [for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: (v) => v == null ? null : onChanged(v),
        ),
      ),
    );
  }
}

/// Number field that saves only valid limits (on submit or focus loss).
class _HistoryLimitRow extends StatefulWidget {
  const _HistoryLimitRow({required this.value, required this.onSaved});

  final int value;
  final ValueChanged<int> onSaved;

  @override
  State<_HistoryLimitRow> createState() => _HistoryLimitRowState();
}

class _HistoryLimitRowState extends State<_HistoryLimitRow> {
  late final TextEditingController _text = TextEditingController(text: widget.value.toString());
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
  void didUpdateWidget(_HistoryLimitRow oldWidget) {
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
    return _SettingRow(
      title: l10n.historyLimit,
      hint: _invalid ? l10n.historyLimitInvalid : l10n.historyLimitHint,
      hintIsError: _invalid,
      control: SizedBox(
        width: 110,
        child: TextField(
          key: const Key('historyLimitField'),
          controller: _text,
          focusNode: _focus,
          textAlign: TextAlign.end,
          style: const TextStyle(fontFamily: AppTheme.mono, fontSize: 14),
          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: (_) => _submit(),
        ),
      ),
    );
  }
}

/// App icon, name, version, description, links and copyright (in the
/// spirit of MQTTX's About page).
class _AboutSection extends StatelessWidget {
  const _AboutSection();

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).linkOpenFailed;
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) messenger.showSnackBar(SnackBar(content: Text('$failed $url'), showCloseIcon: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);

    Widget link({required Key key, required IconData icon, required String label, required VoidCallback onTap}) =>
        OutlinedButton.icon(
          key: key,
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            side: BorderSide(color: c.fieldBorder),
          ),
          icon: Icon(icon, size: 16),
          label: Text(label),
        );

    return FormSection(
      title: l10n.about,
      boxed: true,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset('assets/icon/icon.png', width: 52, height: 52, filterQuality: FilterQuality.medium),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppInfo.name,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.versionLabel(AppInfo.version),
                    key: const Key('aboutVersion'),
                    style: TextStyle(fontFamily: AppTheme.mono, fontSize: 12.5, color: c.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.appDescription, style: TextStyle(fontSize: 13, color: c.muted)),
                ],
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            link(
              key: const Key('aboutReleaseNotes'),
              icon: Icons.new_releases_outlined,
              label: l10n.releaseNotes,
              onTap: () => _open(context, AppInfo.releasesUrl),
            ),
            link(
              key: const Key('aboutGithub'),
              icon: Icons.code,
              label: l10n.sourceCode,
              onTap: () => _open(context, AppInfo.repositoryUrl),
            ),
            link(
              key: const Key('aboutIssues'),
              icon: Icons.bug_report_outlined,
              label: l10n.reportIssue,
              onTap: () => _open(context, AppInfo.issuesUrl),
            ),
            link(
              key: const Key('aboutLicenses'),
              icon: Icons.gavel_outlined,
              label: l10n.openSourceLicenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: AppInfo.name,
                applicationVersion: AppInfo.version,
                applicationLegalese: l10n.copyrightLine(AppInfo.copyrightYear, AppInfo.author, AppInfo.license),
              ),
            ),
          ],
        ),
        Text(
          '${l10n.copyrightLine(AppInfo.copyrightYear, AppInfo.author, AppInfo.license)}\n'
          '${l10n.madeBy(AppInfo.author)} · ${AppInfo.repositoryUrl.replaceFirst('https://', '')}',
          style: TextStyle(fontSize: 12, height: 1.5, color: c.muted),
        ),
      ],
    );
  }
}
