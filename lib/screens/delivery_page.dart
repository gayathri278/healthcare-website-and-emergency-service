import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class DeliveryPage extends StatelessWidget {
  const DeliveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final m = s.lowStock.isNotEmpty ? s.lowStock.first : s.meds.first;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('delivery'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.medication_liquid_rounded,
                        color: AppColors.primary, size: 34),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800)),
                        Text('${m.stock} ${s.t('tablets')}'),
                        if (m.isLow)
                          Text(s.t('low_stock'),
                              style: const TextStyle(
                                  color: AppColors.warn,
                                  fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Text(
                    '${s.t('est_delivery')}: ${s.t('tomorrow')}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    s.orderMedicine(m);
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(s.t('order_done'))));
                  },
                  child: Text(s.t('order_now')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(s.t('recent_orders'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final o in s.orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                child: Row(children: [
                  const Icon(Icons.inventory_2_outlined,
                      color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                          o.status == 'Completed'
                              ? '${s.t('delivered_on')} ${o.date.day} ${monthShort(o.date.month)}'
                              : s.t('order_placed'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  statusPill(o.status,
                      label: o.status == 'Completed'
                          ? s.t('completed')
                          : s.t('pending')),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
