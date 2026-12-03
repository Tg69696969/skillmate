part of 'studio.dart';

class PostsScreen extends StatefulWidget {
  final bool mine;
  const PostsScreen({super.key, this.mine = false});
  @override
  State<PostsScreen> createState() => _PostsState();
}

class _PostsState extends State<PostsScreen> {
  late Future<List<Map<String, dynamic>>> _f =
      StudioData.posts(mine: widget.mine);
  bool savedOnly = false;
  void _refresh() => setState(() => _f = savedOnly
      ? StudioData.savedPosts()
      : StudioData.posts(mine: widget.mine));
  @override
  Widget build(BuildContext c) => FutureBuilder<List<Map<String, dynamic>>>(
      future: _f,
      builder: (c, s) => VibePage(
              title: widget.mine ? 'Миний бүтээлүүд' : 'Skill Feed',
              subtitle: widget.mine
                  ? 'Portfolio / өөрийн хийсэн ажлууд'
                  : 'Discover · Create · Share',
              back: true,
              action: IconButton(
                  onPressed: () async {
                    await c.push(
                        widget.mine ? '/compose?kind=portfolio' : '/compose');
                    if (mounted) _refresh();
                  },
                  icon: const Icon(Icons.add_circle_outline)),
              onRefresh: () async {
                _refresh();
                try {
                  await _f;
                } catch (_) {}
              },
              children: [
                if (!widget.mine)
                  Wrap(spacing: 8, children: [
                    ChoiceChip(
                        label: const Text('Бүгд'),
                        selected: !savedOnly,
                        onSelected: (_) {
                          savedOnly = false;
                          _refresh();
                        }),
                    ChoiceChip(
                        label: const Text('Хадгалсан'),
                        selected: savedOnly,
                        onSelected: (_) {
                          savedOnly = true;
                          _refresh();
                        })
                  ]),
                _gap(),
                if (s.connectionState != ConnectionState.done)
                  const Center(child: CircularProgressIndicator())
                else if (s.hasError)
                  _error(c, s.error, _refresh)
                else if (s.data!.isEmpty)
                  _empty(c, 'Одоогоор бүтээл алга',
                      'Шинэ нийтлэл үүсгээд өөрийн сурсан зүйлээ хуваалцаарай.')
                else
                  for (final post in s.data!)
                    _PostCard(
                        key: ValueKey(post['id']),
                        post: post,
                        onDelete: _refresh),
              ]));
}

class _PostCard extends StatefulWidget {
  final Map<String, dynamic> post;
  final VoidCallback onDelete;
  const _PostCard({super.key, required this.post, required this.onDelete});
  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  int get id => widget.post['id'] as int;
  late Future<Map<String, dynamic>> stats = StudioData.engagement(id);
  late Future<UserProfile?> author = _author();
  Future<UserProfile?> _author() async {
    try {
      return await Db.profile(widget.post['author_id'] as String);
    } catch (_) {
      return null;
    }
  }

  bool busy = false;
  void refresh() => setState(() => stats = StudioData.engagement(id));
  Future<void> action(Future<void> Function() f) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await f();
      if (mounted) refresh();
    } catch (e) {
      if (mounted) snack(context, 'Үйлдэл амжилтгүй: $e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final post = widget.post;
    return VibeCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: FutureBuilder<UserProfile?>(
                future: author,
                builder: (c, s) => Row(children: [
                      Avatar(s.data?.fullName ?? 'SkillMate',
                          size: 36, url: s.data?.avatarUrl),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(s.data?.fullName ?? 'SkillMate',
                              style: c.tHeading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis))
                    ]))),
        if (post['author_id'] == myId)
          IconButton(
              tooltip: 'Устгах',
              onPressed: () async {
                final yes = await showDialog<bool>(
                    context: c,
                    builder: (d) => AlertDialog(
                            title: const Text('Бүтээл устгах уу?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(d, false),
                                  child: const Text('Үгүй')),
                              TextButton(
                                  onPressed: () => Navigator.pop(d, true),
                                  child: const Text('Устгах'))
                            ]));
                if (yes == true && c.mounted) {
                  await _run(
                      c, () => StudioData.removePost(id), widget.onDelete);
                }
              },
              icon: const Icon(Icons.delete_outline))
      ]),
      _gap(),
      if (post['media_type'] == 'video' && post['media_url'] != null)
        StudioVideo(url: post['media_url'] as String)
      else
        VibePhoto(url: post['media_url'] as String?),
      _gap(),
      Text(_s(post['title']), style: c.tHeading),
      Text(_s(post['caption']), style: c.tBody),
      _gap(),
      FutureBuilder<Map<String, dynamic>>(
          future: stats,
          builder: (c, s) {
            if (s.hasError) {
              return TextButton(
                  onPressed: refresh,
                  child: const Text('Reaction дахин ачаалах'));
            }
            if (s.data == null) return const LinearProgressIndicator();
            final r = s.data!;
            return Row(children: [
              IconButton(
                  tooltip: 'Like',
                  onPressed: busy
                      ? null
                      : () => action(
                          () => StudioData.react(id, r['liked'] != true)),
                  icon: Icon(
                      r['liked'] == true
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: r['liked'] == true
                          ? const Color(0xffff789d)
                          : c.pal.muted)),
              Text('${r['likes']}', style: c.tLabel),
              const SizedBox(width: 8),
              IconButton(
                  tooltip: 'Сэтгэгдэл',
                  onPressed: () async {
                    await c.push('/comments/$id');
                    if (mounted) refresh();
                  },
                  icon: const Icon(Icons.chat_bubble_outline)),
              Text('${r['comments']}', style: c.tLabel),
              const Spacer(),
              IconButton(
                  tooltip: 'Хадгалах',
                  onPressed: busy
                      ? null
                      : () => action(
                          () => StudioData.savePost(id, r['saved'] != true)),
                  icon: Icon(r['saved'] == true
                      ? Icons.bookmark
                      : Icons.bookmark_border))
            ]);
          }),
    ]));
  }
}

class ComposeScreen extends StatefulWidget {
  final String kind;
  const ComposeScreen({super.key, this.kind = 'feed'});
  @override
  State<ComposeScreen> createState() => _ComposeState();
}

class _ComposeState extends State<ComposeScreen> {
  final title = TextEditingController(),
      caption = TextEditingController(),
      url = TextEditingController();
  bool busy = false, video = false;
  @override
  void dispose() {
    title.dispose();
    caption.dispose();
    url.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (title.text.trim().isEmpty) {
      snack(context, 'Гарчиг оруулна уу', error: true);
      return;
    }
    final u = Uri.tryParse(url.text.trim());
    if (url.text.trim().isNotEmpty &&
        (u == null || u.scheme != 'https' || u.host.isEmpty)) {
      snack(context, 'HTTPS медиа холбоос оруулна уу', error: true);
      return;
    }
    setState(() => busy = true);
    try {
      await StudioData.post(
          title.text.trim(),
          caption.text.trim(),
          url.text.trim().isEmpty ? null : url.text.trim(),
          widget.kind == 'portfolio' ? 'portfolio' : 'feed',
          video ? 'video' : 'image');
      if (mounted) {
        snack(context, 'Хадгаллаа');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        snack(context, 'Хадгалж чадсангүй. V3 migration шалгана уу: $e',
            error: true);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pick() async {
    setState(() => busy = true);
    try {
      final photo = await confirmAndUploadPhoto(context, video: video);
      if (mounted && photo != null) setState(() => url.text = photo);
    } catch (e) {
      if (mounted) snack(context, 'Медиа оруулахад алдаа: $e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) => VibePage(
          title: widget.kind == 'portfolio' ? 'Бүтээл нэмэх' : 'Нийтлэл үүсгэх',
          subtitle: 'Медиа · нэр · тайлбар',
          back: true,
          children: [
            Wrap(spacing: 8, children: [
              ChoiceChip(
                  label: const Text('Зураг'),
                  selected: !video,
                  onSelected: busy
                      ? null
                      : (_) => setState(() {
                            video = false;
                            url.clear();
                          })),
              ChoiceChip(
                  label: const Text('Видео'),
                  selected: video,
                  onSelected: busy
                      ? null
                      : (_) => setState(() {
                            video = true;
                            url.clear();
                          }))
            ]),
            _gap(),
            if (video && url.text.trim().isNotEmpty)
              StudioVideo(key: ValueKey(url.text.trim()), url: url.text.trim())
            else
              VibePhoto(url: video ? null : url.text.trim()),
            _gap(),
            OutlinedButton.icon(
                onPressed: busy ? null : pick,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(video
                    ? 'Галерейгээс видео сонгох'
                    : 'Галерейгээс зураг сонгох')),
            _gap(),
            TextField(
                controller: url,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                    labelText: 'Медиа HTTPS холбоос',
                    prefixIcon: Icon(Icons.link))),
            _gap(),
            TextField(
                controller: title,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Гарчиг')),
            _gap(),
            TextField(
                controller: caption,
                maxLength: 1000,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Тайлбар')),
            _gap(),
            GradientButton(
                label: 'Нийтлэх', loading: busy, onTap: busy ? null : save),
            _gap(),
            Text(
                'Нийтэлсэн медиа бусад хэрэглэгчдэд харагдана. Storage дахь URL нь public байна.',
                style: c.tSmall)
          ]);
}

class CommentsScreen extends StatefulWidget {
  final int id;
  const CommentsScreen({super.key, required this.id});
  @override
  State<CommentsScreen> createState() => _CommentsState();
}

class _CommentsState extends State<CommentsScreen> {
  final ctrl = TextEditingController();
  late Future<List<Map<String, dynamic>>> f = StudioData.comments(widget.id);
  bool busy = false;
  void refresh() => setState(() => f = StudioData.comments(widget.id));
  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => FutureBuilder<List<Map<String, dynamic>>>(
      future: f,
      builder: (c, s) => VibePage(
              title: 'Сэтгэгдэл',
              subtitle: 'Бүтээлийн тухай ярилцъя',
              back: true,
              children: [
                if (s.hasError)
                  _error(c, s.error, refresh)
                else if (s.data == null)
                  const LinearProgressIndicator()
                else if (s.data!.isEmpty)
                  _empty(c, 'Сэтгэгдэл байхгүй', 'Анхны сэтгэгдлээ бичээрэй.')
                else
                  for (final r in s.data!)
                    VibeCard(child: Text(_s(r['body']), style: c.tBody)),
                TextField(
                    controller: ctrl,
                    maxLength: 500,
                    decoration:
                        const InputDecoration(labelText: 'Сэтгэгдэл бичих')),
                _gap(),
                GradientButton(
                    label: 'Илгээх',
                    loading: busy,
                    onTap: busy
                        ? null
                        : () async {
                            if (ctrl.text.trim().isEmpty) return;
                            setState(() => busy = true);
                            try {
                              await StudioData.comment(
                                  widget.id, ctrl.text.trim());
                              if (mounted) {
                                ctrl.clear();
                                refresh();
                              }
                            } catch (e) {
                              if (mounted) {
                                snack(context, 'Илгээж чадсангүй: $e',
                                    error: true);
                              }
                            } finally {
                              if (mounted) setState(() => busy = false);
                            }
                          })
              ]));
}
