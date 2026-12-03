part of 'studio.dart';

class GrowthScreen extends StatelessWidget {
  const GrowthScreen({super.key});
  @override
  Widget build(BuildContext c) => FutureBuilder<List<Map<String, dynamic>>>(
      future: StudioData.sessions(),
      builder: (c, s) {
        final done =
            s.data?.where((r) => r['status'] == 'completed').length ?? 0;
        final xp = done * 100;
        final completedDays = <String>{
          for (final r in s.data ?? <Map<String, dynamic>>[])
            if (r['status'] == 'completed' && r['completed_at'] != null)
              _dateKey(DateTime.parse(_s(r['completed_at'])).toLocal())
        };
        var streak = 0;
        var day = DateTime.now();
        if (!completedDays.contains(_dateKey(day))) {
          day = DateTime(day.year, day.month, day.day - 1);
        }
        while (completedDays.contains(_dateKey(day))) {
          streak++;
          day = DateTime(day.year, day.month, day.day - 1);
        }
        final thresholds = [
          0,
          200,
          500,
          1000,
          2000,
          3500,
          5500,
          8000,
          12000,
          18000
        ];
        final names = [
          'Beginner',
          'Explorer',
          'Learner',
          'Collaborator',
          'Specialist',
          'Mentor',
          'Expert',
          'Master',
          'Legend',
          'Champion'
        ];
        var level = 0;
        for (var i = 0; i < thresholds.length; i++) {
          if (xp >= thresholds[i]) level = i;
        }
        final progress = level == 9
            ? 1.0
            : (xp - thresholds[level]) /
                (thresholds[level + 1] - thresholds[level]);
        return VibePage(
            title: 'Миний ахиц',
            subtitle: 'Баталгаажсан суралцах аялал',
            back: true,
            children: [
              if (s.hasError)
                _empty(c, 'Ахицын өгөгдөл байхгүй',
                    'V3 migration шаардлагатай. Доорх нь эхлэх төлөв.'),
              VibeCard(
                  color: midnight,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('YOUR LEARNING JOURNEY',
                            style: TextStyle(
                                color: lime, fontSize: 11, letterSpacing: 1.2)),
                        Text('LEVEL ${level + 1}',
                            style: c.tDisplay
                                .copyWith(color: Colors.white, fontSize: 34)),
                        Text('${names[level]} · $xp XP',
                            style: const TextStyle(color: Colors.white70)),
                        _gap(),
                        TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: progress),
                            duration: Duration(
                                milliseconds: MediaQuery.of(c).disableAnimations
                                    ? 0
                                    : 650),
                            builder: (_, v, __) => LinearProgressIndicator(
                                value: v,
                                color: lime,
                                backgroundColor: const Color(0xff39275c),
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(8))),
                        _gap(),
                        Text(
                            level == 9
                                ? 'MAX LEVEL'
                                : '${thresholds[level + 1] - xp} XP дараагийн түвшин хүртэл',
                            style: const TextStyle(color: Colors.white70))
                      ])),
              Row(children: [
                VibeMetric('$xp', 'XP'),
                const SizedBox(width: 10),
                VibeMetric('$streak', 'Streak өдөр'),
                const SizedBox(width: 10),
                VibeMetric(
                    '${done >= 50 ? 3 : done >= 5 ? 2 : done >= 1 ? 1 : 0}',
                    'Badge')
              ]),
              _heading(c, 'Achievements'),
              VibeCard(
                  child: Text(
                      '$done баталгаажсан уулзалт · $streak өдөр дараалан',
                      style: c.tHeading)),
              for (final badge in [
                ('First Step', 1, Icons.auto_awesome),
                ('Collaborator', 5, Icons.groups),
                ('Master Mentor', 50, Icons.emoji_events)
              ])
                VibeCard(
                    child: Row(children: [
                  Icon(badge.$3,
                      color: done >= badge.$2 ? c.accent : c.pal.muted,
                      size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(badge.$1, style: c.tHeading),
                        Text(
                            '${done.clamp(0, badge.$2)}/${badge.$2} баталгаажсан уулзалт',
                            style: c.tSmall),
                        LinearProgressIndicator(
                            value: (done / badge.$2).clamp(0.0, 1.0).toDouble())
                      ])),
                  if (done < badge.$2) const Icon(Icons.lock_outline)
                ])),
              VibeTile(
                  title: 'Skill Tree',
                  subtitle: 'Сурах ур чадварын зам',
                  icon: Icons.account_tree_outlined,
                  onTap: () => _open(c, '/skill-tree')),
              VibeTile(
                  title: 'XP дүрэм',
                  subtitle: 'Хоёр тал баталсан уулзалт = 100 XP',
                  icon: Icons.info_outline,
                  onTap: () => _open(c, '/xp-rules'))
            ]);
      });
}

class XpRulesScreen extends StatelessWidget {
  const XpRulesScreen({super.key});
  @override
  Widget build(BuildContext c) => VibePage(
          title: 'XP дүрэм',
          subtitle: 'Бодит үйл ажиллагаанд тулгуурлана',
          back: true,
          children: [
            _empty(c, '+100 XP',
                'Зөвхөн хоёр тал дууссаныг баталсан сургалтын уулзалт бүрд нэг удаа тооцно.'),
            _empty(c, 'Badge', '1 / 5 / 50 баталгаажсан уулзалтаар нээгдэнэ.'),
            _empty(c, 'Дараагийн шат',
                'Milestone нотолгоо, mentor, streak, бүтээлийн XP-ийн сервер талын баталгаажуулалт хараахан хэрэгжээгүй.')
          ]);
}

class SkillTreeScreen extends StatelessWidget {
  const SkillTreeScreen({super.key});
  @override
  Widget build(BuildContext c) => FutureBuilder<UserProfile>(
      future: Db.me(),
      builder: (c, s) => VibePage(
              title: 'Skill Tree',
              subtitle: 'Таны сонгосон суралцах чиглэл',
              back: true,
              children: [
                const OrbitHero(
                    title: 'Small steps.\nBig skills.',
                    eyebrow: 'ROADMAP',
                    subtitle: 'Суралцах замаа төлөвлө.'),
                _gap(),
                if (s.hasError)
                  _empty(c, 'Ачаалсангүй', 'Дахин нээнэ үү.')
                else if (s.data == null)
                  const LinearProgressIndicator()
                else
                  for (final skill in s.data!.wants.keys)
                    VibeCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(skill, style: c.tHeading),
                          _gap(),
                          const Text(
                              '○  Үндсэн ойлголт\n│\n○  Дадлага хийх\n│\n○  Бүтээлээр баталгаажуулах'),
                          Text(
                              'Ахицын нотолгоо, milestone баталгаажуулалт дараагийн хөгжүүлэлтэд.',
                              style: c.tSmall)
                        ])),
                GradientButton(
                    label: 'Ур чадвар нэмэх', onTap: () => _open(c, '/skills'))
              ]));
}
