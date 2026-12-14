import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Press and hold for 3 seconds to send an SOS (prevents accidental alerts).
class SosPage extends StatefulWidget {
  const SosPage({super.key});

  @override
  State<SosPage> createState() => _SosPageState();
}

class _SosPageState extends State<SosPage> with SingleTickerProviderStateMixin {
  late final AnimationController c;

  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..addStatusListener((st) {
        if (st == AnimationStatus.completed) {
          context.read<AppState>().triggerSos();
        }
      });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('emergency_sos'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: s.sosActive
                ? Column(children: [
                    const Icon(Icons.check_circle_rounded,
                        size: 110, color: AppColors.ok),
                    const SizedBox(height: 12),
                    Text(s.t('sos_sent'),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(s.t('sos_sent_detail'), textAlign: TextAlign.center),
                    Text('GPS: ${s.lat}, ${s.lng}'),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      onPressed: () {
                        s.cancelSos();
                        c.reset();
                      },
                      child: Text(s.t('cancel_sos')),
                    ),
                  ])
                : GestureDetector(
                    onTapDown: (_) => c.forward(),
                    onTapUp: (_) => c.reverse(),
                    onTapCancel: () => c.reverse(),
                    child: AnimatedBuilder(
                      animation: c,
                      builder: (_, __) => SizedBox(
                        width: 250,
                        height: 250,
                        child: Stack(alignment: Alignment.center, children: [
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CircularProgressIndicator(
                              value: c.value,
                              strokeWidth: 10,
                              color: AppColors.sos,
                              backgroundColor: AppColors.sosSoft,
                            ),
                          ),
                          Container(
                            width: 206,
                            height: 206,
                            decoration: const BoxDecoration(
                                color: AppColors.sos, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('SOS',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 54,
                                        fontWeight: FontWeight.w900)),
                                Text(s.t('press_help'),
                                    style: const TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          if (!s.sosActive)
            Text(s.t('sos_hold_3'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          Panel(
            child: Column(children: [
              for (final k in ['chk_team', 'chk_family', 'chk_location'])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.ok, size: 22),
                    const SizedBox(width: 12),
                    Text(s.t(k)),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          Panel(
            color: AppColors.sosSoft,
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('helpline_title'),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(s.helpline,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(s.t('available_247'),
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.call_rounded, color: AppColors.sos, size: 32),
            ]),
          ),
        ],
      ),
    );
  }
}
