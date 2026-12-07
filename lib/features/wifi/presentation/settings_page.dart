import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/preferences.dart';
import 'wifi_widgets.dart';

class WifiSettingsPage extends StatefulWidget {
  const WifiSettingsPage({super.key});

  @override
  State<WifiSettingsPage> createState() => _WifiSettingsPageState();
}

class _WifiSettingsPageState extends State<WifiSettingsPage> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _apply(Future<bool> Function() action) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final success = await action();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final preferences = context.watch<AppPreferences>();
    return WifiPage(
      title: s.settings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            title: s.theme,
            subtitle: s.appearanceHelp,
            icon: Icons.palette_outlined,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (mode, label, icon) in [
                  (ThemeMode.system, s.system, Icons.brightness_auto_outlined),
                  (ThemeMode.light, s.light, Icons.light_mode_outlined),
                  (ThemeMode.dark, s.dark, Icons.dark_mode_outlined),
                ])
                  _OptionChip(
                    label: label,
                    icon: icon,
                    selected: preferences.theme == mode,
                    onSelected: _saving
                        ? null
                        : () => _apply(() => preferences.setTheme(mode)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: s.language,
            subtitle: s.languageHelp,
            icon: Icons.translate_rounded,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (language, label) in [
                  ('en', s.english),
                  ('tr', s.turkish),
                ])
                  _OptionChip(
                    label: label,
                    icon: Icons.language_rounded,
                    selected: preferences.language == language,
                    onSelected: _saving
                        ? null
                        : () => _apply(() => preferences.setLanguage(language)),
                  ),
              ],
            ),
          ),
          if (_saving) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          if (_failed) ...[
            const SizedBox(height: 16),
            StatusBanner(message: s.preferencesError, tone: BannerTone.danger),
          ],
        ],
      ),
    );
  }
}

/// A selectable pill with a leading icon, used for the preference options.
class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      avatar: Icon(
        selected ? Icons.check_rounded : icon,
        color: selected ? colors.onPrimary : colors.onSurfaceVariant,
      ),
      label: Text(label),
      selected: selected,
      onSelected: onSelected == null
          ? null
          : (value) {
              if (value) onSelected!();
            },
    );
  }
}
