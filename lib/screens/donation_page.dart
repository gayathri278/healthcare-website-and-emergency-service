import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class DonationPage extends StatefulWidget {
  const DonationPage({super.key});

  @override
  State<DonationPage> createState() => _DonationPageState();
}

class _DonationPageState extends State<DonationPage> {
  String type = 'Medicine';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final isMed = type == 'Medicine';
    Widget info(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Panel(
            child: Row(children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
            ]),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('donate'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'Medicine', label: Text(s.t('medicine'))),
              ButtonSegment(value: 'Equipment', label: Text(s.t('equipment'))),
            ],
            selected: {type},
            onSelectionChanged: (v) => setState(() => type = v.first),
          ),
          const SizedBox(height: 16),
          Text(s.t('donate_unused'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          info(Icons.verified_outlined, s.t(isMed ? 'd1_med' : 'd1_eq')),
          info(Icons.home_outlined, s.t('d2')),
          info(Icons.volunteer_activism_outlined, s.t('d3')),
          const SizedBox(height: 4),
          ElevatedButton(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => _PickupSheet(type: type),
            ),
            child: Text(s.t('schedule_pickup')),
          ),
          const SizedBox(height: 20),
          Text(s.t('donation_history'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final d in s.donations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                child: Row(children: [
                  Icon(
                      d.type == 'Medicine'
                          ? Icons.medication_rounded
                          : Icons.accessible_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.item,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${d.type} · ${s.t('quantity')}: ${d.qty}',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  statusPill(d.status),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _PickupSheet extends StatefulWidget {
  final String type;
  const _PickupSheet({required this.type});

  @override
  State<_PickupSheet> createState() => _PickupSheetState();
}

class _PickupSheetState extends State<_PickupSheet> {
  final item = TextEditingController();
  final qty = TextEditingController(text: '1');

  @override
  void dispose() {
    item.dispose();
    qty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.t('schedule_pickup'),
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          TextField(
              controller: item,
              decoration: InputDecoration(labelText: s.t('item'))),
          const SizedBox(height: 12),
          TextField(
            controller: qty,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: s.t('quantity')),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (item.text.trim().isEmpty) return;
              s.donate(Donation(
                  item: item.text.trim(),
                  type: widget.type,
                  qty: int.tryParse(qty.text) ?? 1));
              Navigator.pop(context);
            },
            child: Text(s.t('save')),
          ),
        ],
      ),
    );
  }
}
