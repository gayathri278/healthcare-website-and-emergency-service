import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Language, text size and voice settings. Used inside Profile (patient)
/// and Settings (care centre).
class SettingsBody extends StatelessWidget {
  const SettingsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Column(children: [
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.t('language'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'ml', label: Text('മലയാളം')),
              ],
              selected: {s.lang},
              onSelectionChanged: (v) => s.setLang(v.first),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.t('text_size'),
                style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: s.textScale,
              min: 0.9,
              max: 1.5,
              divisions: 6,
              label: '${(s.textScale * 100).round()}%',
              onChanged: s.setTextScale,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Panel(
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.t('voice'),
              style: Theme.of(context).textTheme.titleMedium),
          // TODO: connect to speech_to_text / flutter_tts.
          value: s.voiceAssist,
          onChanged: s.setVoice,
        ),
      ),
    ]);
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [SettingsBody()],
      ),
    );
  }
}
