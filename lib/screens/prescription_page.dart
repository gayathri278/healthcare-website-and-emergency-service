import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/prescription_parser.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Bottom sheet: how do you want to add a prescription?
void showAddMedicineChooser(BuildContext context, {required Widget singleSheet}) {
  showModalBottomSheet(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Add medicines',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.document_scanner_rounded,
                color: AppColors.primary, size: 30),
            title: const Text('Scan or upload prescription',
                style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('We read the photo, you confirm'),
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PrescriptionScanPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit_note_rounded,
                color: AppColors.primary, size: 30),
            title: const Text('Enter prescription manually',
                style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Type in each medicine'),
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => PrescriptionReviewPage(
                          items: [RxItem()], doctor: '', date: null)));
            },
          ),
          ListTile(
            leading: const Icon(Icons.medication_rounded,
                color: AppColors.primary, size: 30),
            title: const Text('Add a single medicine',
                style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Quick add without a prescription'),
            onTap: () {
              Navigator.pop(sheetContext);
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => singleSheet,
              );
            },
          ),
        ]),
      ),
    ),
  );
}

// ============================ Scan / upload ============================

class PrescriptionScanPage extends StatefulWidget {
  const PrescriptionScanPage({super.key});

  @override
  State<PrescriptionScanPage> createState() => _PrescriptionScanPageState();
}

class _PrescriptionScanPageState extends State<PrescriptionScanPage> {
  final _picker = ImagePicker();
  Uint8List? bytes;
  bool busy = false;
  String? error;

  Future<void> _pick(ImageSource source) async {
    try {
      final f = await _picker.pickImage(
          source: source, imageQuality: 85, maxWidth: 2000);
      if (f == null) return;
      final data = await f.readAsBytes();
      if (!mounted) return;
      setState(() {
        bytes = data;
        busy = true;
        error = null;
      });
      final api = context.read<AppState>().api;
      final raw = await api.readPrescription(data);
      final parsed = PrescriptionParser.parse(raw);
      if (!mounted) return;
      if (parsed.items.isEmpty) {
        setState(() {
          busy = false;
          error = 'We could not find any medicines in this photo. '
              'Try a clearer photo, or enter the prescription manually.';
        });
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PrescriptionReviewPage(
            items: parsed.items,
            doctor: parsed.doctor,
            date: parsed.date,
            image: data,
            rawText: raw,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = 'Something went wrong while reading the photo. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan prescription')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (bytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(bytes!, height: 260, fit: BoxFit.cover),
            )
          else
            Panel(
              color: AppColors.primarySoft,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('For a good result',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  SizedBox(height: 6),
                  Text('• Place the prescription on a flat surface'),
                  Text('• Use good light, avoid shadows'),
                  Text('• Keep all the text inside the photo'),
                  Text('• Printed prescriptions read best. Handwriting may '
                      'need corrections.'),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (busy)
            const Panel(
              child: Row(children: [
                SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5)),
                SizedBox(width: 14),
                Expanded(child: Text('Reading your prescription...')),
              ]),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                color: AppColors.sosSoft,
                child: Text(error!, style: const TextStyle(color: AppColors.sos)),
              ),
            ),
          ElevatedButton.icon(
            onPressed: busy ? null : () => _pick(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_rounded),
            label: const Text('Take a photo'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: busy ? null : () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_rounded),
            label: const Text('Choose from gallery'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: busy
                ? null
                : () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PrescriptionReviewPage(
                            items: [RxItem()], doctor: '', date: null))),
            child: const Text('Enter manually instead'),
          ),
        ],
      ),
    );
  }
}

// ============================ Review / edit ============================

class PrescriptionReviewPage extends StatefulWidget {
  final List<RxItem> items;
  final String doctor;
  final DateTime? date;
  final Uint8List? image;
  final String? rawText;
  const PrescriptionReviewPage({
    super.key,
    required this.items,
    required this.doctor,
    required this.date,
    this.image,
    this.rawText,
  });

  @override
  State<PrescriptionReviewPage> createState() => _PrescriptionReviewPageState();
}

class _PrescriptionReviewPageState extends State<PrescriptionReviewPage> {
  final _form = GlobalKey<FormState>();
  late final List<RxItem> items = List.of(widget.items);
  late String doctor = widget.doctor;
  late DateTime date = widget.date ?? DateTime.now();

  bool get fromOcr => widget.image != null;

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (items.isEmpty) return;
    final s = context.read<AppState>();
    s.savePrescription(Prescription(
      doctor: doctor.trim(),
      date: date,
      items: items,
      image: widget.image,
    ));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${items.length} medicine(s) added to your schedule')));
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final flagged = items.where((i) => i.needsReview).length;
    return Scaffold(
      appBar: AppBar(
          title: Text(fromOcr ? 'Check prescription' : 'Enter prescription')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (fromOcr) ...[
              Panel(
                color: flagged > 0 ? AppColors.warnSoft : AppColors.okSoft,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(widget.image!,
                        width: 56, height: 56, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      flagged > 0
                          ? 'We read ${items.length} medicine(s). $flagged need '
                              'your attention. Please check every line before '
                              'saving, as a wrong dose can be harmful.'
                          : 'We read ${items.length} medicine(s). Please check '
                              'every line before saving, as a wrong dose can be '
                              'harmful.',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ]),
              ),
              if (widget.rawText != null)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Text we read from the photo',
                      style: TextStyle(fontSize: 13.5)),
                  children: [
                    Panel(
                        child: Text(widget.rawText!,
                            style: const TextStyle(
                                fontSize: 12.5, fontFamily: 'monospace'))),
                  ],
                ),
              const SizedBox(height: 8),
            ],
            TextFormField(
              initialValue: doctor,
              onChanged: (v) => doctor = v,
              decoration: const InputDecoration(labelText: "Doctor's name"),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final p = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (p != null) setState(() => date = p);
              },
              icon: const Icon(Icons.calendar_month),
              label: Text(
                  'Prescription date: ${date.day} ${monthShort(date.month)} ${date.year}'),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < items.length; i++) _itemCard(i),
            OutlinedButton.icon(
              onPressed: () => setState(() => items.add(RxItem())),
              icon: const Icon(Icons.add),
              label: const Text('Add another medicine'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Save to my medicines'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Reminders will be created from this prescription. Always follow '
              'your doctor\'s instructions.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(int i) {
    final it = items[i];
    return Padding(
      key: ObjectKey(it),
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        color: it.needsReview ? AppColors.warnSoft : Colors.white,
        child: Column(children: [
          Row(children: [
            Text('Medicine ${i + 1}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            if (it.needsReview)
              const Pill('Please check', bg: Colors.white, fg: AppColors.warn),
            const Spacer(),
            if (items.length > 1)
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => setState(() => items.removeAt(i)),
              ),
          ]),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: it.name,
            validator: _req,
            onChanged: (v) => setState(() => it.name = v),
            decoration: const InputDecoration(labelText: 'Medicine name *'),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextFormField(
                initialValue: it.dose,
                onChanged: (v) => setState(() => it.dose = v),
                decoration: const InputDecoration(
                    labelText: 'Strength / dose', hintText: '650 mg'),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 110,
              child: TextFormField(
                initialValue: it.days == 0 ? '' : '${it.days}',
                keyboardType: TextInputType.number,
                onChanged: (v) => it.days = int.tryParse(v) ?? 0,
                decoration: const InputDecoration(labelText: 'Days'),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: it.frequency.isEmpty ? null : it.frequency,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'How often? *'),
            validator: (v) => v == null ? 'Required' : null,
            items: [
              for (final f in kFrequencies)
                DropdownMenuItem(value: f, child: Text(f))
            ],
            onChanged: (v) => setState(() => it.frequency = v ?? ''),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: it.food,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Food timing'),
            items: [
              for (final f in kFoodTimings)
                DropdownMenuItem(value: f, child: Text(f))
            ],
            onChanged: (v) => setState(() => it.food = v ?? 'Any time'),
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: it.quantity?.toString() ?? '',
            keyboardType: TextInputType.number,
            onChanged: (v) => it.quantity = int.tryParse(v),
            decoration: const InputDecoration(
                labelText: 'Tablets / units supplied (optional)'),
          ),
        ]),
      ),
    );
  }
}
