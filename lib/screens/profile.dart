import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import '../ui/vibe.dart';
import '../features/media.dart';
import '../features/mbti/questionnaire.dart';

// ======================= Миний профайл =======================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileState();
}

class _ProfileState extends State<ProfileScreen> {
  late Future<UserProfile> _f = Db.me();

  Future<void> _go(String path) async {
    await context.push(path);
    if (mounted) setState(() => _f = Db.me());
  }

  Widget _stat(BuildContext context, String n, String l) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: cardDeco(context),
          child: Column(children: [
            Text(n, style: context.tTitle.copyWith(color: context.accent)),
            const SizedBox(height: 2),
            Text(l, style: context.tLabel),
          ]),
        ),
      );

  Widget _tile(
          BuildContext context, IconData icon, String label, String path) =>
      Expanded(
        child: Pressable(
          onTap: () => _go(path),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: cardDeco(context),
            child: Column(children: [
              Icon(icon, color: context.accent),
              const SizedBox(height: 6),
              Text(label,
                  style: context.tLabel.copyWith(color: context.pal.text)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => FutureBuilder<UserProfile>(
        future: _f,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return SafeArea(
                child: ErrorState(
                    error: s.error!,
                    onRetry: () => setState(() => _f = Db.me())));
          }
          final p = s.data!;
          return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                    padding: EdgeInsets.fromLTRB(
                        24, MediaQuery.of(context).padding.top + 20, 24, 0),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Миний профайл', style: context.tDisplay),
                          const SizedBox(height: 6),
                          Text('Ур чадвар · бүтээл · амжилт',
                              style: context.tSmall),
                          const SizedBox(height: 18),
                          Stack(children: [
                            const OrbitHero(
                                title: '',
                                eyebrow: 'YOUR VIBE',
                                subtitle: 'SKILLMATE / 26',
                                height: 165),
                            Positioned(
                                left: 14,
                                bottom: 12,
                                child: Avatar(p.fullName,
                                    size: 78, url: p.avatarUrl, ring: true)),
                            Positioned(
                                right: 10,
                                top: 10,
                                child: IconButton.filled(
                                    onPressed: () => _go('/profile/edit'),
                                    icon:
                                        const Icon(Icons.camera_alt_outlined)))
                          ]),
                          const SizedBox(height: 14),
                          Text(p.fullName, style: context.tTitle),
                          Text(p.subtitle, style: context.tSmall),
                          if (p.mbti != null)
                            Text(p.mbti!, style: context.tLabel),
                          if (p.bio != null) Text(p.bio!, style: context.tBody)
                        ])),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(children: [
                    Row(children: [
                      _stat(context, '${p.offers.length}', 'Заана'),
                      const SizedBox(width: 10),
                      _stat(context, '${p.wants.length}', 'Сурна'),
                      const SizedBox(width: 10),
                      _stat(context, '${p.hobbies.length}', 'Хобби'),
                    ]),
                    const SizedBox(height: 14),
                    GradientButton(
                        label: 'Профайл засах',
                        icon: Icons.edit_rounded,
                        onTap: () => _go('/profile/edit')),
                    const SizedBox(height: 10),
                    Row(children: [
                      _tile(context, Icons.bolt_rounded, 'Миний ур чадвар',
                          '/skills'),
                      const SizedBox(width: 10),
                      _tile(context, Icons.settings_rounded, 'Тохиргоо',
                          '/settings'),
                    ]),
                    const SizedBox(height: 18),
                    VibeTile(
                        title: 'Personality Lab · MBTI',
                        subtitle: p.mbti == null
                            ? '32 асуулт · 16 төрөл'
                            : '${p.mbti} · Өөрийн төрлөө таних',
                        icon: Icons.psychology_outlined,
                        color: lavender,
                        onTap: () => _go('/mbti')),
                    VibeTile(
                        title: 'Миний бүтээлүүд',
                        subtitle: 'Portfolio / зураг',
                        icon: Icons.collections_outlined,
                        onTap: () => _go('/portfolio')),
                    VibeTile(
                        title: 'XP & Achievement',
                        subtitle: 'Level · Badge · Skill Tree',
                        icon: Icons.emoji_events_outlined,
                        onTap: () => _go('/growth')),
                    VibeTile(
                        title: 'Theme & appearance',
                        subtitle: 'Light / Dark / Custom',
                        icon: Icons.palette_outlined,
                        onTap: () => _go('/appearance')),
                    ProfileSections(p: p),
                  ]),
                ),
              ]);
        },
      );
}

// ======================= Профайл засах =======================
class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});
  @override
  State<ProfileEditScreen> createState() => _ProfileEditState();
}

class _ProfileEditState extends State<ProfileEditScreen> {
  final _name = TextEditingController(),
      _uni = TextEditingController(),
      _major = TextEditingController();
  final _year = TextEditingController(),
      _bio = TextEditingController(),
      _values = TextEditingController();
  final _loc = TextEditingController();
  String? _mbti;
  String? _avatarUrl;
  Set<int> _hobbyIds = {};
  Set<String> _slots = {};
  List<Map<String, dynamic>> _hobbies = [];
  bool _loading = true, _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _uni, _major, _year, _bio, _values, _loc]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final me = await Db.me();
      final row = await Db.myRow();
      _hobbies = await Db.catalogHobbies();
      _hobbyIds = await Db.myHobbyIds();
      _name.text = me.fullName;
      _uni.text = row['university'] ?? '';
      _major.text = me.major ?? '';
      _year.text = me.year?.toString() ?? '';
      _bio.text = me.bio ?? '';
      _loc.text = row['location'] ?? '';
      _avatarUrl = me.avatarUrl;
      _values.text = me.values.join(', ');
      _mbti = me.mbti;
      _slots = {...me.slots};
    } catch (e) {
      if (mounted) snack(context, 'Ачаалж чадсангүй: $e', error: true);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2) {
      return snack(context, 'Нэрээ оруулна уу', error: true);
    }
    final year =
        _year.text.trim().isEmpty ? null : int.tryParse(_year.text.trim());
    if (year != null && (year < 1 || year > 8)) {
      return snack(context, 'Курс 1-8 хооронд байна', error: true);
    }
    setState(() => _saving = true);
    try {
      await Db.updateProfile({
        'full_name': _name.text.trim(),
        'university': _uni.text.trim().isEmpty ? null : _uni.text.trim(),
        'major': _major.text.trim().isEmpty ? null : _major.text.trim(),
        'year': year,
        'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
        'location': _loc.text.trim().isEmpty ? null : _loc.text.trim(),
        'mbti': _mbti,
        'avatar_url': _avatarUrl,
        'values_list': _values.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      });
      await Db.setHobbies(_hobbyIds);
      await Db.setAvailability(_slots);
      if (mounted) {
        snack(context, 'Хадгаллаа');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        snack(context, 'Хадгалж чадсангүй: $e', error: true);
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: AppBar(title: const Text('Профайл засах')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                  Center(
                      child: Avatar(_name.text,
                          size: 92, url: _avatarUrl, ring: true)),
                  Center(
                      child: TextButton.icon(
                          onPressed: () async {
                            try {
                              final url = await confirmAndUploadPhoto(context);
                              if (mounted && url != null) {
                                setState(() => _avatarUrl = url);
                              }
                            } catch (e) {
                              if (mounted) {
                                snack(context, 'Зураг оруулахад алдаа: $e',
                                    error: true);
                              }
                            }
                          },
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: const Text('Профайл зураг сонгох'))),
                  const SizedBox(height: 18),
                  InfoCard(
                    title: 'Үндсэн мэдээлэл',
                    icon: Icons.person_rounded,
                    child: Column(children: [
                      TextField(
                          controller: _name,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(labelText: 'Нэр')),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _uni,
                          decoration:
                              const InputDecoration(labelText: 'Сургууль')),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _major,
                          decoration:
                              const InputDecoration(labelText: 'Мэргэжил')),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _year,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Курс (1-8)')),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _loc,
                          decoration: const InputDecoration(
                              labelText: 'Байршил (жишээ: Улаанбаатар)',
                              prefixIcon: Icon(Icons.place_outlined))),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _bio,
                          maxLines: 3,
                          maxLength: 200,
                          decoration:
                              const InputDecoration(labelText: 'Өөрийн тухай')),
                    ]),
                  ),
                  InfoCard(
                    title: 'Хобби, сонирхол',
                    icon: Icons.favorite_rounded,
                    child: Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final h in _hobbies)
                        PillChip(
                          h['name'],
                          selected: _hobbyIds.contains(h['id']),
                          onTap: () => setState(() =>
                              _hobbyIds.contains(h['id'])
                                  ? _hobbyIds.remove(h['id'])
                                  : _hobbyIds.add(h['id'])),
                        ),
                    ]),
                  ),
                  InfoCard(
                    title: 'Боломжит цаг',
                    icon: Icons.event_available_rounded,
                    child: AvailabilityGrid(
                      selected: _slots,
                      onToggle: (k) => setState(() => _slots.contains(k)
                          ? _slots.remove(k)
                          : _slots.add(k)),
                    ),
                  ),
                  InfoCard(
                    title: 'Нэмэлт',
                    icon: Icons.tune_rounded,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MBTI (заавал биш)',
                              style: context.tLabel.copyWith(color: p.text)),
                          const SizedBox(height: 8),
                          VibeTile(
                              title: _mbti ?? 'Төрлөө тодорхойлох',
                              subtitle: findPersonality(_mbti)?.label ??
                                  '32 асуулт эсвэл 16 төрлөөс сонгох',
                              icon: Icons.psychology_outlined,
                              color: lavender,
                              onTap: () async {
                                final chosen = await context.push<String>(
                                    '/mbti?draft=1',
                                    extra: _mbti);
                                if (mounted && chosen != null) {
                                  setState(() => _mbti = chosen);
                                }
                              }),
                          if (_mbti != null)
                            TextButton(
                                onPressed: () => setState(() => _mbti = null),
                                child: const Text('MBTI-г арилгах')),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                                'MBTI нь шинжлэх ухаанаар батлагдсан нийцлийн хэмжүүр биш, зөвхөн нэмэлт сонирхол.',
                                style: context.tSmall.copyWith(fontSize: 12)),
                          ),
                          const SizedBox(height: 18),
                          Text('Үнэт зүйлс (заавал биш, таслалаар тусгаарла)',
                              style: context.tLabel.copyWith(color: p.text)),
                          const SizedBox(height: 8),
                          TextField(
                              controller: _values,
                              decoration: const InputDecoration(
                                  hintText: 'үнэнч байдал, өсөлт, найрсаг')),
                        ]),
                  ),
                  const SizedBox(height: 6),
                  GradientButton(
                      label: 'Хадгалах',
                      icon: Icons.check_rounded,
                      loading: _saving,
                      onTap: _saving ? null : _save),
                ]),
    );
  }
}

// ======================= Миний ур чадвар (CRUD) =======================
class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});
  @override
  State<SkillsScreen> createState() => _SkillsState();
}

class _SkillsState extends State<SkillsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));
  int _rev = 0; // жагсаалтыг дахин ачаалах тоолуур

  String get _type => _tab.index == 0 ? 'offer' : 'want';

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddSkillSheet(type: _type),
    );
    if (done == true) setState(() => _rev++);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Миний ур чадвар')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _add,
          backgroundColor: C.primary,
          foregroundColor: Colors.white,
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Ур чадвар нэмэх'),
        ),
        body: Column(children: [
          const SizedBox(height: 6),
          SegTabBar(controller: _tab, tabs: const ['Заана', 'Сурна']),
          const SizedBox(height: 14),
          Expanded(
            child: TabBarView(controller: _tab, children: [
              _SkillList(
                  key: ValueKey('offer$_rev'),
                  type: 'offer',
                  onChanged: () => setState(() => _rev++)),
              _SkillList(
                  key: ValueKey('want$_rev'),
                  type: 'want',
                  onChanged: () => setState(() => _rev++)),
            ]),
          ),
        ]),
      );
}

class _SkillList extends StatelessWidget {
  final String type;
  final VoidCallback onChanged;
  const _SkillList({super.key, required this.type, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fg = type == 'offer' ? p.onTint : p.mintFg;
    final bg = type == 'offer' ? p.tint : p.mintBg;
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: Db.mySkills(type),
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) return ErrorState(error: s.error!, onRetry: onChanged);
        final rows = s.data!;
        if (rows.isEmpty) {
          return EmptyState(
            icon: Icons.lightbulb_outline_rounded,
            title: type == 'offer'
                ? 'Заах ур чадвар нэмээгүй байна'
                : 'Сурахыг хүссэн ур чадвар нэмээгүй байна',
            subtitle: 'Доорх товчоор нэмээрэй.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          itemCount: rows.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final r = rows[i];
            final level = (r['level'] ?? 'beginner') as String;
            return Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
              decoration: cardDeco(context),
              child: Row(children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                      color: bg, borderRadius: BorderRadius.circular(13)),
                  child: Icon(
                      type == 'offer'
                          ? Icons.school_rounded
                          : Icons.auto_stories_rounded,
                      size: 19,
                      color: fg),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(r['skills']['name'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tHeading)),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    await Db.setSkillLevel(r['id'], v);
                    onChanged();
                  },
                  itemBuilder: (_) => [
                    for (final l in levelNames.entries)
                      PopupMenuItem<String>(
                        value: l.key,
                        child: Row(children: [
                          LevelDots(l.key, color: context.accent),
                          const SizedBox(width: 10),
                          Text(l.value)
                        ]),
                      ),
                  ],
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                        color: bg, borderRadius: BorderRadius.circular(100)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      LevelDots(level, color: fg),
                      const SizedBox(width: 6),
                      Text(levelNames[level] ?? level,
                          style: context.tLabel.copyWith(color: fg)),
                      Icon(Icons.expand_more_rounded, size: 16, color: fg),
                    ]),
                  ),
                ),
                IconButton(
                  icon:
                      const Icon(Icons.delete_outline_rounded, color: C.error),
                  onPressed: () async {
                    await Db.deleteUserSkill(r['id']);
                    onChanged();
                  },
                ),
              ]),
            );
          },
        );
      },
    );
  }
}

class _AddSkillSheet extends StatefulWidget {
  final String type;
  const _AddSkillSheet({required this.type});
  @override
  State<_AddSkillSheet> createState() => _AddSkillSheetState();
}

class _AddSkillSheetState extends State<_AddSkillSheet> {
  final _q = TextEditingController();
  String _level = 'beginner';
  List<Map<String, dynamic>> _all = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Db.catalogSkills().then((v) => mounted ? setState(() => _all = v) : null);
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _pick(int id) async {
    setState(() => _busy = true);
    try {
      await Db.addUserSkill(id, widget.type, _level);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        snack(context, 'Алдаа: $e', error: true);
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    try {
      await _pick(await Db.createSkill(_q.text));
    } catch (e) {
      if (mounted) {
        snack(context, 'Алдаа: $e', error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final q = _q.text.trim().toLowerCase();
    final list = _all
        .where(
            (s) => q.isEmpty || (s['name'] as String).toLowerCase().contains(q))
        .toList();
    final exact = _all.any((s) => (s['name'] as String).toLowerCase() == q);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SizedBox(
        height: 460,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              widget.type == 'offer'
                  ? 'Заах ур чадвар нэмэх'
                  : 'Сурахыг хүссэн ур чадвар нэмэх',
              style: context.tTitle.copyWith(fontSize: 20)),
          const SizedBox(height: 14),
          TextField(
            controller: _q,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Хайх эсвэл шинээр бичих'),
          ),
          const SizedBox(height: 14),
          Text('Түвшин', style: context.tLabel),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final l in levelNames.entries)
              PillChip(l.value,
                  selected: _level == l.key,
                  onTap: () => setState(() => _level = l.key)),
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(children: [
              for (final s in list)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s['name'],
                      style:
                          context.tBody.copyWith(fontWeight: FontWeight.w700)),
                  trailing:
                      Icon(Icons.add_circle_outline_rounded, color: p.muted),
                  onTap: _busy ? null : () => _pick(s['id']),
                ),
              if (q.isNotEmpty && !exact)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      Icon(Icons.add_circle_rounded, color: context.accent),
                  title: Text('“${_q.text.trim()}” шинээр нэмэх',
                      style:
                          context.tBody.copyWith(fontWeight: FontWeight.w700)),
                  onTap: _busy ? null : _create,
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ======================= Тохиргоо =======================
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsScreen> {
  late Future<Map<String, dynamic>> _f = Db.myRow();
  late Future<List<Map<String, dynamic>>> _blocked = Db.blocked();

  Future<void> _set(String key, bool v) async {
    try {
      await Db.updateProfile({key: v});
      setState(() => _f = Db.myRow());
    } catch (e) {
      if (mounted) snack(context, 'Алдаа: $e', error: true);
    }
  }

  Widget _switch(BuildContext context, Map<String, dynamic> row, String key,
          String label) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label,
            style: context.tBody.copyWith(fontWeight: FontWeight.w700)),
        value: row[key] == true,
        onChanged: (v) => _set(key, v),
      );

  Widget _card(BuildContext context, List<Widget> children) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: cardDeco(context),
        child: Column(children: children),
      );

  Widget _head(BuildContext context, String t) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(t, style: context.tHeading));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Тохиргоо')),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _f,
          builder: (c, s) {
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final row = s.data!;
            return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  _head(context, 'Нууцлал'),
                  _card(context, [
                    _switch(context, row, 'mbti_public', 'MBTI харуулах'),
                    _switch(
                        context, row, 'values_public', 'Үнэт зүйл харуулах'),
                    _switch(
                        context, row, 'show_university', 'Сургуулиа харуулах'),
                  ]),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    child: Text('Эмзэг мэдээлэл анхдагчаар бусдад харагдахгүй.',
                        style: context.tSmall),
                  ),
                  _head(context, 'Блоклосон хэрэглэгчид'),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _blocked,
                    builder: (c, b) {
                      final list = b.data ?? [];
                      if (list.isEmpty) {
                        return _card(context, [
                          ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('Блоклосон хэрэглэгч байхгүй',
                                  style:
                                      context.tSmall.copyWith(fontSize: 14))),
                        ]);
                      }
                      return _card(context, [
                        for (final x in list)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                                x['blocked_name'] == ''
                                    ? 'Хэрэглэгч'
                                    : x['blocked_name'],
                                style: context.tBody
                                    .copyWith(fontWeight: FontWeight.w700)),
                            trailing: TextButton(
                              onPressed: () async {
                                await Db.unblock(x['blocked_id']);
                                setState(() => _blocked = Db.blocked());
                              },
                              child: const Text('Блок болих'),
                            ),
                          ),
                      ]);
                    },
                  ),
                  const SizedBox(height: 24),
                  _head(context, 'Аюулгүй байдал'),
                  _card(context, [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Нууц үг солих',
                          style: context.tBody
                              .copyWith(fontWeight: FontWeight.w700)),
                      trailing: Icon(Icons.chevron_right_rounded,
                          color: context.pal.muted),
                      onTap: () async {
                        final email = sb.auth.currentUser?.email;
                        if (email == null) return;
                        try {
                          await sb.auth.resetPasswordForEmail(email);
                          if (mounted) {
                            snack(context,
                                'Нууц үг солих холбоос имэйлээр илгээлээ');
                          }
                        } catch (e) {
                          if (mounted) snack(context, 'Алдаа: $e', error: true);
                        }
                      },
                    ),
                  ]),
                  const SizedBox(height: 28),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: C.error,
                        side: BorderSide(
                            color: C.error.withAlpha(120), width: 1.4)),
                    onPressed: () async {
                      await Supabase.instance.client.auth.signOut();
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Гарах'),
                  ),
                ]);
          },
        ),
      );
}
