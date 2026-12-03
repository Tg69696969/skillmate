part of 'studio.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarState();
}

class _CalendarState extends State<CalendarScreen> {
  DateTime month = DateTime.now();
  late Future<List<Map<String, dynamic>>> f = StudioData.sessions();
  void refresh() => setState(() => f = StudioData.sessions());
  @override
  Widget build(BuildContext c) => FutureBuilder<List<Map<String, dynamic>>>(
      future: f,
      builder: (c, s) => VibePage(
              title: 'Сургалтын календарь',
              subtitle: 'Learning sessions',
              back: true,
              action: IconButton(
                  onPressed: () async {
                    await c.push('/session-book');
                    if (mounted) refresh();
                  },
                  icon: const Icon(Icons.add)),
              children: [
                MonthGrid(
                    month: month,
                    marked: {
                      for (final r in s.data ?? <Map<String, dynamic>>[])
                        if (DateTime.tryParse(_s(r['starts_at']))
                                    ?.toLocal()
                                    .year ==
                                month.year &&
                            DateTime.tryParse(_s(r['starts_at']))
                                    ?.toLocal()
                                    .month ==
                                month.month)
                          DateTime.parse(_s(r['starts_at'])).toLocal().day
                    },
                    previous: () => setState(
                        () => month = DateTime(month.year, month.month - 1)),
                    next: () => setState(
                        () => month = DateTime(month.year, month.month + 1))),
                _gap(),
                if (s.hasError)
                  _error(c, s.error, refresh)
                else if (s.connectionState != ConnectionState.done)
                  const Center(child: CircularProgressIndicator())
                else if (s.data!.isEmpty)
                  _empty(c, 'Уулзалт байхгүй',
                      'Холбогдсон хүнтэйгээ цаг товлоорой.')
                else
                  for (final r in s.data!)
                    VibeCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(_s(r['title']), style: c.tHeading),
                          Text(
                              '${DateTime.tryParse(_s(r['starts_at']))?.toLocal().toString().substring(0, 16) ?? ''} · ${r['status']}',
                              style: c.tSmall),
                          if (r['status'] == 'proposed' &&
                              r['guest_id'] == myId)
                            Wrap(children: [
                              TextButton(
                                  onPressed: () => _run(
                                      c,
                                      () => StudioData.respondSession(
                                          r['id'] as int, 'confirmed'),
                                      refresh),
                                  child: const Text('Зөвшөөрөх')),
                              TextButton(
                                  onPressed: () => _run(
                                      c,
                                      () => StudioData.respondSession(
                                          r['id'] as int, 'cancelled'),
                                      refresh),
                                  child: const Text('Татгалзах'))
                            ]),
                          if (r['status'] == 'confirmed')
                            TextButton(
                                onPressed: () => _run(
                                    c,
                                    () => StudioData.complete(r['id'] as int),
                                    refresh),
                                child: const Text('Уулзалт дууссаныг батлах')),
                          if (r['status'] == 'completed')
                            TextButton(
                                onPressed: () => c.push('/review/${r['id']}'),
                                child: const Text('Үнэлгээ өгөх'))
                        ])),
                GradientButton(
                    label: 'Цаг товлох',
                    onTap: () async {
                      await c.push('/session-book');
                      if (mounted) refresh();
                    })
              ]));
}

class BookScreen extends StatefulWidget {
  const BookScreen({super.key});
  @override
  State<BookScreen> createState() => _BookState();
}

class _BookState extends State<BookScreen> {
  late final Future<List<RequestItem>> f = Db.requests('accepted');
  RequestItem? selected;
  final title = TextEditingController();
  DateTime? date;
  TimeOfDay? time;
  bool busy = false;
  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => FutureBuilder<List<RequestItem>>(
      future: f,
      builder: (c, s) => VibePage(
              title: 'Цаг товлох',
              subtitle: 'Хамтрагч · өдөр · цаг',
              back: true,
              children: [
                if (s.hasError)
                  _empty(c, 'Холболт ачаалсангүй', 'Дахин нээнэ үү.')
                else if (s.connectionState != ConnectionState.done)
                  const LinearProgressIndicator()
                else if (s.data!.isEmpty)
                  _empty(c, 'Хамтрагч байхгүй',
                      'Эхлээд холбогдох хүсэлтээ зөвшөөрүүлнэ үү.')
                else
                  DropdownButtonFormField<RequestItem>(
                      initialValue: selected,
                      items: s.data!
                          .map((r) => DropdownMenuItem(
                              value: r, child: Text(r.otherName)))
                          .toList(),
                      onChanged: (r) => setState(() => selected = r),
                      decoration: const InputDecoration(labelText: 'Хамтрагч')),
                _gap(),
                TextField(
                    controller: title,
                    maxLength: 100,
                    decoration: const InputDecoration(labelText: 'Сэдэв')),
                VibeTile(
                    title: date == null
                        ? 'Өдөр сонгох'
                        : '${date!.year}.${date!.month}.${date!.day}',
                    subtitle: 'Уулзах өдөр',
                    icon: Icons.calendar_today,
                    onTap: () async {
                      final d = await showDatePicker(
                          context: c,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)));
                      if (d != null && mounted) setState(() => date = d);
                    }),
                VibeTile(
                    title: time == null ? 'Цаг сонгох' : time!.format(c),
                    subtitle: 'Орон нутгийн цаг',
                    icon: Icons.schedule,
                    onTap: () async {
                      final t = await showTimePicker(
                          context: c, initialTime: TimeOfDay.now());
                      if (t != null && mounted) setState(() => time = t);
                    }),
                GradientButton(
                    label: 'Хүсэлт илгээх',
                    loading: busy,
                    onTap: selected == null ||
                            date == null ||
                            time == null ||
                            busy
                        ? null
                        : () async {
                            if (title.text.trim().isEmpty) return;
                            final start = DateTime(date!.year, date!.month,
                                date!.day, time!.hour, time!.minute);
                            if (start.isBefore(DateTime.now())) {
                              snack(c, 'Ирээдүйн цаг сонгоно уу', error: true);
                              return;
                            }
                            setState(() => busy = true);
                            try {
                              await StudioData.book(selected!.id,
                                  selected!.otherId, title.text.trim(), start);
                              if (mounted) context.pop();
                            } catch (e) {
                              if (mounted) {
                                snack(context, 'Цаг товлож чадсангүй: $e',
                                    error: true);
                              }
                            } finally {
                              if (mounted) setState(() => busy = false);
                            }
                          })
              ]));
}

class ReviewScreen extends StatefulWidget {
  final int id;
  const ReviewScreen({super.key, required this.id});
  @override
  State<ReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends State<ReviewScreen> {
  int stars = 5;
  final text = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => VibePage(
          title: 'Үнэлгээ өгөх',
          subtitle: 'Баталгаажсан уулзалт',
          back: true,
          children: [
            VibeCard(
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                        onPressed: () => setState(() => stars = i),
                        icon: Icon(
                            i <= stars
                                ? Icons.star_rounded
                                : Icons.star_outline,
                            color: const Color(0xffe5ae36),
                            size: 30))
                ])),
            TextField(
                controller: text,
                maxLength: 500,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Сэтгэгдэл')),
            _gap(),
            GradientButton(
                label: 'Үнэлгээ илгээх',
                loading: busy,
                onTap: busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        try {
                          await StudioData.review(
                              widget.id, stars, text.text.trim());
                          if (mounted) context.pop();
                        } catch (e) {
                          if (mounted) {
                            snack(context, 'Үнэлгээ хадгалсангүй: $e',
                                error: true);
                          }
                        } finally {
                          if (mounted) setState(() => busy = false);
                        }
                      })
          ]);
}
