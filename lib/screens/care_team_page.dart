import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Patient's view of their care team: message or call each member.
class CareTeamPage extends StatelessWidget {
  const CareTeamPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    void note(String key) => ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.t(key))));
    return Scaffold(
      appBar: AppBar(title: Text(s.t('chat_team'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final m in s.careTeam)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                child: Row(children: [
                  Avatar(m.name, radius: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text(m.role, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  // TODO: open a chat screen / start a call (url_launcher)
                  IconButton(
                      onPressed: () => note('chat_soon'),
                      icon: const Icon(Icons.chat_bubble_outline_rounded,
                          color: AppColors.primary)),
                  IconButton(
                      onPressed: () => note('calling'),
                      icon: const Icon(Icons.call_outlined,
                          color: AppColors.primary)),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
