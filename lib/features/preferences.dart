part of 'studio.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext c) => FutureBuilder<List<RequestItem>>(
      future: Db.requests('incoming'),
      builder: (c, s) => VibePage(
              title: 'Мэдэгдэл',
              subtitle: 'Таны ирсэн хүсэлтүүд',
              back: true,
              children: [
                if (s.hasError)
                  _empty(c, 'Ачаалсангүй', 'Сүлжээгээ шалгана уу.')
                else if (s.data == null)
                  const LinearProgressIndicator()
                else if (s.data!.where((r) => r.status == 'pending').isEmpty)
                  _empty(c, 'Шинэ хүсэлт алга', 'Шинэ хүсэлт энд харагдана.')
                else
                  for (final r in s.data!.where((r) => r.status == 'pending'))
                    VibeTile(
                        title: r.otherName,
                        subtitle: 'Холбогдох хүсэлт · ${r.offered}',
                        icon: Icons.notifications_active_outlined,
                        onTap: () => _open(c, '/requests'))
              ]));
}

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});
  @override
  Widget build(BuildContext c) => ValueListenableBuilder<ThemeMode>(
      valueListenable: appearanceMode,
      builder: (c, mode, _) => VibePage(
              title: 'Theme & appearance',
              subtitle: 'Өөрийн өнгө төрх',
              back: true,
              children: [
                const OrbitHero(
                    title: 'Your vibe.\nYour style.',
                    eyebrow: 'CUSTOM THEME',
                    subtitle: 'Light / Dark / System'),
                _gap(),
                for (final m in ThemeMode.values)
                  RadioListTile<ThemeMode>(
                      value: m,
                      groupValue: mode,
                      onChanged: (v) {
                        if (v != null) setAppearance(v);
                      },
                      title: Text(m.name.toUpperCase())),
                _heading(c, 'Accent color'),
                ValueListenableBuilder<Color>(
                    valueListenable: appearanceAccent,
                    builder: (c, selected, _) => Wrap(spacing: 12, children: [
                          for (final color in [
                            const Color(0xff693de2),
                            const Color(0xff52781f),
                            const Color(0xffb64e37)
                          ])
                            ChoiceChip(
                                label: Text(color == const Color(0xff693de2)
                                    ? 'Violet'
                                    : color == const Color(0xff52781f)
                                        ? 'Lime'
                                        : 'Peach'),
                                selected: selected == color,
                                avatar: CircleAvatar(backgroundColor: color),
                                onSelected: (_) => setAccent(color))
                        ]))
              ]));
}
