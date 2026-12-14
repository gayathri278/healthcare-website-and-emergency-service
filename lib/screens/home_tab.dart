import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'appointments_page.dart';
import 'assistant_page.dart';
import 'care_team_page.dart';
import 'delivery_page.dart';
import 'donation_page.dart';
import 'medicines_tab.dart';
import 'reports_tab.dart';
import 'sos_page.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'good_morning'
        : hour < 17
            ? 'good_afternoon'
            : 'good_evening';

    final tiles = <Widget>[
      _Tile(Icons.calendar_month_rounded, s.t('appointments'),
          s.t('t_appt_sub'), AppColors.primary,
          () => _open(context, const AppointmentsPage())),
      _Tile(Icons.medication_rounded, s.t('my_medicines'), s.t('t_med_sub'),
          AppColors.primary, () => _open(context, const MedicinesTab())),
      _Tile(Icons.sos_rounded, s.t('emergency_sos'), s.t('t_sos_sub'),
          AppColors.sos, () => _open(context, const SosPage())),
      _Tile(Icons.chat_rounded, s.t('chat_team'), s.t('t_chat_sub'),
          AppColors.primary, () => _open(context, const CareTeamPage())),
      _Tile(Icons.volunteer_activism_rounded, s.t('donate'),
          s.t('t_donate_sub'), AppColors.primary,
          () => _open(context, const DonationPage())),
      _Tile(Icons.description_rounded, s.t('records'), s.t('t_records_sub'),
          AppColors.primary, () => _open(context, const ReportsTab())),
      _Tile(Icons.local_shipping_rounded, s.t('delivery'),
          s.t('t_delivery_sub'), AppColors.primary,
          () => _open(context, const DeliveryPage())),
      _Tile(Icons.smart_toy_rounded, s.t('assistant'), s.t('t_assistant_sub'),
          const Color(0xFF6A4FC4), () => _open(context, const AssistantPage())),
      _Tile(Icons.call_rounded, s.t('helpline'), s.t('t_help_sub'),
          AppColors.primary, () => _helpDialog(context, s)),
    ];

    final upcoming = s.appointments
        .where((a) => a.status == 'Confirmed' || a.status == 'Pending')
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Row(children: [
          const Icon(Icons.menu_rounded),
          const Spacer(),
          const Icon(Icons.notifications_none_rounded),
          const SizedBox(width: 12),
          Avatar(s.patientName, radius: 18),
        ]),
        const SizedBox(height: 14),
        Text(s.t(greeting), style: Theme.of(context).textTheme.titleMedium),
        Text(s.patientName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.primary, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(s.t('care_for_you')),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.82,
          children: tiles,
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: Text(s.t('upcoming_appt'),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () => _open(context, const AppointmentsPage()),
            child: Text(s.t('view_all')),
          ),
        ]),
        if (upcoming.isNotEmpty) _ApptCard(upcoming.first, s),
        const SizedBox(height: 16),
        Panel(
          color: AppColors.primarySoft,
          child: Column(children: [
            Row(children: [
              const Icon(Icons.call_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text('${s.t('helpline')} (Care Centre)',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              Text(s.helpline,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Text('${s.t('language')}: '),
              const SizedBox(width: 8),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ml', label: Text('മലയാളം')),
                ],
                selected: {s.lang},
                onSelectionChanged: (v) => s.setLang(v.first),
              ),
            ]),
          ]),
        ),
      ],
    );
  }

  void _helpDialog(BuildContext context, AppState s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.t('helpline_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.helpline,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800)),
            Text(s.t('available_247')),
            const SizedBox(height: 8),
            // TODO: use url_launcher: launchUrl(Uri.parse('tel:${s.helpline}'))
            Text(s.t('calling'), style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK')),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final Color color;
  final VoidCallback onTap;
  const _Tile(this.icon, this.title, this.sub, this.color, this.onTap);

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(sub,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: Colors.black54)),
            ],
          ),
        ),
      );
}

class _ApptCard extends StatelessWidget {
  final Appointment a;
  final AppState s;
  const _ApptCard(this.a, this.s);

  @override
  Widget build(BuildContext context) => Panel(
        child: Row(children: [
          Avatar(a.title, radius: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(a.subtitle, style: const TextStyle(fontSize: 12)),
                Text(
                    '${a.date.day} ${monthShort(a.date.month)}, ${a.time.format(context)}',
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          statusPill(a.status, label: s.t(a.status.toLowerCase())),
        ]),
      );
}
