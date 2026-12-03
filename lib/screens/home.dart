import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data.dart';
import '../matching.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class _HomeData {
  final UserProfile me;
  final List<MatchResult> matches;
  final Map<String, String> cats; // ур чадвар -> ангилал
  _HomeData(this.me, this.matches, this.cats);
}

IconData _catIcon(String name) {
  switch (name) {
    case 'Хөгжим':
      return Icons.music_note_rounded;
    case 'Програмчлал':
      return Icons.code_rounded;
    case 'Хэл':
      return Icons.translate_rounded;
    case 'Дизайн':
      return Icons.palette_rounded;
    case 'Спорт':
      return Icons.sports_basketball_rounded;
    case 'Тоглоом':
      return Icons.extension_rounded;
    default:
      return Icons.auto_awesome_rounded;
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  late Future<_HomeData> _f = _load();
  final Set<String> _skipped = {};
  final _search = TextEditingController();
  String _q = '';
  String? _cat;
  String? _skill;

  Future<_HomeData> _load() async {
    final me = await Db.me();
    final cands = await Db.candidates();
    // Нийцэл 0 оноотой хүмүүсийг харуулахгүй
    final ranked = rankMatches(me, cands).where((m) => m.score > 0).toList();
    final cats =
        await Db.skillCategories().catchError((_) => <String, String>{});
    return _HomeData(me, ranked, cats);
  }

  void _reload() => setState(() => _f = _load());

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtering => _cat != null || _skill != null || _q.trim().isNotEmpty;

  void _clearFilters() => setState(() {
        _cat = null;
        _skill = null;
        _q = '';
        _search.clear();
      });

  bool _passes(MatchResult m, Map<String, String> cats) {
    final o = m.other;
    if (_skipped.contains(o.id)) return false;
    final all = {...o.offers.keys, ...o.wants.keys};
    if (_cat != null && !all.any((s) => cats[s] == _cat)) return false;
    if (_skill != null && !all.contains(_skill)) return false;
    final q = _q.trim().toLowerCase();
    if (q.isNotEmpty) {
      final hay = [
        o.fullName,
        o.university ?? '',
        o.major ?? '',
        ...all,
        ...o.hobbies
      ].join(' ').toLowerCase();
      if (!hay.contains(q)) return false;
    }
    return true;
  }

  void _skip(MatchResult m) {
    setState(() => _skipped.add(m.other.id));
    snack(context, '${m.other.fullName} алгаслаа', actionLabel: 'Буцаах',
        onAction: () {
      if (mounted) setState(() => _skipped.remove(m.other.id));
    });
  }

  Future<void> _request(UserProfile me, MatchResult m) async {
    if (me.offers.isEmpty) {
      snack(context,
          'Эхлээд "Миний ур чадвар"-аас зааж чадах ур чадвараа нэмнэ үү',
          error: true);
      context.push('/skills');
      return;
    }
    if (m.other.offers.isEmpty) {
      return snack(context, 'Энэ хэрэглэгч заах ур чадвар нэмээгүй байна',
          error: true);
    }
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SkillRequestSheet(me: me, m: m),
    );
    if (result == true) {
      if (mounted) snack(context, 'Хүсэлт илгээгдлээ');
      if (mounted) setState(() => _skipped.add(m.other.id));
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: FutureBuilder<_HomeData>(
          future: _f,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) {
              return const SkeletonList();
            }
            if (s.hasError) {
              return ErrorState(error: s.error!, onRetry: _reload);
            }
            return _body(c, s.data!);
          },
        ),
      );

  Widget _body(BuildContext context, _HomeData d) {
    // Трэнд ба ангилалын тоо (бодит өгөгдлөөс)
    final counts = <String, int>{};
    final catCounts = <String, int>{};
    for (final m in d.matches) {
      final all = {...m.other.offers.keys, ...m.other.wants.keys};
      for (final s in all) {
        counts[s] = (counts[s] ?? 0) + 1;
      }
      final mine = {
        for (final s in all)
          if (d.cats[s] != null) d.cats[s]!
      };
      for (final c in mine) {
        catCounts[c] = (catCounts[c] ?? 0) + 1;
      }
    }
    final trending = (counts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(8)
        .toList();
    final cats = catCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final list = d.matches.where((m) => _passes(m, d.cats)).toList();
    final featured = !_filtering && list.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _header(context, d),
          Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: GradientButton(
                  label: 'Swipe & Vibe',
                  icon: Icons.auto_awesome_rounded,
                  onTap: () => context.go('/discover'))),
          _searchBar(context),
          if (cats.isNotEmpty) _categoryRow(context, cats),
          _mySkills(context, d.me),
          if (trending.isNotEmpty) _trending(context, trending),
          SectionTitle(
            _filtering ? 'Үр дүн' : 'Танд тохирох хүмүүс',
            subtitle: '${list.length} хүн',
            trailing: _filtering
                ? TextButton(
                    onPressed: _clearFilters, child: const Text('Арилгах'))
                : null,
          ),
          if (list.isEmpty) SizedBox(height: 380, child: _empty(context, d)),
          for (var i = 0; i < list.length; i++)
            _personItem(context, d, list, i, featured),
        ],
      ),
    );
  }

  Widget _personItem(BuildContext context, _HomeData d, List<MatchResult> list,
      int i, bool featured) {
    final m = list[i];
    final card = PersonCard(
      m: m,
      featured: featured && i == 0,
      onSkip: () => _skip(m),
      onConnect: () => _request(d.me, m),
      onOpen: () => showProfileSheet(context, m.other,
          match: m, onConnect: () => _request(d.me, m)),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: i < 4
          ? Reveal(key: ValueKey(m.other.id), index: i, child: card)
          : card,
    );
  }

  Widget _empty(BuildContext context, _HomeData d) {
    if (d.matches.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Одоогоор санал алга',
        subtitle:
            'Ур чадвар, хобби, боломжит цагаа нэмэх тусам илүү тохирох хүмүүс олдоно.',
        action: FilledButton(
            onPressed: () => context.push('/skills'),
            child: const Text('Ур чадвар нэмэх')),
      );
    }
    if (_filtering) {
      return EmptyState(
        icon: Icons.filter_alt_off_rounded,
        title: 'Илэрц олдсонгүй',
        subtitle: 'Өөр түлхүүр үг эсвэл ангилал сонгоод үзээрэй.',
        action: OutlinedButton(
            onPressed: _clearFilters, child: const Text('Шүүлтүүр арилгах')),
      );
    }
    return EmptyState(
      icon: Icons.done_all_rounded,
      title: 'Бүх саналыг үзлээ',
      subtitle: 'Алгассан хүмүүсээ буцааж харах уу?',
      action: OutlinedButton(
          onPressed: () => setState(_skipped.clear),
          child: const Text('Буцаах')),
    );
  }

  Widget _header(BuildContext context, _HomeData d) {
    final name = d.me.firstName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name.isEmpty ? 'Сайн уу 👋' : 'Сайн уу, $name 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tDisplay.copyWith(fontSize: 26)),
            const SizedBox(height: 4),
            Text('Өнөөдөр хэнээс юу сурах вэ?',
                style: context.tSmall.copyWith(fontSize: 14)),
          ]),
        ),
        const SizedBox(width: 12),
        Pressable(
            onTap: () => context.go('/profile'),
            child: Avatar(d.me.fullName, size: 48, url: d.me.avatarUrl)),
      ]),
    );
  }

  Widget _searchBar(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: cardDeco(context, lifted: true, radius: 22),
        child: TextField(
          controller: _search,
          onChanged: (v) => setState(() => _q = v),
          style: context.tBody.copyWith(fontWeight: FontWeight.w600),
          decoration: bareInput(
            hint: 'Хүн, ур чадвар, хобби хайх',
            prefix: Icon(Icons.search_rounded, color: p.muted),
            suffix: _q.isEmpty
                ? null
                : IconButton(
                    icon: Icon(Icons.close_rounded, color: p.muted, size: 20),
                    onPressed: () => setState(() {
                      _q = '';
                      _search.clear();
                    }),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _categoryRow(BuildContext context, List<MapEntry<String, int>> cats) =>
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          height: 44,
          child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: PillChip('Бүгд',
                      icon: Icons.apps_rounded,
                      selected: _cat == null,
                      onTap: () => setState(() => _cat = null)),
                ),
                for (final c in cats)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: PillChip(c.key,
                        icon: _catIcon(c.key),
                        selected: _cat == c.key,
                        onTap: () => setState(
                            () => _cat = _cat == c.key ? null : c.key)),
                  ),
              ]),
        ),
      );

  Widget _mySkills(BuildContext context, UserProfile me) {
    final p = context.pal;
    Widget group(String title, IconData icon, Color iconColor,
            Map<String, int> skills, String type, SkillTone tone) =>
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Text(title, style: context.tLabel.copyWith(color: p.text)),
            ]),
            const SizedBox(height: 10),
            if (skills.isEmpty)
              Text('Нэмээгүй', style: context.tSmall)
            else
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final k in skills.keys.take(4))
                  SkillChip(k, tone: tone, level: me.levels['$type:$k']),
                if (skills.length > 4)
                  SkillChip('+${skills.length - 4}', tone: SkillTone.neutral),
              ]),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: cardDeco(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Миний ур чадвар', style: context.tHeading)),
            Pressable(
              onTap: () => context.push('/skills'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                    color: p.tint, borderRadius: BorderRadius.circular(100)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add_rounded, size: 16, color: p.onTint),
                  const SizedBox(width: 4),
                  Text('Нэмэх',
                      style: context.tLabel.copyWith(color: p.onTint)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            group('Би заана', Icons.school_rounded, p.onTint, me.offers,
                'offer', SkillTone.teach),
            const SizedBox(width: 14),
            group('Би сурна', Icons.auto_stories_rounded, p.mintFg, me.wants,
                'want', SkillTone.learn),
          ]),
        ]),
      ),
    );
  }

  Widget _trending(BuildContext context, List<MapEntry<String, int>> items) {
    final tints = context.pal.tints;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionTitle('Трэнд ур чадвар',
          subtitle: 'Хамгийн олон хүн заах, сурахыг хүсэж буй'),
      SizedBox(
        height: 104,
        child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _TrendTile(
                    name: items[i].key,
                    count: items[i].value,
                    tint: tints[i % tints.length],
                    selected: _skill == items[i].key,
                    onTap: () => setState(() =>
                        _skill = _skill == items[i].key ? null : items[i].key),
                  ),
                ),
            ]),
      ),
    ]);
  }
}

class _TrendTile extends StatelessWidget {
  final String name;
  final int count;
  final Tint tint;
  final bool selected;
  final VoidCallback onTap;
  const _TrendTile(
      {required this.name,
      required this.count,
      required this.tint,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : tint.fg;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: 140,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: selected ? context.accent : tint.bg,
            borderRadius: BorderRadius.circular(R.tile)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Icons.trending_up_rounded, size: 20, color: fg),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tHeading.copyWith(fontSize: 15, color: fg)),
                Text('$count хүн',
                    style: context.tSmall.copyWith(
                        color: selected
                            ? Colors.white70
                            : tint.fg.withAlpha(190))),
              ]),
            ]),
      ),
    );
  }
}

class SkillRequestSheet extends StatefulWidget {
  final UserProfile me;
  final MatchResult m;
  final String? initialMessage;
  final double? displayScore;
  const SkillRequestSheet(
      {super.key,
      required this.me,
      required this.m,
      this.initialMessage,
      this.displayScore});
  @override
  State<SkillRequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<SkillRequestSheet> {
  late String _offer = widget.m.iTeach.isNotEmpty
      ? widget.m.iTeach.first
      : widget.me.offers.keys.first;
  late String _want = widget.m.theyTeach.isNotEmpty
      ? widget.m.theyTeach.first
      : widget.m.other.offers.keys.first;
  late final _msg = TextEditingController(text: widget.initialMessage ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await Db.sendRequest(
        to: widget.m.other.id,
        offered: widget.me.offers[_offer]!,
        wanted: widget.m.other.offers[_want]!,
        message: _msg.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        snack(context, 'Илгээж чадсангүй: $e', error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final o = widget.m.other;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Avatar(o.fullName, size: 52, url: o.avatarUrl),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Холбогдох', style: context.tSmall),
                        Text(o.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tTitle.copyWith(fontSize: 20)),
                      ]),
                ),
                MatchRing(widget.displayScore ?? widget.m.score, size: 52),
              ]),
              const SizedBox(height: 22),
              Text('Би заана', style: context.tLabel),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final k in widget.me.offers.keys)
                  PillChip(k,
                      selected: _offer == k,
                      onTap: () => setState(() => _offer = k)),
              ]),
              const SizedBox(height: 18),
              Text('Би сурна', style: context.tLabel),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final k in o.offers.keys)
                  PillChip(k,
                      selected: _want == k,
                      activeColor: const Color(0xFF0B8F72),
                      onTap: () => setState(() => _want = k)),
              ]),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: p.tint, borderRadius: BorderRadius.circular(18)),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Flexible(
                      child: Text(_offer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.tHeading
                              .copyWith(color: p.onTint, fontSize: 15))),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(Icons.swap_horiz_rounded, color: p.onTint)),
                  Flexible(
                      child: Text(_want,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.tHeading
                              .copyWith(color: p.onTint, fontSize: 15))),
                ]),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _msg,
                maxLength: 200,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Мессеж (заавал биш)', alignLabelWithHint: true),
              ),
              const SizedBox(height: 12),
              GradientButton(
                  label: 'Хүсэлт илгээх',
                  icon: Icons.send_rounded,
                  loading: _busy,
                  onTap: _busy ? null : _send),
            ]),
      ),
    );
  }
}
