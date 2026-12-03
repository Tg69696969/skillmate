import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'matching.dart';
import 'models.dart';
import 'theme.dart';

// ======================= Жижиг туслахууд =======================

void snack(BuildContext c, String msg,
    {bool error = false, String? actionLabel, VoidCallback? onAction}) {
  final m = ScaffoldMessenger.of(c);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(msg,
        style:
            c.tBody.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
    backgroundColor:
        error ? C.error : (c.isDark ? c.pal.surface2 : const Color(0xFF241C4A)),
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    action: actionLabel == null
        ? null
        : SnackBarAction(
            label: actionLabel,
            textColor: C.mint,
            onPressed: onAction ?? () {}),
  ));
}

/// Диалогийн нэг загвар (бүх дэлгэц дээр ижил харагдана)
AlertDialog appDialog(BuildContext c,
        {required String title,
        Widget? content,
        required List<Widget> actions}) =>
    AlertDialog(
      backgroundColor: c.pal.surface,
      surfaceTintColor: Colors.transparent,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
      title: Text(title, style: c.tHeading.copyWith(fontSize: 18)),
      content: content,
      actions: actions,
    );

/// Хүрээгүй, контейнер дотор ашиглах оролтын загвар
InputDecoration bareInput({String? hint, Widget? prefix, Widget? suffix}) =>
    InputDecoration(
      hintText: hint,
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: false,
      counterText: '',
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

String initialOf(String name) => name.trim().isEmpty
    ? '?'
    : String.fromCharCode(name.trim().runes.first).toUpperCase();

String _two(int n) => n.toString().padLeft(2, '0');

String fmtClock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

/// Өнөөдөр бол цаг, үгүй бол сар-өдөр
String fmtShort(DateTime t) {
  final n = DateTime.now();
  if (t.year == n.year && t.month == n.month && t.day == n.day) {
    return fmtClock(t);
  }
  return '${_two(t.month)}-${_two(t.day)}';
}

DateTime? parseTime(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

// ======================= Micro-interaction =======================

/// Дарахад бага зэрэг жижгэрдэг (бүх товчлууруудад ижил мэдрэмж өгнө)
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const Pressable(
      {super.key, required this.child, this.onTap, this.scale = 0.96});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: active ? (_) => _set(true) : null,
      onTapUp: active ? (_) => _set(false) : null,
      onTapCancel: active ? () => _set(false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Жагсаалтын эхний хэдэн картыг зөөлөн гаргана (нэг удаа)
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  const Reveal({super.key, required this.child, this.index = 0});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 70 * math.min(widget.index, 5)), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0, 0.05), end: Offset.zero)
              .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic)),
          child: widget.child,
        ),
      );
}

// ======================= Товчлуурууд =======================

class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final double height;
  const GradientButton(
      {super.key,
      required this.label,
      this.icon,
      this.onTap,
      this.loading = false,
      this.height = 52});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    return Pressable(
      onTap: enabled ? onTap : null,
      scale: 0.97,
      child: AnimatedOpacity(
        opacity: (onTap == null && !loading) ? 0.5 : 1,
        duration: const Duration(milliseconds: 150),
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.isDark ? const Color(0xffd0f982) : context.accent,
            borderRadius: BorderRadius.circular(R.button),
            boxShadow: [
              BoxShadow(
                  color: C.primary.withAlpha(70),
                  blurRadius: 18,
                  offset: const Offset(0, 8))
            ],
          ),
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: Colors.black))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon,
                        size: 20,
                        color: context.isDark
                            ? const Color(0xff100d1b)
                            : Colors.white),
                    const SizedBox(width: 8)
                  ],
                  Text(label,
                      style: context.tHeading.copyWith(
                          color: context.isDark
                              ? const Color(0xff100d1b)
                              : Colors.white,
                          fontSize: 15)),
                ]),
        ),
      ),
    );
  }
}

/// Чип хэлбэрийн сонголт / шүүлтүүр
class PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? activeColor;
  const PillChip(this.label,
      {super.key,
      this.selected = false,
      this.onTap,
      this.icon,
      this.activeColor});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final active = activeColor ?? context.accent;
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? active : p.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: selected ? active : p.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: selected ? Colors.white : p.muted),
            const SizedBox(width: 6)
          ],
          Text(label,
              style: context.tBody.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: selected ? Colors.white : p.text)),
        ]),
      ),
    );
  }
}

/// Pill хэлбэрийн таб (Ирсэн / Илгээсэн гэх мэт)
class SegTabBar extends StatelessWidget {
  final TabController? controller;
  final List<String> tabs;
  const SegTabBar({super.key, this.controller, required this.tabs});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: p.surface2, borderRadius: BorderRadius.circular(20)),
      child: TabBar(
        controller: controller,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        splashBorderRadius: BorderRadius.circular(16),
        indicator: BoxDecoration(
          gradient: C.brand,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: C.primary.withAlpha(60),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: p.muted,
        labelStyle: context.tBody.copyWith(fontWeight: FontWeight.w800),
        unselectedLabelStyle:
            context.tBody.copyWith(fontWeight: FontWeight.w700),
        tabs: [for (final t in tabs) Tab(text: t, height: 40)],
      ),
    );
  }
}

// ======================= Avatar, чип, түвшин =======================

const _avatarGradients = [
  [Color(0xFF8B5CFF), Color(0xFF5B2BE8)],
  [Color(0xFF22C7E8), Color(0xFF6D28F2)],
  [Color(0xFF14D6A5), Color(0xFF22C7E8)],
  [Color(0xFFC084FC), Color(0xFF7C3AED)],
  [Color(0xFFA78BFA), Color(0xFF3B82F6)],
  [Color(0xFF34D399), Color(0xFF7C3AED)],
];

/// Нэрнээс өнгө гаргадаг avatar. [url] байвал зургийг харуулна.
class Avatar extends StatelessWidget {
  final String name;
  final double size;
  final String? url;
  final bool online;
  final bool ring;
  const Avatar(this.name,
      {super.key,
      this.size = 48,
      this.url,
      this.online = false,
      this.ring = false});

  @override
  Widget build(BuildContext context) {
    final seed = name.runes.fold<int>(0, (a, b) => a + b);
    final g = _avatarGradients[seed % _avatarGradients.length];
    final letter = Text(initialOf(name),
        style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.4));
    final hasUrl = url != null && url!.trim().isNotEmpty;
    final surface = context.pal.surface;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: g),
              border: ring ? Border.all(color: surface, width: 4) : null,
              boxShadow: ring
                  ? const [
                      BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 18,
                          offset: Offset(0, 8))
                    ]
                  : null,
            ),
            child: hasUrl
                ? ClipOval(
                    child: SizedBox.expand(
                      child: Image.network(url!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(child: letter)),
                    ),
                  )
                : letter,
          ),
        ),
        if (online)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.27,
              height: size * 0.27,
              decoration: BoxDecoration(
                  color: C.mint,
                  shape: BoxShape.circle,
                  border: Border.all(color: surface, width: 2.5)),
            ),
          ),
      ]),
    );
  }
}

/// Брэндийн лого (градиент дөрвөлжин дотор S)
class LogoMark extends StatelessWidget {
  final double size;
  final bool onDark;
  const LogoMark({super.key, this.size = 48, this.onDark = false});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: onDark ? Colors.white : null,
          gradient: onDark ? null : C.brand,
          borderRadius: BorderRadius.circular(size * 0.34),
        ),
        child: Text('S',
            style: context.tTitle.copyWith(
                fontSize: size * 0.5,
                color: onDark ? C.primary : Colors.white,
                fontWeight: FontWeight.w900)),
      );
}

enum SkillTone { teach, learn, neutral, onDark }

/// Ур чадвар / хоббигийн шошго. [level] өгвөл түвшний цэгүүд гарна.
class SkillChip extends StatelessWidget {
  final String label;
  final SkillTone tone;
  final String? level;
  final VoidCallback? onTap;
  const SkillChip(this.label,
      {super.key, this.tone = SkillTone.teach, this.level, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = switch (tone) {
      SkillTone.teach => Tint(p.tint, p.onTint),
      SkillTone.learn => Tint(p.mintBg, p.mintFg),
      SkillTone.neutral => Tint(p.surface2, p.text),
      SkillTone.onDark => const Tint(Color(0x33FFFFFF), Colors.white),
    };
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration:
          BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(100)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.tBody.copyWith(
                  color: t.fg, fontSize: 13, fontWeight: FontWeight.w700)),
        ),
        if (level != null) ...[
          const SizedBox(width: 7),
          LevelDots(level!, color: t.fg)
        ],
      ]),
    );
    return onTap == null ? chip : Pressable(onTap: onTap, child: chip);
  }
}

/// Түвшний үзүүлэлт: ● ○ ○ (анхан) / ● ● ○ (дунд) / ● ● ● (ахисан)
class LevelDots extends StatelessWidget {
  final String level;
  final Color color;
  final double size;
  const LevelDots(this.level, {super.key, required this.color, this.size = 5});
  @override
  Widget build(BuildContext context) {
    final n = switch (level) {
      'advanced' => 3,
      'intermediate' => 2,
      _ => 1,
    };
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < 3; i++)
        Padding(
          padding: EdgeInsets.only(left: i == 0 ? 0 : 2.5),
          child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < n ? color : color.withAlpha(60))),
        ),
    ]);
  }
}

// ======================= Нийцлийн хүрээ =======================

class MatchRing extends StatelessWidget {
  final double score;
  final double size;
  final bool onDark;
  const MatchRing(this.score, {super.key, this.size = 56, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final target = score.clamp(0.0, 100.0) / 100;
    final List<Color> colors = onDark
        ? const [Colors.white, Color(0xFF9FF5E0)]
        : score >= 70
            ? const [C.mint, C.cyan]
            : score >= 40
                ? const [C.primaryLight, C.cyan]
                : const [C.amber, C.primaryLight];
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(
              progress: v,
              stroke: size * 0.12,
              track: onDark ? const Color(0x40FFFFFF) : p.border,
              colors: colors),
          child: Center(
            child: Text('${(v * 100).round()}%',
                style: context.tHeading.copyWith(
                    fontSize: size * 0.26,
                    color: onDark ? Colors.white : p.text,
                    fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress, stroke;
  final Color track;
  final List<Color> colors;
  _RingPainter(
      {required this.progress,
      required this.stroke,
      required this.track,
      required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final rect = box.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [colors.first, colors.last],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(box);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress || o.track != track || o.colors != colors;
}

// ======================= Карт, хэсгийн бүрэлдэхүүн =======================

BoxDecoration cardDeco(BuildContext context,
    {bool lifted = false, Color? color, double radius = R.card}) {
  final p = context.pal;
  return BoxDecoration(
    color: color ?? p.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: p.border),
    boxShadow: lifted ? softShadow(context) : null,
  );
}

/// Гарчигтай, дүрс бүхий нэгдсэн карт
class InfoCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets margin;
  const InfoCard({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    required this.child,
    this.margin = const EdgeInsets.only(bottom: 14),
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(18),
      decoration: cardDeco(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (icon != null) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: p.tint, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 18, color: p.onTint),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(title, style: context.tHeading)),
          if (trailing != null) trailing!,
        ]),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }
}

class CountBadge extends StatelessWidget {
  final int n;
  const CountBadge(this.n, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: context.pal.surface2,
            borderRadius: BorderRadius.circular(100)),
        child:
            Text('$n', style: context.tLabel.copyWith(color: context.pal.text)),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? subtitle;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.subtitle, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(text, style: context.tTitle.copyWith(fontSize: 19)),
              if (subtitle != null)
                Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, style: context.tSmall)),
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

class ScreenTitle extends StatelessWidget {
  final String text;
  final String? subtitle;
  final Widget? trailing;
  const ScreenTitle(this.text, {super.key, this.subtitle, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
        child: Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(text, style: context.tDisplay),
              if (subtitle != null)
                Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(subtitle!, style: context.tSmall)),
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

/// Төлөвийн шошго: хүлээгдэж байна / зөвшөөрсөн / татгалзсан
class StatusPill extends StatelessWidget {
  final String status;
  final bool incoming;
  const StatusPill(this.status, {super.key, this.incoming = false});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final (bg, fg, icon, label) = switch (status) {
      'accepted' => (
          p.mintBg,
          p.mintFg,
          Icons.check_circle_rounded,
          'Зөвшөөрсөн'
        ),
      'declined' => (p.roseBg, p.roseFg, Icons.cancel_rounded, 'Татгалзсан'),
      _ => incoming
          ? (p.tint, p.onTint, Icons.bolt_rounded, 'Шинэ')
          : (p.amberBg, p.amberFg, Icons.schedule_rounded, 'Хүлээгдэж байна'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 5),
        Text(label, style: context.tLabel.copyWith(color: fg, fontSize: 12)),
      ]),
    );
  }
}

/// "Та заана ⇄ Тэр заана" солилцооны хэсэг
class SwapPanel extends StatelessWidget {
  final String leftLabel, rightLabel;
  final List<String> left, right;
  final SkillTone leftTone, rightTone;
  final bool onDark;
  const SwapPanel({
    super.key,
    required this.leftLabel,
    required this.rightLabel,
    required this.left,
    required this.right,
    this.leftTone = SkillTone.teach,
    this.rightTone = SkillTone.learn,
    this.onDark = false,
  });

  Widget _box(
      BuildContext c, String label, List<String> items, SkillTone tone) {
    final p = c.pal;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: onDark ? const Color(0x24FFFFFF) : p.surface2,
            borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style:
                  c.tLabel.copyWith(color: onDark ? Colors.white70 : p.muted)),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Text('—',
                style: c.tSmall
                    .copyWith(color: onDark ? Colors.white54 : p.muted)),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final s in items)
              SkillChip(s, tone: onDark ? SkillTone.onDark : tone)
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _box(context, leftLabel, left, leftTone),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                    color: onDark ? Colors.white : null,
                    gradient: onDark ? null : C.brand,
                    shape: BoxShape.circle),
                child: Icon(Icons.swap_horiz_rounded,
                    size: 18, color: onDark ? C.primary : Colors.white),
              ),
            ),
          ),
          _box(context, rightLabel, right, rightTone),
        ]),
      );
}

// ======================= Хүний карт (Discover) =======================

class PersonCard extends StatelessWidget {
  final MatchResult m;
  final bool featured;
  final VoidCallback onSkip, onConnect, onOpen;
  const PersonCard(
      {super.key,
      required this.m,
      this.featured = false,
      required this.onSkip,
      required this.onConnect,
      required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final o = m.other;
    final p = context.pal;
    final fg = featured ? Colors.white : p.text;
    final sub = featured ? Colors.white70 : p.muted;
    final headline = [
      if (o.major != null && o.major!.isNotEmpty) o.major!,
      o.subtitle
    ].where((e) => e.isNotEmpty).join(' · ');
    final hasLocation = o.location != null && o.location!.trim().isNotEmpty;
    final right = m.theyTeach.isNotEmpty
        ? m.theyTeach.toList()
        : o.offers.keys.take(3).toList();
    final reasons = m.reasons.take(2).toList();

    return Pressable(
      onTap: onOpen,
      scale: 0.985,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: featured
            ? BoxDecoration(
                gradient: C.hero,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                      color: C.primary.withAlpha(90),
                      blurRadius: 30,
                      offset: const Offset(0, 14))
                ],
              )
            : cardDeco(context, lifted: true),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (featured)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: const Color(0x2EFFFFFF),
                    borderRadius: BorderRadius.circular(100)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.auto_awesome_rounded,
                      size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Хамгийн тохирох',
                      style: context.tLabel
                          .copyWith(color: Colors.white, fontSize: 12)),
                ]),
              ),
            ),
          Row(children: [
            Avatar(o.fullName,
                size: featured ? 64 : 56, url: o.avatarUrl, ring: featured),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tHeading
                            .copyWith(fontSize: featured ? 19 : 17, color: fg)),
                    if (headline.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(headline,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.tSmall.copyWith(color: sub)),
                      ),
                    if (hasLocation)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(children: [
                          Icon(Icons.place_outlined, size: 14, color: sub),
                          const SizedBox(width: 3),
                          Flexible(
                              child: Text(o.location!.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.tSmall.copyWith(color: sub))),
                        ]),
                      ),
                  ]),
            ),
            const SizedBox(width: 10),
            MatchRing(m.score, size: featured ? 62 : 56, onDark: featured),
          ]),
          const SizedBox(height: 16),
          SwapPanel(
            leftLabel: 'Та заана',
            rightLabel: 'Тэр заана',
            left: m.iTeach.toList(),
            right: right,
            onDark: featured,
          ),
          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final r in reasons)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.check_circle_rounded,
                            size: 15,
                            color: featured ? const Color(0xFF9FF5E0) : C.mint),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(r,
                              style: context.tSmall.copyWith(color: sub))),
                    ]),
              ),
          ],
          const SizedBox(height: 14),
          Row(children: [
            Pressable(
              onTap: onSkip,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: featured ? const Color(0x2EFFFFFF) : p.surface2,
                    borderRadius: BorderRadius.circular(R.button)),
                child: Icon(Icons.close_rounded,
                    color: featured ? Colors.white : p.muted),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: featured
                  ? Pressable(
                      onTap: onConnect,
                      scale: 0.97,
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(R.button)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.bolt_rounded,
                              size: 20, color: C.primary),
                          const SizedBox(width: 8),
                          Text('Холбогдох',
                              style: context.tHeading.copyWith(
                                  color: C.primaryDeep, fontSize: 15)),
                        ]),
                      ),
                    )
                  : GradientButton(
                      label: 'Холбогдох',
                      icon: Icons.bolt_rounded,
                      onTap: onConnect),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Нийцлийн тайлбар (профайлын sheet дотор)
class MatchExplain extends StatelessWidget {
  final MatchResult m;
  const MatchExplain(this.m, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: cardDeco(context, lifted: true),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MatchRing(m.score, size: 68),
          const SizedBox(width: 16),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Яагаад тохирч байна', style: context.tHeading),
              const SizedBox(height: 8),
              if (m.reasons.isEmpty)
                Text('Нийтлэг зүйл цөөн байна.', style: context.tSmall),
              for (final r in m.reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: Icon(Icons.check_circle_rounded,
                                size: 15, color: C.mint)),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(r,
                                style: context.tSmall
                                    .copyWith(color: context.pal.text))),
                      ]),
                ),
            ]),
          ),
        ]),
      );
}

// ======================= Профайлын бүрэлдэхүүн =======================

/// Баннер + том avatar + нэр, байршил, өөрийн тухай
class ProfileHero extends StatelessWidget {
  final UserProfile p;
  final double topInset;
  final Widget? topRight;
  const ProfileHero(
      {super.key, required this.p, this.topInset = 0, this.topRight});

  Widget _blob(double size, int argb) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Color(argb)));

  @override
  Widget build(BuildContext context) {
    final line = [
      if (p.major != null && p.major!.isNotEmpty) p.major!,
      p.subtitle
    ].where((e) => e.isNotEmpty).join(' · ');
    final hasLocation = p.location != null && p.location!.trim().isNotEmpty;
    final hasBio = p.bio != null && p.bio!.trim().isNotEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(clipBehavior: Clip.none, children: [
        ClipRRect(
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(32)),
          child: Container(
            height: 132 + topInset,
            width: double.infinity,
            decoration: const BoxDecoration(gradient: C.hero),
            child: Stack(children: [
              Positioned(right: -30, top: -20, child: _blob(160, 0x24FFFFFF)),
              Positioned(left: -40, bottom: -60, child: _blob(140, 0x14FFFFFF)),
              if (topRight != null)
                Positioned(right: 16, top: topInset + 8, child: topRight!),
            ]),
          ),
        ),
        Positioned(
            left: 20,
            bottom: -48,
            child: Avatar(p.fullName, size: 100, url: p.avatarUrl, ring: true)),
      ]),
      const SizedBox(height: 58),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.fullName.isEmpty ? 'Нэргүй' : p.fullName,
              style: context.tTitle.copyWith(fontSize: 26)),
          if (line.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(line, style: context.tSmall)),
          if (hasLocation)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                Icon(Icons.place_outlined, size: 15, color: context.pal.muted),
                const SizedBox(width: 4),
                Flexible(
                    child: Text(p.location!.trim(), style: context.tSmall)),
              ]),
            ),
          if (hasBio)
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(p.bio!.trim(), style: context.tBody)),
        ]),
      ),
    ]);
  }
}

/// 7 өдөр x 3 цагийн хуваарь. [onToggle] байвал засах боломжтой.
class AvailabilityGrid extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String>? onToggle;
  const AvailabilityGrid({super.key, required this.selected, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(children: [
      Row(children: [
        const SizedBox(width: 58),
        for (var d = 0; d < 7; d++)
          Expanded(
              child:
                  Center(child: Text(weekdayNames[d], style: context.tLabel))),
      ]),
      const SizedBox(height: 8),
      for (final s in slotNames.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            SizedBox(width: 58, child: Text(s.value, style: context.tSmall)),
            for (var d = 1; d <= 7; d++)
              Expanded(
                child: Center(
                  child: Builder(builder: (_) {
                    final key = '$d-${s.key}';
                    final on = selected.contains(key);
                    final cell = AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: on ? context.accent : p.surface2,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: on
                          ? const Icon(Icons.check_rounded,
                              size: 17, color: Colors.white)
                          : null,
                    );
                    return onToggle == null
                        ? cell
                        : Pressable(
                            onTap: () => onToggle!(key),
                            scale: 0.88,
                            child: cell);
                  }),
                ),
              ),
          ]),
        ),
    ]);
  }
}

/// Ур чадвар, сонирхол, боломжит цаг: профайлын бүх хэсэг (өөрийн болон бусдын)
class ProfileSections extends StatelessWidget {
  final UserProfile p;
  const ProfileSections({super.key, required this.p});

  Widget _skills(
      BuildContext c, Iterable<String> names, String type, SkillTone tone) {
    if (names.isEmpty) return Text('Хараахан нэмээгүй', style: c.tSmall);
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final k in names)
        SkillChip(k, tone: tone, level: p.levels['$type:$k'])
    ]);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        InfoCard(
          title: 'Заах ур чадвар',
          icon: Icons.school_rounded,
          trailing: CountBadge(p.offers.length),
          child: _skills(context, p.offers.keys, 'offer', SkillTone.teach),
        ),
        InfoCard(
          title: 'Сурахыг хүссэн',
          icon: Icons.auto_stories_rounded,
          trailing: CountBadge(p.wants.length),
          child: _skills(context, p.wants.keys, 'want', SkillTone.learn),
        ),
        InfoCard(
          title: 'Сонирхол',
          icon: Icons.favorite_rounded,
          trailing: CountBadge(p.hobbies.length),
          child: p.hobbies.isEmpty
              ? Text('Хараахан нэмээгүй', style: context.tSmall)
              : Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final h in p.hobbies)
                    SkillChip(h, tone: SkillTone.neutral)
                ]),
        ),
        InfoCard(
          title: 'Боломжит цаг',
          icon: Icons.event_available_rounded,
          child: p.slots.isEmpty
              ? Text('Цаг оруулаагүй байна', style: context.tSmall)
              : AvailabilityGrid(selected: p.slots),
        ),
      ]);
}

/// Бусдын профайлыг доороос нээгдэх sheet-ээр харуулна.
Future<void> showProfileSheet(BuildContext context, UserProfile p,
    {MatchResult? match, VoidCallback? onConnect}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: ctx.pal.bg,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(R.sheet))),
        child: Stack(children: [
          ListView(
            controller: controller,
            padding: EdgeInsets.only(bottom: onConnect != null ? 100 : 28),
            children: [
              ProfileHero(p: p),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(children: [
                  if (match != null) MatchExplain(match),
                  ProfileSections(p: p),
                ]),
              ),
            ],
          ),
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
                child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                        color: Colors.white.withAlpha(150),
                        borderRadius: BorderRadius.circular(100)))),
          ),
          if (onConnect != null)
            Positioned(
              left: 20,
              right: 20,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GradientButton(
                    label: 'Холбогдох',
                    icon: Icons.bolt_rounded,
                    onTap: () {
                      Navigator.pop(ctx);
                      onConnect();
                    },
                  ),
                ),
              ),
            ),
        ]),
      ),
    ),
  );
}

// ======================= Хоосон / ачаалж буй / алдаа =======================

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Widget? action;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      this.action});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [p.tint, p.surface2])),
            child: Icon(icon, size: 48, color: context.accent),
          ),
          const SizedBox(height: 20),
          Text(title,
              style: context.tTitle.copyWith(fontSize: 19),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(subtitle,
              style: context.tSmall.copyWith(fontSize: 14),
              textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 22), action!],
        ]),
      ),
    );
  }
}

/// Ачаалж буй үеийн хүний картын араг ясан хувилбар
class SkeletonList extends StatefulWidget {
  final int count;
  const SkeletonList({super.key, this.count = 2});
  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1000))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _bar(BuildContext context, double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
          color: context.pal.surface2, borderRadius: BorderRadius.circular(8)));

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1)
          .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: ListView(
        padding: const EdgeInsets.all(20),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < widget.count; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(18),
              decoration: cardDeco(context),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                              color: p.surface2, shape: BoxShape.circle)),
                      const SizedBox(width: 14),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _bar(context, 140, 16),
                            const SizedBox(height: 8),
                            _bar(context, 100, 12)
                          ]),
                    ]),
                    const SizedBox(height: 16),
                    Container(
                        height: 84,
                        decoration: BoxDecoration(
                            color: p.surface2,
                            borderRadius: BorderRadius.circular(18))),
                    const SizedBox(height: 14),
                    Container(
                        height: 52,
                        decoration: BoxDecoration(
                            color: p.surface2,
                            borderRadius: BorderRadius.circular(R.button))),
                  ]),
            ),
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;
  const ErrorState({super.key, required this.error, required this.onRetry});
  @override
  Widget build(BuildContext context) => EmptyState(
        icon: Icons.wifi_off_rounded,
        title: 'Алдаа гарлаа',
        subtitle: '$error',
        action: OutlinedButton(
            onPressed: onRetry, child: const Text('Дахин оролдох')),
      );
}
