import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

String _chatPath(RequestItem r) =>
    '/chat/${r.id}?name=${Uri.encodeComponent(r.otherName)}&other=${r.otherId}';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Сүүлийн 10 минутад тэр хүн мессеж бичсэн бол "сая идэвхтэй" гэж үзнэ.
bool _recentlyActive(Map<String, dynamic>? m) {
  if (m == null || m['sender_id'] == myId) return false;
  final t = parseTime(m['created_at']);
  return t != null && DateTime.now().difference(t).inMinutes < 10;
}

class _Chats {
  final List<RequestItem> items;
  final Map<int, Map<String, dynamic>> last;
  _Chats(this.items, this.last);
}

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
  @override
  State<ChatListScreen> createState() => _ChatListState();
}

class _ChatListState extends State<ChatListScreen> {
  _Chats? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await Db.requests('accepted');
      final last = await Db.lastMessages(items.map((r) => r.id).toList())
          .catchError((_) => <int, Map<String, dynamic>>{});
      // Сүүлийн мессежтэй чатууд эхэнд
      final sorted = [...items]..sort((a, b) {
          final ta = parseTime(last[a.id]?['created_at']);
          final tb = parseTime(last[b.id]?['created_at']);
          if (ta == null && tb == null) return 0;
          if (ta == null) return 1;
          if (tb == null) return -1;
          return tb.compareTo(ta);
        });
      if (!mounted) return;
      setState(() {
        _data = _Chats(sorted, last);
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Column(children: [
          const ScreenTitle('Чат', subtitle: 'Солилцож буй хүмүүстэйгээ ярилц'),
          Expanded(child: _content(context)),
        ]),
      );

  Widget _content(BuildContext context) {
    if (_loading) return const SkeletonList(count: 3);
    if (_error != null) {
      return ErrorState(
        error: _error!,
        onRetry: () {
          setState(() {
            _loading = true;
            _error = null;
          });
          _load();
        },
      );
    }
    final d = _data!;
    if (d.items.isEmpty) {
      return const EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Чат байхгүй байна',
        subtitle: 'Хүсэлт зөвшөөрөгдсөний дараа энд чат нээгдэнэ.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: d.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _row(context, d.items[i], d.last[d.items[i].id]),
      ),
    );
  }

  Widget _row(BuildContext context, RequestItem r, Map<String, dynamic>? m) {
    final p = context.pal;
    final t = m == null ? null : parseTime(m['created_at']);
    final mine = m != null && m['sender_id'] == myId;
    final preview = m == null
        ? 'Эхний мессежээ бичээрэй · ${r.offered} ⇄ ${r.wanted}'
        : '${mine ? 'Та: ' : ''}${m['content']}';
    return Pressable(
      scale: 0.985,
      onTap: () async {
        await context.push(_chatPath(r));
        if (mounted) _load();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDeco(context, lifted: true, radius: 22),
        child: Row(children: [
          Avatar(r.otherName, size: 54, online: _recentlyActive(m)),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(r.otherName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tHeading)),
                if (t != null) Text(fmtShort(t), style: context.tLabel),
              ]),
              const SizedBox(height: 4),
              Text(preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.tSmall
                      .copyWith(color: m == null ? p.onTint : p.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final int requestId;
  final String otherId, otherName;
  const ChatScreen(
      {super.key,
      required this.requestId,
      required this.otherId,
      required this.otherName});
  @override
  State<ChatScreen> createState() => _ChatState();
}

class _ChatState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> _stream =
      Db.messages(widget.requestId);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    _ctrl.clear();
    try {
      await Db.sendMessage(widget.requestId, t);
    } catch (e) {
      if (mounted) snack(context, 'Илгээж чадсангүй: $e', error: true);
    }
  }

  Future<void> _block() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => appDialog(
        c,
        title: '${widget.otherName}-г блоклох уу?',
        content: Text(
            'Блоклосон хэрэглэгч таны профайлыг харахгүй, мессеж илгээж чадахгүй.',
            style: c.tBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Болих')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Блоклох', style: TextStyle(color: C.error))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Db.block(widget.otherId, widget.otherName);
      if (mounted) {
        snack(context, 'Блоклолоо');
        context.pop();
      }
    } catch (e) {
      if (mounted) snack(context, 'Алдаа: $e', error: true);
    }
  }

  Future<void> _report() async {
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (c) => appDialog(
        c,
        title: 'Хэрэглэгчийг мэдээлэх',
        content: TextField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Шалтгаанаа бичнэ үү')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Болих')),
          TextButton(
              onPressed: () => Navigator.pop(c, ctrl.text.trim()),
              child: const Text('Илгээх')),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;
    try {
      await Db.report(widget.otherId, reason);
      if (mounted) snack(context, 'Мэдээлэл хүлээн авлаа. Баярлалаа.');
    } catch (e) {
      if (mounted) snack(context, 'Алдаа: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: _stream,
        builder: (c, s) {
          final data = s.data ?? const <Map<String, dynamic>>[];
          final active = _recentlyActive(data.isEmpty ? null : data.last);
          return Scaffold(
            appBar: _bar(c, active),
            body: Column(children: [
              Expanded(child: _messages(c, s)),
              _composer(c),
            ]),
          );
        },
      );

  PreferredSizeWidget _bar(BuildContext context, bool active) {
    final p = context.pal;
    return AppBar(
      backgroundColor: p.surface,
      titleSpacing: 0,
      shape: Border(bottom: BorderSide(color: p.border)),
      title: Row(children: [
        Avatar(widget.otherName, size: 42, online: active),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.otherName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tHeading),
                Text(active ? 'Сая идэвхтэй' : 'Ур чадвар солилцож байна',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tSmall.copyWith(
                        fontSize: 12, color: active ? p.mintFg : p.muted)),
              ]),
        ),
      ]),
      actions: [
        PopupMenuButton<String>(
          onSelected: (v) => v == 'block' ? _block() : _report(),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'report', child: Text('Мэдээлэх')),
            PopupMenuItem(value: 'block', child: Text('Блоклох')),
          ],
        ),
      ],
    );
  }

  Widget _starter(BuildContext context) => EmptyState(
        icon: Icons.waving_hand_rounded,
        title: 'Мессеж байхгүй',
        subtitle: 'Анхны мессежээ бичээрэй!',
        action: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final t in const ['Сайн байна уу! 👋', 'Хэзээ завтай вэ?'])
                PillChip(t, onTap: () {
                  _ctrl.text = t;
                  _send();
                }),
            ]),
      );

  String _dayLabel(DateTime t) {
    final n = DateTime.now();
    if (_sameDay(t, n)) return 'Өнөөдөр';
    if (_sameDay(t, n.subtract(const Duration(days: 1)))) return 'Өчигдөр';
    return '${t.month}-р сарын ${t.day}';
  }

  Widget _messages(
      BuildContext context, AsyncSnapshot<List<Map<String, dynamic>>> s) {
    if (s.hasError) {
      return ErrorState(error: s.error!, onRetry: () => setState(() {}));
    }
    if (!s.hasData) return const Center(child: CircularProgressIndicator());
    final msgs = s.data!.reversed.toList(); // хамгийн шинэ нь эхэнд
    if (msgs.isEmpty) return _starter(context);
    final p = context.pal;
    final maxW = math.min(MediaQuery.of(context).size.width * 0.76, 440.0);

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: msgs.length,
      itemBuilder: (_, i) {
        final m = msgs[i];
        final older = i + 1 < msgs.length ? msgs[i + 1] : null;
        final newer = i > 0 ? msgs[i - 1] : null;
        final mine = m['sender_id'] == myId;
        final t = parseTime(m['created_at']);
        final tOlder = older == null ? null : parseTime(older['created_at']);
        final tNewer = newer == null ? null : parseTime(newer['created_at']);
        final newDay = t != null &&
            (older == null || (tOlder != null && !_sameDay(t, tOlder)));
        final lastInGroup = newer == null ||
            newer['sender_id'] != m['sender_id'] ||
            (t != null &&
                tNewer != null &&
                (tNewer.difference(t).inMinutes > 8 || !_sameDay(t, tNewer)));

        final bubble = Container(
          constraints: BoxConstraints(maxWidth: maxW),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: mine ? C.brand : null,
            color: mine ? null : p.surface,
            border: mine ? null : Border.all(color: p.border),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(!mine && lastInGroup ? 6 : 20),
              bottomRight: Radius.circular(mine && lastInGroup ? 6 : 20),
            ),
          ),
          child: Text('${m['content']}',
              style: context.tBody
                  .copyWith(color: mine ? Colors.white : p.text, fontSize: 15)),
        );

        return Column(children: [
          if (newDay)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(_dayLabel(t), style: context.tLabel),
            ),
          Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: Column(
                crossAxisAlignment:
                    mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  bubble,
                  if (lastInGroup && t != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                      child: Text(fmtClock(t),
                          style: context.tLabel.copyWith(fontSize: 11)),
                    ),
                ]),
          ),
          SizedBox(height: lastInGroup ? 10 : 3),
        ]);
      },
    );
  }

  Widget _composer(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 10, 16, 10 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
          color: p.surface, border: Border(top: BorderSide(color: p.border))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
                color: p.surface2, borderRadius: BorderRadius.circular(24)),
            child: TextField(
              controller: _ctrl,
              minLines: 1,
              maxLines: 4,
              maxLength: 2000,
              onSubmitted: (_) => _send(),
              textCapitalization: TextCapitalization.sentences,
              style: context.tBody,
              decoration: bareInput(hint: 'Мессеж бичих...'),
            ),
          ),
        ),
        const SizedBox(width: 10),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _ctrl,
          builder: (_, v, __) {
            final can = v.text.trim().isNotEmpty;
            return Pressable(
              onTap: can ? _send : null,
              scale: 0.9,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: can ? C.brand : null,
                    color: can ? null : p.surface2),
                child: Icon(Icons.arrow_upward_rounded,
                    color: can ? Colors.white : p.muted),
              ),
            );
          },
        ),
      ]),
    );
  }
}
