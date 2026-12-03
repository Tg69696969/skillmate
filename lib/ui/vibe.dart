import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../widgets.dart';

const midnight = Color(0xff100d1b);
const lime = Color(0xffd0f982);
const lavender = Color(0xffb49aff);
const peach = Color(0xffffb89b);

class OrbitPainter extends CustomPainter {
  const OrbitPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint();
    canvas.drawCircle(Offset(s.width * .87, s.height * .08), s.height * .56,
        p..color = const Color(0xff8256ef));
    canvas.drawCircle(
        Offset(s.width * .95, s.height * .94), s.height * .58, p..color = lime);
    canvas.drawCircle(Offset(s.width * .60, s.height * .22), s.height * .13,
        p..color = peach);
    for (var i = 0; i < 3; i++) {
      final path = Path()
        ..moveTo(s.width * .53, s.height * (.50 + i * .055))
        ..cubicTo(s.width * .71, s.height * .27, s.width * .75, s.height * 1.15,
            s.width * 1.05, s.height * .48 + i * 9);
      canvas.drawPath(
          path,
          p
            ..color = Colors.white.withAlpha(150)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4);
      p.style = PaintingStyle.fill;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class OrbitHero extends StatelessWidget {
  final String title, eyebrow, subtitle;
  final double height;
  const OrbitHero(
      {super.key,
      required this.title,
      required this.eyebrow,
      required this.subtitle,
      this.height = 182});
  @override
  Widget build(BuildContext context) => ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
          height: height,
          color: midnight,
          child: Stack(fit: StackFit.expand, children: [
            const CustomPaint(painter: OrbitPainter()),
            Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(eyebrow,
                          style: const TextStyle(
                              color: lime,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4)),
                      const SizedBox(height: 12),
                      FractionallySizedBox(
                          widthFactor: .64,
                          alignment: Alignment.centerLeft,
                          child: Text(title,
                              style: context.tDisplay.copyWith(
                                  color: Colors.white,
                                  fontSize: 30,
                                  height: 1.02))),
                      const SizedBox(height: 12),
                      Text(subtitle,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11))
                    ]))
          ])));
}

class VibePage extends StatelessWidget {
  final String title, subtitle;
  final List<Widget> children;
  final bool back;
  final Widget? action;
  final Future<void> Function()? onRefresh;
  const VibePage(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.children,
      this.back = false,
      this.action,
      this.onRefresh});
  @override
  Widget build(BuildContext context) {
    final list = ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Row(children: [
            if (back)
              IconButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                  icon: const Icon(Icons.arrow_back_ios_new_rounded)),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title, style: context.tDisplay),
                  const SizedBox(height: 4),
                  Text(subtitle, style: context.tSmall)
                ])),
            if (action != null) action!
          ]),
          const SizedBox(height: 20),
          ...children
        ]);
    return Scaffold(
        body: SafeArea(
            bottom: false,
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: onRefresh == null
                        ? list
                        : RefreshIndicator(
                            onRefresh: onRefresh!, child: list)))));
  }
}

class VibeTile extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  const VibeTile(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      required this.onTap,
      this.color});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: context.pal.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: context.pal.border)),
              child: Row(children: [
                Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: color ?? context.pal.tint,
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(icon,
                        color: color == null ? context.accent : midnight)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title, style: context.tHeading),
                      Text(subtitle,
                          style: context.tSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis)
                    ])),
                Icon(Icons.arrow_forward_rounded,
                    color: context.accent, size: 19)
              ]))));
}

class VibeCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  const VibeCard({super.key, required this.child, this.color});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: color ?? context.pal.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: context.pal.border)),
      child: child);
}

class VibeMetric extends StatelessWidget {
  final String value, label;
  const VibeMetric(this.value, this.label, {super.key});
  @override
  Widget build(BuildContext context) => Expanded(
      child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: context.pal.tint, borderRadius: BorderRadius.circular(18)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: context.tTitle.copyWith(color: context.accent)),
            const SizedBox(height: 4),
            Text(label,
                style: context.tLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis)
          ])));
}

class VibePhoto extends StatelessWidget {
  final String? url;
  final double height;
  const VibePhoto({super.key, this.url, this.height = 170});
  @override
  Widget build(BuildContext context) {
    final u = Uri.tryParse(url ?? '');
    final fallback = Container(
        height: height,
        color: midnight,
        child: const Stack(fit: StackFit.expand, children: [
          CustomPaint(painter: OrbitPainter()),
          Center(
              child: Icon(Icons.image_outlined, color: Colors.white, size: 32))
        ]));
    return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: u == null || u.scheme != 'https' || u.host.isEmpty
            ? fallback
            : Image.network(u.toString(),
                height: height,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback));
  }
}

class VibeBento extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const VibeBento(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext c) => Expanded(
      child: Pressable(
          onTap: onTap,
          child: Container(
              height: 112,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(20)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: midnight, size: 23),
                    const Spacer(),
                    Text(title,
                        style: contextStyle(c, 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Color(0xff342d45), fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis)
                  ]))));
  TextStyle contextStyle(BuildContext c, double size) =>
      c.tHeading.copyWith(color: midnight, fontSize: size);
}

class MonthGrid extends StatelessWidget {
  final DateTime month;
  final Set<int> marked;
  final VoidCallback previous, next;
  const MonthGrid(
      {super.key,
      required this.month,
      required this.marked,
      required this.previous,
      required this.next});
  @override
  Widget build(BuildContext c) {
    final first = DateTime(month.year, month.month);
    final offset = first.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final today = DateTime.now();
    return VibeCard(
        child: Column(children: [
      Row(children: [
        IconButton(onPressed: previous, icon: const Icon(Icons.chevron_left)),
        Expanded(
            child: Text('${month.year} · ${month.month}-р сар',
                style: c.tHeading, textAlign: TextAlign.center)),
        IconButton(onPressed: next, icon: const Icon(Icons.chevron_right))
      ]),
      const SizedBox(height: 8),
      Row(children: [
        for (final d in ['Да', 'Мя', 'Лх', 'Пү', 'Ба', 'Бя', 'Ня'])
          Expanded(child: Center(child: Text(d, style: c.tSmall)))
      ]),
      const SizedBox(height: 8),
      for (var row = 0; row < (offset + days + 6) ~/ 7; row++)
        Row(children: [
          for (var col = 0; col < 7; col++)
            Expanded(child: Builder(builder: (c) {
              final d = row * 7 + col - offset + 1;
              if (d < 1 || d > days) return const SizedBox(height: 35);
              final active = today.year == month.year &&
                  today.month == month.month &&
                  today.day == d;
              return Container(
                  height: 35,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      color: active
                          ? lime
                          : marked.contains(d)
                              ? c.pal.tint
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(10)),
                  child: Center(
                      child: Text('$d',
                          style: c.tLabel.copyWith(
                              color: active
                                  ? midnight
                                  : marked.contains(d)
                                      ? c.accent
                                      : c.pal.text))));
            }))
        ])
    ]));
  }
}
