import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'settings_page.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = s.profile;

    Widget row(String k, String v) => v.trim().isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                  width: 120,
                  child: Text(k,
                      style: const TextStyle(color: Colors.black54))),
              Expanded(
                  child: Text(v,
                      style: const TextStyle(fontWeight: FontWeight.w600))),
            ]),
          );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('profile'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Panel(
            child: Row(children: [
              Avatar(s.patientName, radius: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.patientName,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    Text([
                      'ID: ${s.patientId}',
                      if (p?.age != null) '${p!.age} yrs',
                      if (p != null && p.district.isNotEmpty) p.district,
                    ].join(' · ')),
                  ],
                ),
              ),
              if (p != null && p.bloodGroup.isNotEmpty)
                Pill(p.bloodGroup, bg: AppColors.sosSoft, fg: AppColors.sos),
            ]),
          ),
          if (p != null) ...[
            const SizedBox(height: 12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('My details',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  row('Phone', p.phone),
                  row('Gender', p.gender),
                  row('Blood group', p.bloodGroup),
                  row('Address', p.address),
                  row('Emergency', [
                    p.emergencyName,
                    if (p.emergencyRelation.isNotEmpty)
                      '(${p.emergencyRelation})',
                    p.emergencyPhone,
                  ].where((e) => e.isNotEmpty).join(' ')),
                  row('Diagnosis',
                      [p.diagnosis, p.stage].where((e) => e.isNotEmpty).join(', ')),
                  row('Allergies', p.allergies),
                  row('Conditions', p.conditions.join(', ')),
                  row('Mobility', p.mobility),
                  row('Equipment', p.equipment.join(', ')),
                  row('Physician', p.physician),
                  row(
                      'Home location',
                      (p.homeLat == null || p.homeLng == null)
                          ? ''
                          : '${p.homeLat!.toStringAsFixed(5)}, ${p.homeLng!.toStringAsFixed(5)}'),
                  row('Documents',
                      p.documents.isEmpty ? '' : '${p.documents.length} uploaded'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          const SettingsBody(),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: s.logout, child: Text(s.t('logout'))),
        ],
      ),
    );
  }
}
