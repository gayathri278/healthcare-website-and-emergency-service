import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'prescription_page.dart';

class MedicinesTab extends StatelessWidget {
  const MedicinesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final meds = [...s.meds]..sort((a, b) => a.minutes.compareTo(b.minutes));
    return Scaffold(
      appBar: AppBar(title: Text(s.t('medicines'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showAddMedicineChooser(context, singleSheet: const _AddMedicineSheet()),
        icon: const Icon(Icons.add),
        label: Text(s.t('add_medicine')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          for (final m in meds)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(m.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      Text(m.time.format(context),
                          style: Theme.of(context).textTheme.titleMedium),
                    ]),
                    const SizedBox(height: 4),
                    Text([m.dosage, if (m.note.isNotEmpty) m.note].join(' · ')),
                    const SizedBox(height: 10),
                    Row(children: [
                      m.isLow
                          ? Pill('${s.t('low_stock')}: ${m.stock}',
                              bg: AppColors.warnSoft, fg: AppColors.warn)
                          : Pill('${s.t('stock')}: ${m.stock}',
                              bg: AppColors.primarySoft,
                              fg: AppColors.primary),
                    ]),
                    const SizedBox(height: 12),
                    m.takenToday
                        ? OutlinedButton.icon(
                            onPressed: () => s.toggleTaken(m),
                            icon: const Icon(Icons.check_circle_rounded),
                            label: Text(s.t('taken')),
                          )
                        : ElevatedButton(
                            onPressed: () => s.toggleTaken(m),
                            child: Text(s.t('take')),
                          ),
                  ],
                ),
              ),
            ),
          if (s.prescriptions.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('Prescriptions',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final rx in s.prescriptions)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  child: Row(children: [
                    rx.image != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(rx.image!,
                                width: 48, height: 48, fit: BoxFit.cover),
                          )
                        : const Icon(Icons.description_rounded,
                            color: AppColors.primary, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rx.doctor.isEmpty ? 'Prescription' : rx.doctor,
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(
                              '${rx.date.day} ${monthShort(rx.date.month)} ${rx.date.year} · ${rx.items.length} medicine(s)',
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _AddMedicineSheet extends StatefulWidget {
  const _AddMedicineSheet();

  @override
  State<_AddMedicineSheet> createState() => _AddMedicineSheetState();
}

class _AddMedicineSheetState extends State<_AddMedicineSheet> {
  final name = TextEditingController();
  final dosage = TextEditingController();
  final stock = TextEditingController(text: '30');
  TimeOfDay time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    name.dispose();
    dosage.dispose();
    stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.t('add_medicine'),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            TextField(
                controller: name,
                decoration: InputDecoration(labelText: s.t('name'))),
            const SizedBox(height: 12),
            TextField(
                controller: dosage,
                decoration: InputDecoration(labelText: s.t('dosage'))),
            const SizedBox(height: 12),
            TextField(
              controller: stock,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: s.t('stock')),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final picked =
                    await showTimePicker(context: context, initialTime: time);
                if (picked != null) setState(() => time = picked);
              },
              icon: const Icon(Icons.schedule),
              label: Text('${s.t('time')}: ${time.format(context)}'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                s.addMedicine(Medicine(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name.text.trim(),
                  dosage: dosage.text.trim(),
                  time: time,
                  stock: int.tryParse(stock.text) ?? 0,
                ));
                // TODO: schedule a local notification for [time].
                Navigator.pop(context);
              },
              child: Text(s.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}
