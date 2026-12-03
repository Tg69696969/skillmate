import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data.dart';
import '../matching.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'match_reveal.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});
  @override
  Widget build(BuildContext context) => const SafeArea(
        bottom: false,
        child: DefaultTabController(
          length: 2,
          child: Column(children: [
            ScreenTitle('Хүсэлтүүд', subtitle: 'Ур чадвар солилцох саналууд'),
            SegTabBar(tabs: ['Ирсэн', 'Илгээсэн']),
            SizedBox(height: 14),
            Expanded(
                child: TabBarView(children: [
              _RequestList(incoming: true),
              _RequestList(incoming: false)
            ])),
          ]),
        ),
      );
}

class _RequestList extends StatefulWidget {
  final bool incoming;
  const _RequestList({required this.incoming});
  @override
  State<_RequestList> createState() => _RequestListState();
}

class _RequestListState extends State<_RequestList>
    with AutomaticKeepAliveClientMixin {
  late Future<List<RequestItem>> _f =
      Db.requests(widget.incoming ? 'incoming' : 'outgoing');
  @override
  bool get wantKeepAlive => true;

  void _reload() => setState(
      () => _f = Db.requests(widget.incoming ? 'incoming' : 'outgoing'));

  void _openChat(RequestItem r) => context.push(
      '/chat/${r.id}?name=${Uri.encodeComponent(r.otherName)}&other=${r.otherId}');

  Future<void> _respond(RequestItem r, String status) async {
    try {
      await Db.respond(r.id, status);
      if (!mounted) return;
      _reload();
      if (status == 'accepted') {
        final accepted = await Db.requests('accepted');
        if (!mounted) return;
        if (!accepted.any((item) => item.id == r.id)) {
          snack(context,
              'Зөвшөөрсөн төлөв баталгаажаагүй байна. Дахин ачаална уу.',
              error: true);
          return;
        }
        final startChat = await showMatchReveal(
            context, accepted.firstWhere((item) => item.id == r.id));
        if (mounted && startChat == true) _openChat(r);
      }
    } catch (e) {
      if (mounted) snack(context, 'Алдаа: $e', error: true);
    }
  }

  /// Илгээгчийн профайлыг нийцлийн оноотой нь хамт урьдчилан харуулна
  Future<void> _preview(RequestItem r) async {
    try {
      final other = await Db.profile(r.otherId);
      final me = await Db.me();
      if (!mounted) return;
      showProfileSheet(context, other, match: computeMatch(me, other));
    } catch (e) {
      if (mounted) snack(context, 'Профайл нээж чадсангүй: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<RequestItem>>(
      future: _f,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return const SkeletonList(count: 3);
        }
        if (s.hasError) return ErrorState(error: s.error!, onRetry: _reload);
        final items = s.data!;
        if (items.isEmpty) {
          return EmptyState(
            icon: Icons.inbox_rounded,
            title: widget.incoming
                ? 'Ирсэн хүсэлт байхгүй байна'
                : 'Илгээсэн хүсэлт байхгүй байна',
            subtitle: 'Тохирох хүнээ олоод анхны хүсэлтээ илгээгээрэй.',
            action: FilledButton(
                onPressed: () => context.go('/discover'),
                child: const Text('Санал болгох хүмүүсийг үзэх')),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, i) {
              final card = _card(context, items[i]);
              return i < 4
                  ? Reveal(key: ValueKey(items[i].id), index: i, child: card)
                  : card;
            },
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context, RequestItem r) {
    final p = context.pal;
    // r.offered = илгээгчийн заах, r.wanted = илгээгчийн сурах
    final theyTeach = r.incoming ? r.offered : r.wanted;
    final iTeach = r.incoming ? r.wanted : r.offered;
    final hasMsg = r.message != null && r.message!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(context, lifted: true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Pressable(
              onTap: () => _preview(r),
              scale: 0.98,
              child: Row(children: [
                Avatar(r.otherName, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.otherName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tHeading),
                        const SizedBox(height: 2),
                        Text(
                            r.incoming
                                ? 'Тантай солилцохыг хүсэж байна'
                                : 'Таны илгээсэн хүсэлт',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tSmall),
                      ]),
                ),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          StatusPill(r.status, incoming: r.incoming),
        ]),
        const SizedBox(height: 14),
        SwapPanel(
          leftLabel: 'Тэр заана',
          rightLabel: 'Та заана',
          left: [theyTeach],
          right: [iTeach],
          leftTone: SkillTone.learn,
          rightTone: SkillTone.teach,
        ),
        if (hasMsg)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.surface2,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.format_quote_rounded, size: 18, color: p.muted),
              const SizedBox(width: 6),
              Expanded(child: Text(r.message!.trim(), style: context.tBody)),
            ]),
          ),
        if (r.incoming && r.status == 'pending') ...[
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => _respond(r, 'declined'),
                    child: const Text('Татгалзах'))),
            const SizedBox(width: 12),
            Expanded(
                child: GradientButton(
                    label: 'Зөвшөөрөх',
                    icon: Icons.check_rounded,
                    onTap: () => _respond(r, 'accepted'))),
          ]),
        ],
        if (r.status == 'accepted') ...[
          const SizedBox(height: 14),
          GradientButton(
              label: 'Чат нээх',
              icon: Icons.chat_bubble_rounded,
              onTap: () => _openChat(r)),
          if (!r.incoming)
            TextButton.icon(
                onPressed: () async {
                  final startChat = await showMatchReveal(context, r);
                  if (mounted && startChat == true) _openChat(r);
                },
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Skill Match үзэх')),
        ],
      ]),
    );
  }
}
