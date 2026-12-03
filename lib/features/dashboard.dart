part of 'studio.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardState();
}

class _DashboardState extends State<DashboardScreen> {
  late Future<List<dynamic>> _f = _load();
  Future<List<dynamic>> _load() =>
      Future.wait<dynamic>([Db.me(), Db.requests('accepted')]);
  @override
  Widget build(BuildContext c) => FutureBuilder<List<dynamic>>(
      future: _f,
      builder: (c, s) {
        final me = s.data?[0] as UserProfile?;
        final connections = (s.data?[1] as List<RequestItem>?)?.length;
        return VibePage(
            title:
                me == null ? 'Сайн уу, оюутан!' : 'Сайн уу, ${me.firstName}!',
            subtitle: 'Таны суралцах орон зай',
            action: IconButton.filledTonal(
                onPressed: () => _open(c, '/notifications'),
                icon: const Icon(Icons.notifications_outlined)),
            onRefresh: () async {
              setState(() => _f = _load());
              await _f;
            },
            children: [
              const OrbitHero(
                  title: 'Сур.\nХуваалц.\nӨс.',
                  eyebrow: 'SKILLMATE / 26',
                  subtitle: 'Find your skill chemistry.'),
              _gap(),
              if (s.hasError)
                _error(c, s.error, () => setState(() => _f = _load())),
              Row(children: [
                VibeMetric('${me?.offers.length ?? 0}', 'Заах'),
                const SizedBox(width: 10),
                VibeMetric('${me?.wants.length ?? 0}', 'Сурах'),
                const SizedBox(width: 10),
                VibeMetric(connections?.toString() ?? '—', 'Холболт')
              ]),
              _gap(),
              VibeTile(
                  title: 'Find your vibe',
                  subtitle: 'Swipe · MBTI · Skill chemistry',
                  icon: Icons.auto_awesome_rounded,
                  color: lime,
                  onTap: () => c.go('/discover')),
              VibeTile(
                  title: 'Personality Lab',
                  subtitle: '32 асуулт · 16 MBTI төрөл',
                  icon: Icons.psychology_outlined,
                  color: lavender,
                  onTap: () => _open(c, '/mbti')),
              _heading(c, 'Таны орон зай'),
              Row(children: [
                VibeBento(
                    title: 'Skill Feed',
                    subtitle: 'Бүтээл ба туршлага',
                    icon: Icons.dynamic_feed_rounded,
                    color: lavender,
                    onTap: () => _open(c, '/feed')),
                const SizedBox(width: 12),
                VibeBento(
                    title: 'Миний ахиц',
                    subtitle: 'XP · Level · Badge',
                    icon: Icons.emoji_events_outlined,
                    color: lime,
                    onTap: () => _open(c, '/growth'))
              ]),
              _gap(),
              Row(children: [
                VibeBento(
                    title: 'Skill Rooms',
                    subtitle: 'Хамтдаа сур',
                    icon: Icons.groups_rounded,
                    color: peach,
                    onTap: () => _open(c, '/rooms')),
                const SizedBox(width: 12),
                VibeBento(
                    title: 'Календарь',
                    subtitle: 'Сургалтын уулзалт',
                    icon: Icons.calendar_month_rounded,
                    color: const Color(0xffc9baff),
                    onTap: () => _open(c, '/calendar'))
              ]),
              _gap(),
              VibeTile(
                  title: 'Хүсэлтүүд',
                  subtitle: 'Ирсэн болон илгээсэн хүсэлт',
                  icon: Icons.swap_horiz_rounded,
                  onTap: () => _open(c, '/requests'))
            ]);
      });
}

class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});
  @override
  Widget build(BuildContext c) => VibePage(
          title: 'Шинээр нэмэх',
          subtitle: 'Create something. Grow together.',
          children: [
            const OrbitHero(
                title: 'Make it\nyours.',
                eyebrow: 'CREATE / 26',
                subtitle: 'Өөрийн чадвараа харуул.'),
            _gap(),
            VibeTile(
                title: 'Зурагтай нийтлэл',
                subtitle: 'Skill Feed-д хуваалцах',
                icon: Icons.add_photo_alternate_outlined,
                onTap: () => _open(c, '/compose')),
            VibeTile(
                title: 'Portfolio бүтээл',
                subtitle: 'Зураг, нэр, тайлбар',
                icon: Icons.collections_outlined,
                onTap: () => _open(c, '/compose?kind=portfolio')),
            VibeTile(
                title: 'Ур чадвар',
                subtitle: 'Сурна / заана',
                icon: Icons.bolt,
                onTap: () => _open(c, '/skills')),
            VibeTile(
                title: 'Skill Room үүсгэх',
                subtitle: 'Суралцах нийгэмлэг',
                icon: Icons.groups,
                onTap: () => _open(c, '/room-create')),
            VibeTile(
                title: 'Цаг товлох',
                subtitle: 'Холбогдсон хамтрагчтай',
                icon: Icons.calendar_today,
                onTap: () => _open(c, '/session-book'))
          ]);
}
