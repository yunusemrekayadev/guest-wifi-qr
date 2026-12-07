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
    final heading = Theme.of(context).textTheme.titleLarge;
    final preferences = context.watch<AppPreferences>();
    return WifiPage(
      title: s.settings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.theme, style: heading),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (mode, label) in [
                (ThemeMode.system, s.system),
                (ThemeMode.light, s.light),
                (ThemeMode.dark, s.dark),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: preferences.theme == mode,
                  onSelected: _saving
                      ? null
                      : (selected) {
                          if (selected) {
                            _apply(() => preferences.setTheme(mode));
                          }
                        },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(s.language, style: heading),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (language, label) in [
                ('en', s.english),
                ('tr', s.turkish),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: preferences.language == language,
                  onSelected: _saving
                      ? null
                      : (selected) {
                          if (selected) {
                            _apply(() => preferences.setLanguage(language));
                          }
                        },
                ),
            ],
          ),
          if (_saving) const LinearProgressIndicator(),
          if (_failed)
            Semantics(liveRegion: true, child: Text(s.preferencesError)),
        ],
      ),
    );
  }
}
