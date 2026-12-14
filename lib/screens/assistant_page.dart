import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final List<({bool mine, String text})> chat = [];
  bool thinking = false;

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _down() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) {
          scroll.animateTo(scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut);
        }
      });

  Future<void> _send() async {
    final text = input.text.trim();
    if (text.isEmpty || thinking) return;
    final api = context.read<AppState>().api;
    setState(() {
      chat.add((mine: true, text: text));
      input.clear();
      thinking = true;
    });
    _down();
    final reply = await api.askChatbot(text);
    if (!mounted) return;
    setState(() {
      chat.add((mine: false, text: reply));
      thinking = false;
    });
    _down();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    Widget bubble(bool mine, String text) => Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(maxWidth: 300),
            decoration: BoxDecoration(
              color: mine ? AppColors.primarySoft : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Text(text),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('assistant'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'ml', label: Text('മലയാളം')),
            ],
            selected: {s.lang},
            onSelectionChanged: (v) => s.setLang(v.first),
          ),
        ),
        Expanded(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            children: [
              bubble(false, '${s.t('hello')} ${s.firstName}, ${s.t('assistant_q')}'),
              for (final m in chat) bubble(m.mine, m.text),
              if (thinking)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                // TODO: speech_to_text
                onPressed: () {},
                icon: const Icon(Icons.mic_rounded),
                label: Text(s.t('speak')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                // TODO: flutter_tts to read the last answer aloud
                onPressed: () {},
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(s.t('listen')),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: input,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(hintText: s.t('type_question')),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _send,
              icon: const Icon(Icons.send_rounded),
              tooltip: s.t('send'),
            ),
          ]),
        ),
      ]),
    );
  }
}
