import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models.dart';
import 'swipe.dart'
    show vibeBg, vibePanel, vibeLime, vibeViolet, vibePink, vibeMuted;

/// Invoke only after the backend reports an accepted exchange.
Future<bool?> showMatchReveal(BuildContext context, RequestItem request) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: vibeBg,
    builder: (context) => _MatchReveal(request: request),
  );
}

class _MatchReveal extends StatelessWidget {
  final RequestItem request;
  const _MatchReveal({required this.request});
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    return SafeArea(
        child: SingleChildScrollView(
            child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
            height: 170,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: reduced ? 1.0 : 0.0, end: 1.0),
              duration:
                  reduced ? Duration.zero : const Duration(milliseconds: 850),
              curve: Curves.easeOutCubic,
              builder: (_, v, child) =>
                  Stack(alignment: Alignment.center, children: [
                Positioned.fill(child: CustomPaint(painter: _Confetti(v))),
                Transform.scale(scale: .78 + .22 * v, child: child),
              ]),
              child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: vibePanel,
                      border: Border.all(color: vibeLime, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Color(0x40D0F982), blurRadius: 32)
                      ]),
                  child: const Icon(Icons.auto_awesome_rounded,
                      color: vibeLime, size: 52)),
            )),
        const Text("IT'S A SKILL MATCH!",
            textAlign: TextAlign.center,
            style: TextStyle(
                color: vibeLime, fontSize: 30, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('${request.otherName} & Та',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('${request.offered} ↔ ${request.wanted}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: vibeViolet, fontSize: 16)),
        const SizedBox(height: 12),
        const Text(
            'Ур чадвар солилцох хүсэлт зөвшөөрөгдсөн. Одоо чатлах боломжтой!',
            textAlign: TextAlign.center,
            style: TextStyle(color: vibeMuted)),
        const SizedBox(height: 24),
        SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: vibeLime,
                    foregroundColor: vibeBg,
                    minimumSize: const Size(0, 54)),
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.chat_bubble_rounded),
                label: const Text('Чат эхлүүлэх'))),
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Дараа чатлах',
                style: TextStyle(color: vibeViolet))),
      ]),
    )));
  }
}

class _Confetti extends CustomPainter {
  final double progress;
  const _Confetti(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const colors = [vibeLime, vibeViolet, vibePink];
    final random = math.Random(32);
    for (var i = 0; i < 36; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final distance = (30 + random.nextDouble() * 95) * progress;
      final offset = center +
          Offset(math.cos(angle) * distance, math.sin(angle) * distance * .65);
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.rotate(angle + progress * 2);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(-3, -5, 6, 10), const Radius.circular(2)),
          Paint()..color = colors[i % colors.length]);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _Confetti oldDelegate) =>
      progress != oldDelegate.progress;
}
