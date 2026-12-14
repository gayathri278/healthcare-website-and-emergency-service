import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    List<Appointment> where(bool Function(String) test) =>
        (s.appointments.where((a) => test(a.status)).toList()
          ..sort((a, b) => a.date.compareTo(b.date)));

    final tabs = [
      where((st) => st == 'Confirmed' || st == 'Pending'),
      where((st) => st == 'Completed'),
      where((st) => st == 'Cancelled'),
    ];

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.t('appointments')),
          bottom: TabBar(tabs: [
            Tab(text: s.t('upcoming')),
            Tab(text: s.t('completed')),
            Tab(text: s.t('cancelled')),
          ]),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => const _BookSheet(),
              ),
              icon: const Icon(Icons.add),
              label: Text(s.t('book_appt')),
            ),
          ),
          Expanded(
            child: TabBarView(children: [
              for (final list in tabs)
                list.isEmpty
                    ? Center(child: Text(s.t('no_appts')))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          for (final a in list)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _ApptRow(a, s),
                            ),
                        ],
                      ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ApptRow extends StatelessWidget {
  final Appointment a;
  final AppState s;
  const _ApptRow(this.a, this.s);

  @override
  Widget build(BuildContext context) => Panel(
        child: Row(children: [
          SizedBox(
            width: 48,
            child: Column(children: [
              Text('${a.date.day}'.padLeft(2, '0'),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              Text(monthShort(a.date.month),
                  style: const TextStyle(color: Colors.black54)),
            ]),
          ),
          const SizedBox(width: 12),
          Container(width: 1, height: 44, color: AppColors.line),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(a.subtitle, style: const TextStyle(fontSize: 12)),
                Text(a.time.format(context),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          statusPill(a.status, label: s.t(a.status.toLowerCase())),
        ]),
      );
}

class _BookSheet extends StatefulWidget {
  const _BookSheet();

  @override
  State<_BookSheet> createState() => _BookSheetState();
}

class _BookSheetState extends State<_BookSheet> {
  static const types = [
    'Doctor Visit',
    'Home Visit',
    'Video Consultation',
    'Follow Up',
  ];
  static const doctors = [
    ('Dr. Arjun Nair', 'Palliative Care Specialist'),
    ('Dr. Rahul Menon', 'Palliative Care Physician'),
    ('Dr. Anjali Nair', 'General Medicine'),
    ('Nurse Neena', 'Staff Nurse'),
  ];
  String type = types.first;
  int docIndex = 0;
  DateTime date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay time = const TimeOfDay(hour: 10, minute: 0);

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
            Text(s.t('book_appt'),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: type,
              decoration: InputDecoration(labelText: s.t('type')),
              items: [
                for (final t in types)
                  DropdownMenuItem(value: t, child: Text(t))
              ],
              onChanged: (v) => setState(() => type = v ?? type),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: docIndex,
              isExpanded: true,
              decoration: InputDecoration(labelText: s.t('doctor')),
              items: [
                for (var i = 0; i < doctors.length; i++)
                  DropdownMenuItem(
                      value: i,
                      child: Text('${doctors[i].$1} (${doctors[i].$2})',
                          overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => docIndex = v ?? docIndex),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final p = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (p != null) setState(() => date = p);
              },
              icon: const Icon(Icons.calendar_month),
              label: Text(
                  '${s.t('date')}: ${date.day} ${monthShort(date.month)} ${date.year}'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final p =
                    await showTimePicker(context: context, initialTime: time);
                if (p != null) setState(() => time = p);
              },
              icon: const Icon(Icons.schedule),
              label: Text('${s.t('time')}: ${time.format(context)}'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final d = doctors[docIndex];
                final isDoctorVisit = type == 'Doctor Visit';
                s.book(Appointment(
                  title: isDoctorVisit ? d.$1 : type,
                  subtitle: isDoctorVisit ? d.$2 : d.$1,
                  date: date,
                  time: time,
                ));
                Navigator.pop(context);
              },
              child: Text(s.t('book_appt')),
            ),
          ],
        ),
      ),
    );
  }
}
