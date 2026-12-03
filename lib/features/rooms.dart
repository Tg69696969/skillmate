part of 'studio.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});
  @override
  State<RoomsScreen> createState() => _RoomsState();
}

class _RoomsState extends State<RoomsScreen> {
  late Future<List<Map<String, dynamic>>> f = StudioData.rooms();
  void refresh() => setState(() => f = StudioData.rooms());
  @override
  Widget build(BuildContext c) => FutureBuilder<List<Map<String, dynamic>>>(
      future: f,
      builder: (c, s) => VibePage(
              title: 'Skill Rooms',
              subtitle: 'Ижил сонирхолтой хүмүүстэй сур',
              back: true,
              action: IconButton(
                  onPressed: () async {
                    await c.push('/room-create');
                    if (mounted) refresh();
                  },
                  icon: const Icon(Icons.add_circle_outline)),
              children: [
                const OrbitHero(
                    title: 'Learn\ntogether.',
                    eyebrow: 'COMMUNITY',
                    subtitle: 'Your people. Your skills.'),
                _gap(),
                if (s.connectionState != ConnectionState.done)
                  const Center(child: CircularProgressIndicator())
                else if (s.hasError)
                  _error(c, s.error, refresh)
                else if (s.data!.isEmpty)
                  _empty(c, 'Групп алга', 'Анхны Skill Room-оо үүсгэ.')
                else
                  for (final room in s.data!)
                    VibeTile(
                        title: _s(room['title']),
                        subtitle: _s(room['description']),
                        icon: Icons.groups_rounded,
                        onTap: () =>
                            c.push('/room/${room['id']}', extra: room)),
                GradientButton(
                    label: 'Групп үүсгэх',
                    onTap: () async {
                      await c.push('/room-create');
                      if (mounted) refresh();
                    })
              ]));
}

class RoomCreateScreen extends StatefulWidget {
  const RoomCreateScreen({super.key});
  @override
  State<RoomCreateScreen> createState() => _RoomCreateState();
}

class _RoomCreateState extends State<RoomCreateScreen> {
  final title = TextEditingController(), desc = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    title.dispose();
    desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => VibePage(
          title: 'Групп үүсгэх',
          subtitle: 'Нээлттэй суралцах бүлэг',
          back: true,
          children: [
            const OrbitHero(
                title: 'Your\ncommunity.',
                eyebrow: 'ROOMS',
                subtitle: 'Start something together.'),
            _gap(),
            TextField(
                controller: title,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Нэр')),
            _gap(),
            TextField(
                controller: desc,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Тайлбар')),
            _gap(),
            GradientButton(
                label: 'Үүсгэх',
                loading: busy,
                onTap: busy
                    ? null
                    : () async {
                        if (title.text.trim().isEmpty) return;
                        setState(() => busy = true);
                        try {
                          await StudioData.createRoom(
                              title.text.trim(), desc.text.trim());
                          if (mounted) context.pop();
                        } catch (e) {
                          if (mounted) {
                            snack(context, 'Үүсгэж чадсангүй: $e', error: true);
                          }
                        } finally {
                          if (mounted) setState(() => busy = false);
                        }
                      })
          ]);
}

class RoomScreen extends StatefulWidget {
  final int id;
  final String title;
  const RoomScreen({super.key, required this.id, required this.title});
  @override
  State<RoomScreen> createState() => _RoomState();
}

class _RoomState extends State<RoomScreen> {
  final msg = TextEditingController();
  bool joined = false;
  late Future<List<Map<String, dynamic>>> f =
      StudioData.roomMessages(widget.id);
  void refresh() => setState(() => f = StudioData.roomMessages(widget.id));
  @override
  void dispose() {
    msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => FutureBuilder<List<Map<String, dynamic>>>(
      future: f,
      builder: (c, s) => VibePage(
              title: widget.title,
              subtitle: 'Skill Room · группийн чат',
              back: true,
              children: [
                if (!joined)
                  GradientButton(
                      label: 'Группт нэгдэх',
                      onTap: () =>
                          _run(c, () => StudioData.join(widget.id), () {
                            setState(() => joined = true);
                            refresh();
                          })),
                _gap(),
                if (s.hasError)
                  _error(c, s.error, refresh)
                else
                  for (final m in s.data ?? <Map<String, dynamic>>[])
                    VibeCard(child: Text(_s(m['body']), style: c.tBody)),
                TextField(
                    controller: msg,
                    maxLength: 1000,
                    decoration: const InputDecoration(labelText: 'Мессеж')),
                _gap(),
                GradientButton(
                    label: 'Илгээх',
                    onTap: !joined
                        ? null
                        : () async {
                            if (msg.text.trim().isEmpty) return;
                            await _run(
                                c,
                                () => StudioData.message(
                                    widget.id, msg.text.trim()), () {
                              msg.clear();
                              refresh();
                            });
                          }),
                TextButton(
                    onPressed: refresh, child: const Text('Дахин ачаалах'))
              ]));
}
