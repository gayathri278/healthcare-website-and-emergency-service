import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'settings_page.dart';

/// Palliative Care Centre (care team) dashboard.
/// Wide screens (laptop / browser) get a navy sidebar, phones get a drawer.
class CareCentreShell extends StatefulWidget {
  const CareCentreShell({super.key});

  @override
  State<CareCentreShell> createState() => _CareCentreShellState();
}

class _CareCentreShellState extends State<CareCentreShell> {
  int index = 0;

  static const _items = <(String, IconData)>[
    ('Dashboard', Icons.dashboard_rounded),
    ('Patients', Icons.people_alt_rounded),
    ('Appointments', Icons.calendar_month_rounded),
    ('SOS Alerts', Icons.notification_important_rounded),
    ('Care Team', Icons.groups_rounded),
    ('Medicine Alerts', Icons.medication_rounded),
    ('Settings', Icons.settings_rounded),
  ];

  void _go(int i) => setState(() => index = i);

  Widget _page() {
    switch (index) {
      case 0:
        return _Dashboard(onGo: _go);
      case 1:
        return const _PatientsPage();
      case 2:
        return const _AppointmentsPage();
      case 3:
        return const _SosPage();
      case 4:
        return const _TeamPage();
      case 5:
        return const _MedAlertsPage();
      default:
        return const _SettingsPage();
    }
  }

  Widget _sidebar(AppState s, {bool inDrawer = false}) => Container(
        color: AppColors.navy,
        width: inDrawer ? null : 230,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Row(children: [
                  Icon(Icons.spa_rounded, color: Colors.white, size: 30),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('Palliative\nCare Centre',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.2)),
                  ),
                ]),
              ),
              for (var i = 0; i < _items.length; i++)
                InkWell(
                  onTap: () {
                    _go(i);
                    if (inDrawer) Navigator.pop(context);
                  },
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: i == index
                          ? AppColors.navySelected
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(children: [
                      Icon(_items[i].$2, color: Colors.white, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_items[i].$1,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                      if (i == 3 && s.newSosCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                              color: AppColors.sos,
                              borderRadius: BorderRadius.circular(10)),
                          child: Text('${s.newSosCount}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ),
                    ]),
                  ),
                ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextButton.icon(
                  onPressed: s.logout,
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  label: const Text('Log out',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final wide = MediaQuery.of(context).size.width >= 900;
    return Scaffold(
      drawer: wide
          ? null
          : Drawer(
              backgroundColor: AppColors.navy,
              child: _sidebar(s, inDrawer: true),
            ),
      appBar: AppBar(
        centerTitle: false,
        title: Text(_items[index].$1),
        actions: [
          IconButton(
            onPressed: () => _go(3),
            icon: Badge(
              label: Text('${s.newSosCount}'),
              isLabelVisible: s.newSosCount > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          if (wide) ...[
            const SizedBox(width: 8),
            const Text('Dr. Arjun Nair  (Admin)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            const Avatar('Arjun Nair', radius: 16),
            const SizedBox(width: 16),
          ],
        ],
      ),
      body: wide
          ? Row(children: [_sidebar(s), Expanded(child: _page())])
          : _page(),
    );
  }
}

// ======================== Dashboard ========================

class _Dashboard extends StatelessWidget {
  final void Function(int) onGo;
  const _Dashboard({required this.onGo});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 720;

      Widget stat(String label, String value, String foot, IconData icon,
          Color color, Color soft, int go) {
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onGo(go),
          child: Panel(
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5)),
                    Text(value,
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w800)),
                    Text(foot,
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.primary)),
                  ],
                ),
              ),
              CircleAvatar(
                backgroundColor: soft,
                child: Icon(icon, color: color),
              ),
            ]),
          ),
        );
      }

      final stats = [
        stat('Total Patients', '${s.totalPatients}', '+12 this month',
            Icons.people_alt_rounded, AppColors.primary,
            AppColors.primarySoft, 1),
        stat("Today's Appointments", '${s.todayAppointments.length}',
            'View all', Icons.calendar_month_rounded, AppColors.primary,
            AppColors.primarySoft, 2),
        stat('SOS Alerts', '${s.newSosCount}', 'View all',
            Icons.notification_important_rounded, AppColors.sos,
            AppColors.sosSoft, 3),
        stat('Medicine Alerts', '${s.medAlerts.length}', 'View all',
            Icons.medication_rounded, AppColors.warn, AppColors.warnSoft, 5),
      ];

      final sosPanel = Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head('Recent SOS Alerts', () => onGo(3)),
          for (final a in s.sosAlerts.take(3))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Avatar(a.patientName),
              title: Text('${a.patientName} (${a.patientCode})',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${a.issue} · ${a.place}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(a.time.format(context),
                      style: const TextStyle(fontSize: 11)),
                  if (a.isNew) statusPill('New'),
                ],
              ),
              onTap: () => showSosSheet(context, a),
            ),
        ]),
      );

      final apptPanel = Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head("Today's Appointments", () => onGo(2)),
          for (final a in s.todayAppointments)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Text(a.time,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              title: Text(a.patient),
              subtitle: Text('${a.doctor} · ${a.type}'),
            ),
        ]),
      );

      final condPanel = Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Patients by Condition',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(children: [
            SizedBox(
              width: 130,
              height: 130,
              child: Stack(alignment: Alignment.center, children: [
                CustomPaint(
                  size: const Size(130, 130),
                  painter: _DonutPainter(
                    [for (final c in s.conditions) c.$2],
                    [for (final c in s.conditions) c.$3],
                  ),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${s.totalPatients}',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                  const Text('Total', style: TextStyle(fontSize: 11)),
                ]),
              ]),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(children: [
                for (final c in s.conditions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [
                      Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: c.$3, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(c.$1,
                              style: const TextStyle(fontSize: 12.5))),
                      Text('${c.$2.round()}%',
                          style: const TextStyle(fontSize: 12.5)),
                    ]),
                  ),
              ]),
            ),
          ]),
        ]),
      );

      final mapPanel = Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Patients Map View',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(
            height: 130,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12)),
            // TODO: replace with google_maps_flutter + patient markers
            child: const Icon(Icons.map_rounded,
                size: 48, color: AppColors.primary),
          ),
        ]),
      );

      final stockPanel = Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _head('Medicine Low Stock Alerts', () => onGo(5)),
          for (final m in s.medAlerts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(m.medicine,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(m.patient),
              trailing: statusPill(m.status),
            ),
        ]),
      );

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: wide ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: wide ? 2.1 : 1.45,
            children: stats,
          ),
          const SizedBox(height: 12),
          split(wide, [sosPanel, apptPanel]),
          split(wide, [condPanel, mapPanel, stockPanel]),
        ],
      );
    });
  }

  Widget _head(String title, VoidCallback onAll) => Row(children: [
        Expanded(
          child: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        TextButton(onPressed: onAll, child: const Text('View All')),
      ]);
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  _DonutPainter(this.values, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    final total = values.fold<double>(0, (a, b) => a + b);
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        sweep - 0.03,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..color = colors[i],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ======================== Patients ========================

class _PatientsPage extends StatefulWidget {
  const _PatientsPage();

  @override
  State<_PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<_PatientsPage> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.patients
        .where((p) =>
            p.name.toLowerCase().contains(q.toLowerCase()) ||
            p.code.toLowerCase().contains(q.toLowerCase()))
        .toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          onChanged: (v) => setState(() => q = v),
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search), hintText: 'Search patients'),
        ),
        const SizedBox(height: 12),
        for (final p in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _patientSheet(context, p),
              child: Panel(
                child: Row(children: [
                  Avatar(p.name, radius: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${p.name} (${p.code})',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${p.age} yrs, ${p.gender} · ${p.place}',
                            style: const TextStyle(fontSize: 12)),
                        Text(p.condition,
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  statusPill('Active'),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

void _patientSheet(BuildContext context, PatientRecord p) {
  Widget kv(String k, String v) => SizedBox(
        width: 160,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(k, style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
          ],
        ),
      );
  void note(String m) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Avatar(p.name, radius: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${p.name} (${p.code})',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    Text('${p.age} Years, ${p.gender}'),
                    Text('${p.place} · ${p.phone}',
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              statusPill('Active'),
            ]),
            const SizedBox(height: 16),
            Wrap(spacing: 12, children: [
              kv('Primary Condition', p.condition),
              kv('Care Type', p.careType),
              kv('Assigned Doctor', p.doctor),
              kv('Nurse', p.nurse),
              kv('Last Visit', p.lastVisit),
              kv('Next Appointment', p.nextVisit),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                    onPressed: () => note('Messaging will use your backend'),
                    child: const Text('Message Patient')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                    onPressed: () => note('Full profile screen: add later'),
                    child: const Text('View Full Profile')),
              ),
            ]),
          ],
        ),
      ),
    ),
  );
}

// ======================== Appointments ========================

class _AppointmentsPage extends StatelessWidget {
  const _AppointmentsPage();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text("Today's Appointments",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        for (final a in s.todayAppointments)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              child: Row(children: [
                SizedBox(
                  width: 78,
                  child: Text(a.time,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.patient,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(a.doctor, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                Pill(a.type, bg: AppColors.primarySoft, fg: AppColors.primary),
              ]),
            ),
          ),
      ],
    );
  }
}

// ======================== SOS alerts ========================

class _SosPage extends StatelessWidget {
  const _SosPage();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final a in s.sosAlerts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => showSosSheet(context, a),
              child: Panel(
                color: a.isNew ? AppColors.sosSoft : Colors.white,
                child: Row(children: [
                  Avatar(a.patientName, radius: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${a.patientName} (${a.patientCode})',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text(a.issue,
                            style: const TextStyle(
                                color: AppColors.sos,
                                fontWeight: FontWeight.w600)),
                        Text('${a.place} · ${a.time.format(context)}',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  statusPill(a.isNew ? 'New' : 'Handled'),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

void showSosSheet(BuildContext context, SosAlert a) {
  final s = context.read<AppState>();
  Widget row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          SizedBox(
              width: 110,
              child: Text(k, style: const TextStyle(color: Colors.black54))),
          Expanded(
              child: Text(v,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
  void act(String action) {
    s.handleSos(a, action);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(action)));
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('SOS Alert Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Panel(
              color: AppColors.sosSoft,
              child: Row(children: [
                const Icon(Icons.warning_rounded, color: AppColors.sos),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(a.issue,
                        style: const TextStyle(fontWeight: FontWeight.w800))),
                if (a.isNew) statusPill('New'),
              ]),
            ),
            const SizedBox(height: 8),
            row('Patient', '${a.patientName} (${a.patientCode})'),
            row('Time', a.time.format(context)),
            row('Location', '${a.place} (Live)'),
            if (a.painScore > 0) row('Pain Score', '${a.painScore}/10'),
            row('Action Taken', a.action),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ElevatedButton(
                    onPressed: () => act('Patient contacted'),
                    child: const Text('Contact Patient')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                    onPressed: () => act('Family notified'),
                    child: const Text('Notify Family')),
              ),
            ]),
          ],
        ),
      ),
    ),
  );
}

// ======================== Care team ========================

class _TeamPage extends StatelessWidget {
  const _TeamPage();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: () => _addMember(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Member'),
          ),
        ),
        const SizedBox(height: 10),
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
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(m.role, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chat_bubble_outline_rounded,
                    color: AppColors.primary),
                const SizedBox(width: 14),
                const Icon(Icons.call_outlined, color: AppColors.primary),
              ]),
            ),
          ),
      ],
    );
  }

  void _addMember(BuildContext context) {
    final s = context.read<AppState>();
    final name = TextEditingController();
    final role = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Member'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 10),
          TextField(
              controller: role,
              decoration: const InputDecoration(labelText: 'Role')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (name.text.trim().isNotEmpty) {
                s.addCareMember(
                    CareMember(name.text.trim(), role.text.trim()));
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

// ======================== Medicine alerts ========================

class _MedAlertsPage extends StatelessWidget {
  const _MedAlertsPage();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final m in s.medAlerts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              child: Row(children: [
                Icon(Icons.inventory_2_rounded,
                    color: m.status == 'Low Stock'
                        ? AppColors.warn
                        : AppColors.sos),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.medicine,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(m.patient, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                statusPill(m.status),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Reorder requested: ${m.medicine}'))),
                  child: const Text('Reorder'),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}

// ======================== Settings ========================

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: const [SettingsBody()],
      );
}
