import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  bool loading = false;
  ReportSummary? summary;
  final question = TextEditingController();
  final List<({bool mine, String text})> chat = [];

  @override
  void dispose() {
    question.dispose();
    super.dispose();
  }

  Future<void> upload() async {
    final api = context.read<AppState>().api;
    setState(() => loading = true);
    // TODO: use image_picker to choose a photo / PDF, then pass its path.
    final result = await api.analyseReport('blood_test.pdf');
    if (!mounted) return;
    setState(() {
      summary = result;
      loading = false;
    });
  }

  Future<void> ask() async {
    final text = question.text.trim();
    if (text.isEmpty) return;
    final api = context.read<AppState>().api;
    setState(() {
      chat.add((mine: true, text: text));
      question.clear();
    });
    final reply = await api.askChatbot(text);
    if (!mounted) return;
    setState(() => chat.add((mine: false, text: reply)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('records'))),
      body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ElevatedButton.icon(
          onPressed: loading ? null : upload,
          icon: const Icon(Icons.upload_file_rounded),
          label: Text(s.t('upload_report')),
        ),
        const SizedBox(height: 16),
        if (loading) const Center(child: CircularProgressIndicator()),
        if (summary != null) ...[
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(summary!.fileName,
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Text(s.t('summary'),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(summary!.plainSummary,
                    style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            color: AppColors.warnSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.t('abnormal'),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                for (final a in summary!.abnormal)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $a'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(s.t('ask'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final m in chat)
            Align(
              alignment:
                  m.mine ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(maxWidth: 300),
                decoration: BoxDecoration(
                  color: m.mine ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDCE5E5)),
                ),
                child: Text(m.text,
                    style: TextStyle(
                        color: m.mine ? Colors.white : AppColors.ink)),
              ),
            ),
          Row(children: [
            Expanded(
              child: TextField(
                controller: question,
                onSubmitted: (_) => ask(),
                decoration: const InputDecoration(hintText: '...'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: ask,
              icon: const Icon(Icons.send_rounded),
              tooltip: s.t('send'),
            ),
          ]),
        ],
      ],
    ));
  }
}
