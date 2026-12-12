import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Map<String, String> _topics = {
    'courses': 'Cours',
    'exams': 'Examens',
    'tasks': 'Devoirs',
    'events': 'Événements',
  };

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Thème'),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('Clair')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Sombre')),
              ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          const Text('Préférences de notification'),
          for (final topic in _topics.entries)
            SwitchListTile(
              title: Text(topic.value),
              value: settings.enabled(topic.key),
              onChanged: (v) => settings.setEnabled(topic.key, v),
            ),
        ],
      ),
    );
  }
}
