import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
String monthShort(int m) => _months[m - 1];

String initials(String name) => name
    .split(' ')
    .where((p) => p.isNotEmpty && !p.startsWith('Dr.'))
    .take(2)
    .map((p) => p[0])
    .join();

class Panel extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets padding;
  const Panel({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: child,
      );
}

class Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const Pill(this.text, {super.key, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyle(
                color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

/// Green / orange / red chip chosen from the status word.
Widget statusPill(String status, {String? label}) {
  final text = label ?? status;
  switch (status) {
    case 'Confirmed':
    case 'Completed':
    case 'Handled':
    case 'Active':
      return Pill(text, bg: AppColors.okSoft, fg: AppColors.ok);
    case 'Pending':
    case 'Low Stock':
    case 'Placed':
    case 'Listed':
      return Pill(text, bg: AppColors.warnSoft, fg: AppColors.warn);
    default: // New, Out of Stock, Cancelled
      return Pill(text, bg: AppColors.sosSoft, fg: AppColors.sos);
  }
}

class Avatar extends StatelessWidget {
  final String name;
  final double radius;
  const Avatar(this.name, {super.key, this.radius = 22});

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primarySoft,
        child: Text(initials(name),
            style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: radius * 0.7)),
      );
}

/// Side by side on wide screens, stacked on narrow ones.
Widget split(bool wide, List<Widget> kids) {
  if (!wide) {
    return Column(children: [
      for (final k in kids) Padding(padding: const EdgeInsets.only(bottom: 12), child: k)
    ]);
  }
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < kids.length; i++) ...[
          Expanded(child: kids[i]),
          if (i < kids.length - 1) const SizedBox(width: 12),
        ]
      ],
    ),
  );
}
