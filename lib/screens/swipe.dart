import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import '../data.dart';
import '../models.dart';
import '../matching.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart' show SkillRequestSheet;

const vibeBg = Color(0xFF100D1B);
const vibePanel = Color(0xFF211B31);
const vibeLime = Color(0xFFD0F982);
const vibePink = Color(0xFFFF789D);
const vibeViolet = Color(0xFFB49AFF);
const vibeMuted = Color(0xFFC4B9D6);

const _mbtiTypes = <String>{
  'INTJ',
  'INTP',
  'ENTJ',
  'ENTP',
  'INFJ',
  'INFP',
  'ENFJ',
  'ENFP',
  'ISTJ',
  'ISFJ',
  'ESTJ',
  'ESFJ',
  'ISTP',
  'ISFP',
  'ESTP',
  'ESFP'
};
String? _type(String? value) {
  final v = value?.trim().toUpperCase();
  return _mbtiTypes.contains(v) ? v : null;
}

enum VibePreference { off, same, different }

/// An explainable score; MBTI only reflects a user's voluntary preference.
/// No claim of psychological compatibility. Unknown MBTI omits that factor.
class VibeScore {
  final double skills, time, interests;
  final double? personality;
  const VibeScore(this.skills, this.time, this.interests, this.personality);
  double get total => (100 *
          (skills + time + interests + (personality ?? 0)) /
          (75 + (personality == null ? 0 : 15)))
      .clamp(0.0, 100.0)
      .toDouble();
  static VibeScore calculate(
      UserProfile me, UserProfile other, VibePreference pref) {
    final mine = me.offers.values.toSet();
    final theirs = other.offers.values.toSet();
    final want = me.wants.values.toSet();
    final otherWant = other.wants.values.toSet();
    final skill = (mine.intersection(otherWant).isNotEmpty ? 20.0 : 0.0) +
        (theirs.intersection(want).isNotEmpty ? 20.0 : 0.0);
    double overlap(Set<String> a, Set<String> b) =>
        a.union(b).isEmpty ? 0.0 : a.intersection(b).length / a.union(b).length;
    final a = _type(me.mbti), b = _type(other.mbti);
    final double? mbti = pref == VibePreference.off || a == null || b == null
        ? null
        : ((pref == VibePreference.same ? a == b : a != b) ? 15.0 : 0.0);
    return VibeScore(skill, 20 * overlap(me.slots, other.slots),
        15 * overlap(me.hobbies, other.hobbies), mbti);
  }
}

class _DeckData {
  final UserProfile me;
  final List<UserProfile> people;
  const _DeckData(this.me, this.people);
}

class SwipeScreen extends StatefulWidget {
  const SwipeScreen({super.key});
  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen>
    with SingleTickerProviderStateMixin {
  late Future<_DeckData> _future = _load();
  late final AnimationController _motion = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 280));
  final List<String> _passes = [];
  final Set<String> _sent = {};
  VibePreference _pref = VibePreference.off;
  String _query = '';
  double _dx = 0, _dy = 0, _fromX = 0, _fromY = 0, _toX = 0, _toY = 0;
  bool _busy = false;
  bool get _reduce => MediaQuery.of(context).disableAnimations;

  Future<_DeckData> _load() async {
    final me = await Db.me();
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString('skillmate_mbti_pref_${me.id}');
      _pref = _type(me.mbti) == null
          ? VibePreference.off
          : VibePreference.values.firstWhere((v) => v.name == stored,
              orElse: () => VibePreference.off);
    } catch (_) {
      _pref = VibePreference.off;
    }
    final candidates = await Db.candidates();
    // Keep own block list out of discovery; reciprocal blocks must be enforced by public_profiles/RLS.
    final blocked = (await Db.blocked()).map((r) => r['blocked_id']).toSet();
    return _DeckData(
        me, candidates.where((p) => !blocked.contains(p.id)).toList());
  }

  @override
  void initState() {
    super.initState();
    _motion.addListener(() {
      final v = Curves.easeOutCubic.transform(_motion.value);
      if (mounted) {
        setState(() {
          _dx = _fromX + (_toX - _fromX) * v;
          _dy = _fromY + (_toY - _fromY) * v;
        });
      }
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  Future<void> _animate(double x, double y) async {
    if (!mounted) return;
    if (_reduce) {
      setState(() {
        _dx = x;
        _dy = y;
      });
      return;
    }
    _fromX = _dx;
    _fromY = _dy;
    _toX = x;
    _toY = y;
    try {
      await _motion.forward(from: 0).orCancel;
    } on TickerCanceled {/* disposed */}
  }

  void _resetPosition() {
    _dx = 0;
    _dy = 0;
  }

  Future<void> _refresh() async {
    if (_busy) return;
    final next = _load();
    setState(() {
      _future = next;
      _passes.clear();
      _resetPosition();
    });
    try {
      await next;
    } catch (_) {/* FutureBuilder displays error */}
  }

  List<UserProfile> _rank(_DeckData data) {
    final q = _query.trim().toLowerCase();
    final list = data.people.where((o) {
      if (_sent.contains(o.id) || _passes.contains(o.id)) return false;
      if (data.me.offers.isEmpty || o.offers.isEmpty) return false;
      if (VibeScore.calculate(data.me, o, _pref).skills == 0) return false;
      return q.isEmpty ||
          [
            o.fullName,
            o.university ?? '',
            ...o.offers.keys,
            ...o.wants.keys,
            ...o.hobbies
          ].join(' ').toLowerCase().contains(q);
    }).toList();
    list.sort((a, b) {
      final v = VibeScore.calculate(data.me, b, _pref)
          .total
          .compareTo(VibeScore.calculate(data.me, a, _pref).total);
      return v == 0 ? a.id.compareTo(b.id) : v;
    });
    return list;
  }

  Future<void> _skip(UserProfile p) async {
    if (_busy) return;
    setState(() => _busy = true);
    if (!_reduce) HapticFeedback.selectionClick();
    await _animate(-MediaQuery.of(context).size.width * 1.3, -35);
    if (!mounted) return;
    setState(() {
      _passes.add(p.id);
      _resetPosition();
      _busy = false;
    });
  }

  void _undo() {
    if (_busy || _passes.isEmpty) return;
    setState(() {
      _passes.removeLast();
      _resetPosition();
    });
  }

  Future<void> _connect(_DeckData d, UserProfile o,
      {bool superConnect = false}) async {
    if (_busy) return;
    if (d.me.offers.isEmpty || o.offers.isEmpty) {
      snack(context, 'Заах ур чадвараа нэмнэ үү');
      return;
    }
    setState(() => _busy = true);
    try {
      await _animate(0, 0);
      if (!mounted) return;
      final result = await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          builder: (_) => SkillRequestSheet(
              me: d.me,
              m: computeMatch(d.me, o),
              displayScore: VibeScore.calculate(d.me, o, _pref).total,
              initialMessage: superConnect
                  ? 'Сайн уу! Хамтдаа ур чадвараа солилцох сонирхолтой байна ✨'
                  : null));
      if (!mounted || result != true) return;
      // A successful send is pending, NOT a mutual match.
      if (!_reduce) HapticFeedback.lightImpact();
      await _animate(MediaQuery.of(context).size.width * 1.3, -35);
      if (!mounted) return;
      setState(() {
        _sent.add(o.id);
        _resetPosition();
      });
      await showModalBottomSheet<void>(
          context: context,
          backgroundColor: vibePanel,
          builder: (c) => SafeArea(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.mark_email_read_outlined,
                        color: vibeLime, size: 54),
                    const SizedBox(height: 12),
                    const Text('CONNECT SENT!',
                        style: TextStyle(
                            color: vibeLime,
                            fontSize: 25,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    const Text(
                        'Хүсэлт илгээгдлээ. Нөгөө хэрэглэгч зөвшөөрсний дараа чат нээгдэнэ.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white)),
                    const SizedBox(height: 18),
                    FilledButton(
                        onPressed: () => Navigator.pop(c),
                        child: const Text('Үргэлжлүүлэх')),
                    TextButton(
                        onPressed: () {
                          Navigator.pop(c);
                          if (mounted) context.go('/requests');
                        },
                        child: const Text('Миний хүсэлтүүд',
                            style: TextStyle(color: vibeViolet))),
                  ]))));
    } catch (e) {
      if (mounted) snack(context, 'Хүсэлт нээж чадсангүй: $e', error: true);
    } finally {
      if (mounted) {
        setState(() {
          _resetPosition();
          _busy = false;
        });
      }
    }
  }

  Future<void> _endDrag(_DeckData d, UserProfile o, DragEndDetails e) async {
    if (_busy) return;
    final velocity = e.primaryVelocity ?? 0;
    if (_dx < -85 || (_dx < -25 && velocity < -650)) {
      await _skip(o);
    } else if (_dx > 85 || (_dx > 25 && velocity > 650)) {
      await _connect(d, o);
    } else {
      setState(() => _busy = true);
      await _animate(0, 0);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _filter(_DeckData d) async {
    if (_busy) return;
    var pref = _pref;
    var openMbti = false;
    final ctrl = TextEditingController(text: _query);
    try {
      final result = await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          builder: (c) => StatefulBuilder(
              builder: (c, setSheet) => SafeArea(
                  child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                          20, 18, 20, MediaQuery.of(c).viewInsets.bottom + 24),
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Vibe filters', style: c.tDisplay),
                            const SizedBox(height: 14),
                            TextField(
                                controller: ctrl,
                                decoration: const InputDecoration(
                                    labelText: 'Ур чадвар, хүн, сонирхол')),
                            const SizedBox(height: 18),
                            Text('MBTI · сайн дурын сонголт',
                                style: c.tHeading),
                            if (_type(d.me.mbti) == null) ...[
                              const Text(
                                  'MBTI бөглөөгүй байна. Профайл дээр өөрчилж болно.'),
                              TextButton(
                                  onPressed: () {
                                    openMbti = true;
                                    Navigator.pop(c);
                                  },
                                  child: const Text('Personality Lab'))
                            ],
                            for (final v in VibePreference.values)
                              RadioListTile<VibePreference>(
                                  value: v,
                                  groupValue: pref,
                                  onChanged: v != VibePreference.off &&
                                          _type(d.me.mbti) == null
                                      ? null
                                      : (x) => setSheet(() => pref = x!),
                                  title: Text(v == VibePreference.off
                                      ? 'MBTI харгалзахгүй'
                                      : v == VibePreference.same
                                          ? 'Ижил төрлийг илүүд үзэх'
                                          : 'Өөр төрлийг илүүд үзэх')),
                            const Text(
                                'MBTI нь чадвар, зан чанарын үнэ цэн эсвэл хамтын ажиллагааны баталгаа биш. Нууц MBTI ашиглахгүй.'),
                            const SizedBox(height: 16),
                            FilledButton(
                                onPressed: () => Navigator.pop(c, true),
                                child: const Text('Хэрэглэх')),
                          ])))));
      if (openMbti && mounted) {
        await context.push('/mbti');
        if (mounted) _refresh();
      } else if (result == true && mounted) {
        setState(() {
          _query = ctrl.text;
          _pref = pref;
        });
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('skillmate_mbti_pref_${d.me.id}', pref.name);
        } catch (_) {
          if (mounted) {
            snack(context, 'Сонголтыг төхөөрөмжид хадгалж чадсангүй.',
                error: true);
          }
        }
      }
    } finally {
      ctrl.dispose();
    }
  }

  void _details(_DeckData d, UserProfile o) {
    final s = VibeScore.calculate(d.me, o, _pref);
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: vibePanel,
        builder: (c) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Skill chemistry · ${s.total.round()}%',
                          style: const TextStyle(
                              color: vibeLime,
                              fontSize: 25,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 16),
                      _scoreRow('Харилцан ур чадвар', s.skills, 40),
                      _scoreRow('Боломжит цаг', s.time, 20),
                      _scoreRow('Нийтлэг хобби', s.interests, 15),
                      if (s.personality != null)
                        _scoreRow('MBTI сонголт', s.personality!, 15),
                      const SizedBox(height: 8),
                      Text(
                          s.personality == null
                              ? 'MBTI тооцоолоогүй. Оноог 75-аас 100-д шилжүүлсэн.'
                              : 'MBTI нь таны сонгосон ижил/өөр төрлийн тохирол, шинжлэх ухааны таамаглал биш.',
                          style: const TextStyle(color: vibeMuted)),
                      const SizedBox(height: 16),
                      FilledButton(
                          onPressed: () {
                            Navigator.pop(c);
                            if (mounted) showProfileSheet(context, o);
                          },
                          child: const Text('Бүтэн профайл үзэх')),
                    ]))));
  }

  Widget _scoreRow(String label, double v, double max) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: Text(label, style: const TextStyle(color: Colors.white))),
          Text('${v.toStringAsFixed(1)}/${max.round()}',
              style: const TextStyle(color: vibeLime))
        ]),
        const SizedBox(height: 6),
        LinearProgressIndicator(
            value: (v / max).clamp(0.0, 1.0).toDouble(),
            color: vibeLime,
            backgroundColor: const Color(0xFF49375C))
      ]));
  @override
  Widget build(BuildContext context) => ColoredBox(
      color: vibeBg,
      child: SafeArea(
          bottom: false,
          child: FutureBuilder<_DeckData>(
              future: _future,
              builder: (c, s) {
                if (s.connectionState != ConnectionState.done) {
                  return const Center(
                      child: CircularProgressIndicator(color: vibeLime));
                }
                if (s.hasError) {
                  return Center(
                      child: Padding(
                          padding: const EdgeInsets.all(24),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            const Text('Өгөгдөл ачаалж чадсангүй',
                                style: TextStyle(color: Colors.white)),
                            const SizedBox(height: 12),
                            FilledButton(
                                onPressed: _refresh,
                                child: const Text('Дахин оролдох'))
                          ])));
                }
                final d = s.data!;
                final list = _rank(d);
                final o = list.isEmpty ? null : list.first;
                return LayoutBuilder(builder: (c, box) {
                  final width = math.min(box.maxWidth, 460.0);
                  final cardHeight =
                      math.max(300.0, math.min(510.0, box.maxHeight - 218));
                  return Center(
                      child: SizedBox(
                          width: width,
                          child: SingleChildScrollView(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 10, 16, 12),
                              child: Column(children: [
                                Row(children: [
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text('skillmate.',
                                            style: context.tDisplay.copyWith(
                                                color: vibeLime,
                                                fontSize: 30,
                                                fontWeight: FontWeight.w900)),
                                        const Text('FIND YOUR SKILL MATE',
                                            style: TextStyle(
                                                color: vibeMuted,
                                                fontSize: 10,
                                                letterSpacing: 1.4))
                                      ])),
                                  IconButton(
                                      tooltip: 'Жагсаалт',
                                      onPressed: _busy
                                          ? null
                                          : () => context.go('/discover-list'),
                                      icon: const Icon(Icons.view_list_rounded,
                                          color: vibeViolet)),
                                  IconButton(
                                      tooltip: 'Шүүлтүүр',
                                      onPressed:
                                          _busy ? null : () => _filter(d),
                                      icon: const Icon(Icons.tune_rounded,
                                          color: vibeLime))
                                ]),
                                const SizedBox(height: 14),
                                if (o == null)
                                  SizedBox(
                                      height: cardHeight,
                                      child: Center(
                                          child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                            const Icon(
                                                Icons.auto_awesome_rounded,
                                                size: 64,
                                                color: vibeLime),
                                            const SizedBox(height: 14),
                                            const Text('Одоогоор санал алга',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 22,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            const SizedBox(height: 8),
                                            const Text(
                                                'Шүүлтүүр, ур чадвараа шинэчлээд үзээрэй.',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    color: vibeMuted)),
                                            const SizedBox(height: 14),
                                            FilledButton(
                                                onPressed: _refresh,
                                                child: const Text(
                                                    'Дахин ачаалах')),
                                            if (_passes.isNotEmpty)
                                              TextButton(
                                                  onPressed: _undo,
                                                  child: const Text(
                                                      'Сүүлийн картыг буцаах',
                                                      style: TextStyle(
                                                          color: vibeLime))),
                                            TextButton(
                                                onPressed: () =>
                                                    context.push('/skills'),
                                                child: const Text(
                                                    'Ур чадвар нэмэх',
                                                    style: TextStyle(
                                                        color: vibeViolet)))
                                          ])))
                                else ...[
                                  SizedBox(
                                      height: cardHeight + 12,
                                      child: Stack(
                                          alignment: Alignment.topCenter,
                                          clipBehavior: Clip.none,
                                          children: [
                                            Positioned(
                                                top: 12,
                                                left: 14,
                                                right: 14,
                                                bottom: 0,
                                                child: DecoratedBox(
                                                    decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFF49336A),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    28)))),
                                            Positioned(
                                                top: 6,
                                                left: 7,
                                                right: 7,
                                                bottom: 6,
                                                child: DecoratedBox(
                                                    decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFF35264F),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    28)))),
                                            Positioned(
                                                top: 0,
                                                left: 0,
                                                right: 0,
                                                height: cardHeight,
                                                child: Transform.translate(
                                                    offset: Offset(_dx, _dy),
                                                    child: Transform.rotate(
                                                        angle: (_dx / 1000)
                                                            .clamp(-.22, .22)
                                                            .toDouble(),
                                                        child: GestureDetector(
                                                            onHorizontalDragStart:
                                                                _busy
                                                                    ? null
                                                                    : (_) {
                                                                        _motion
                                                                            .stop();
                                                                      },
                                                            onHorizontalDragUpdate:
                                                                _busy
                                                                    ? null
                                                                    : (e) => setState(
                                                                            () {
                                                                          _dx += e
                                                                              .delta
                                                                              .dx;
                                                                          _dy =
                                                                              0;
                                                                        }),
                                                            onHorizontalDragEnd: _busy
                                                                ? null
                                                                : (e) => _endDrag(
                                                                    d, o, e),
                                                            onHorizontalDragCancel: () =>
                                                                _animate(0, 0),
                                                            child: AnimatedSwitcher(
                                                                duration: _reduce
                                                                    ? Duration
                                                                        .zero
                                                                    : const Duration(
                                                                        milliseconds:
                                                                            240),
                                                                child: _VibeCard(
                                                                    key: ValueKey(
                                                                        o.id),
                                                                    person: o,
                                                                    score: VibeScore.calculate(
                                                                        d.me,
                                                                        o,
                                                                        _pref),
                                                                    drag: _dx,
                                                                    onDetails: () =>
                                                                        _details(d, o))))))),
                                          ])),
                                  const SizedBox(height: 12),
                                  const Text('← Алгасах    ·    Холбогдох →',
                                      style: TextStyle(
                                          color: vibeMuted, fontSize: 12)),
                                  const SizedBox(height: 12),
                                  Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _Action(
                                            icon: Icons.undo_rounded,
                                            label: 'Буцаах',
                                            color: vibeViolet,
                                            onTap: _busy || _passes.isEmpty
                                                ? null
                                                : _undo),
                                        _Action(
                                            icon: Icons.close_rounded,
                                            label: 'Алгасах',
                                            color: vibePink,
                                            onTap:
                                                _busy ? null : () => _skip(o)),
                                        _Action(
                                            icon: Icons.star_rounded,
                                            label: 'Super',
                                            color: vibeViolet,
                                            onTap: _busy
                                                ? null
                                                : () => _connect(d, o,
                                                    superConnect: true)),
                                        _Action(
                                            icon: Icons.favorite_rounded,
                                            label: 'Connect',
                                            color: vibeLime,
                                            filled: true,
                                            onTap: _busy
                                                ? null
                                                : () => _connect(d, o))
                                      ]),
                                ],
                                const SizedBox(height: 10),
                                Text(
                                    '${list.length} санал · ${_pref == VibePreference.off ? 'MBTI ашиглахгүй' : 'MBTI сонголт идэвхтэй'}',
                                    style: const TextStyle(
                                        color: vibeMuted, fontSize: 11)),
                              ]))));
                });
              })));
}

class _VibeCard extends StatelessWidget {
  final UserProfile person;
  final VibeScore score;
  final double drag;
  final VoidCallback onDetails;
  const _VibeCard(
      {super.key,
      required this.person,
      required this.score,
      required this.drag,
      required this.onDetails});
  @override
  Widget build(BuildContext context) => ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(fit: StackFit.expand, children: [
        _Portrait(person: person),
        const DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
              Color(0x45000000),
              Colors.transparent,
              Color(0xF5100D1B)
            ],
                    stops: [
              0,
              .28,
              .76
            ]))),
        Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(children: [
              _Tag('${score.total.round()}% MATCH', vibeLime, vibeBg),
              const Spacer(),
              if (_type(person.mbti) != null)
                _Tag(_type(person.mbti)!, const Color(0xFF39275C), vibeViolet)
            ])),
        if (drag.abs() > 25)
          Positioned(
              top: 65,
              left: 25,
              right: 25,
              child: Opacity(
                  opacity: (drag.abs() / 120).clamp(0, 1).toDouble(),
                  child: Align(
                      alignment: drag > 0
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Transform.rotate(
                          angle: drag > 0 ? -.15 : .15,
                          child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 9),
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      color: drag > 0 ? vibeLime : vibePink,
                                      width: 3),
                                  borderRadius: BorderRadius.circular(12),
                                  color: vibeBg),
                              child: Text(drag > 0 ? 'CONNECT' : 'PASS',
                                  style: TextStyle(
                                      color: drag > 0 ? vibeLime : vibePink,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900))))))),
        Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(person.fullName.isEmpty ? 'SkillMate' : person.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.tDisplay.copyWith(
                      fontSize: 27,
                      color: Colors.white,
                      fontWeight: FontWeight.w900)),
              if (person.subtitle.isNotEmpty)
                Text(person.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: vibeMuted, fontSize: 13)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: _SkillBox('ЗААНА',
                        person.offers.keys.take(2).join(' · '), vibeViolet)),
                const SizedBox(width: 8),
                Expanded(
                    child: _SkillBox('СУРНА',
                        person.wants.keys.take(2).join(' · '), vibeLime))
              ]),
              const SizedBox(height: 8),
              SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                      onPressed: onDetails,
                      icon: const Icon(Icons.auto_awesome_rounded,
                          color: vibeLime, size: 17),
                      label: const Text('Яагаад тохирч байна вэ?',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700))))
            ])),
      ]));
}

class _Portrait extends StatelessWidget {
  final UserProfile person;
  const _Portrait({required this.person});
  Widget fallback() => Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
            Color(0xFF8B5CFF),
            Color(0xFF30214F),
            Color(0xFF100D1B)
          ])),
      child: Align(
          alignment: const Alignment(0, -.35),
          child: CircleAvatar(
              radius: 65,
              backgroundColor: const Color(0x44FFFFFF),
              child: Text(person.initial,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 62,
                      fontWeight: FontWeight.w900)))));
  @override
  Widget build(BuildContext context) {
    final url = Uri.tryParse(person.avatarUrl ?? '');
    if (url == null ||
        url.host.isEmpty ||
        !['https', 'http'].contains(url.scheme)) {
      return fallback();
    }
    return Image.network(url.toString(),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
        loadingBuilder: (c, child, progress) =>
            progress == null ? child : fallback());
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const _Tag(this.text, this.bg, this.fg);
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
      child: Text(text,
          style:
              TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w900)));
}

class _SkillBox extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SkillBox(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: vibePanel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(90))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(value.isEmpty ? 'Оруулаагүй' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold))
      ]));
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool filled;
  const _Action(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap,
      this.filled = false});
  @override
  Widget build(BuildContext context) => Opacity(
      opacity: onTap == null ? 0.38 : 1.0,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Semantics(
            button: true,
            label: label,
            child: Material(
                color: filled ? color : vibePanel,
                shape: const CircleBorder(),
                child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onTap,
                    child: SizedBox(
                        width: 56,
                        height: 56,
                        child: Icon(icon,
                            color: filled ? vibeBg : color, size: 28))))),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: vibeMuted, fontSize: 10))
      ]));
}
