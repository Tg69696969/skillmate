import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data.dart';
import '../../theme.dart';
import '../../ui/vibe.dart';
import '../../widgets.dart';
import 'questionnaire.dart';

const groupNames = {
  'NT': 'Сэтгэгчид · NT',
  'NF': 'Үнэт зүйл, санаа · NF',
  'SJ': 'Бүтэц, бодит байдал · SJ',
  'SP': 'Туршлага, үйлдэл · SP'
};
const groupColors = {
  'NT': Color(0xffb49aff),
  'NF': Color(0xffa6ecc8),
  'SJ': Color(0xffa3d5ff),
  'SP': Color(0xffffd39a)
};
const groupIcons = {
  'NT': Icons.auto_awesome,
  'NF': Icons.favorite_outline,
  'SJ': Icons.grid_view_rounded,
  'SP': Icons.bolt_rounded
};

class MbtiScreen extends StatefulWidget {
  final bool draft;
  final String? initial;
  const MbtiScreen({super.key, this.draft = false, this.initial});
  @override
  State<MbtiScreen> createState() => _MbtiScreenState();
}

class _MbtiScreenState extends State<MbtiScreen> {
  int _stage = 0, _index = 0;
  String? _selected;
  bool _loading = false, _saving = false;
  String? _error;
  List<int?> _answers = List<int?>.filled(personalityQuestions.length, null);
  PersonalityResult? _result;
  List<String?> _letters = List<String?>.filled(4, null);

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
    if (!widget.draft) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final row = await Db.myRow();
      if (mounted) {
        setState(
            () => _selected = findPersonality(row['mbti'] as String?)?.code);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Профайл ачаалсангүй. Дахин оролдоно уу.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save(String code) async {
    if (_saving || findPersonality(code) == null) return;
    if (widget.draft) {
      context.pop(code);
      return;
    }
    setState(() => _saving = true);
    try {
      await Db.updateProfile({'mbti': code});
      if (!mounted) return;
      snack(context, '$code профайлд хадгалагдлаа');
      if (context.canPop()) {
        context.pop(code);
      } else {
        context.go('/profile');
      }
    } catch (_) {
      if (mounted) {
        snack(context, 'Хадгалж чадсангүй. Дахин оролдоно уу.', error: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _start() => setState(() {
        _answers = List<int?>.filled(personalityQuestions.length, null);
        _index = 0;
        _result = null;
        _stage = 1;
      });

  void _next() {
    if (_answers[_index] == null) return;
    if (_index < personalityQuestions.length - 1) {
      setState(() => _index++);
      return;
    }
    final result = scorePersonality(_answers);
    setState(() {
      _result = result;
      _letters = List.generate(
          4, (i) => result.scores[i] == 0 ? null : result.suggested[i]);
      _stage = 2;
    });
  }

  Future<void> _source(String url) async {
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.platformDefault)) {
        return;
      }
    } catch (_) {/* Show a readable fallback. */}
    if (mounted) snack(context, 'Холбоос нээж чадсангүй: $url', error: true);
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _saving
                ? null
                : () {
                    if (_stage != 0) {
                      setState(() => _stage = 0);
                    } else if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/profile');
                    }
                  }),
        title: const Text('Personality Lab'),
      ),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    TextButton(
                        onPressed: _load, child: const Text('Дахин оролдох'))
                  ]))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: [
                      AnimatedSwitcher(
                          duration: duration,
                          child: KeyedSubtree(
                              key: ValueKey('$_stage-$_index'),
                              child: _stage == 0
                                  ? _home()
                                  : _stage == 1
                                      ? _quiz()
                                      : _results()))
                    ],
                  ),
      ))),
    );
  }

  Widget _home() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const OrbitHero(
            title: 'Find your\ninner vibe.',
            eyebrow: 'PERSONALITY LAB / 33',
            subtitle: '16 төрлийн өөрийгөө таних аялал',
            height: 190),
        const SizedBox(height: 16),
        if (findPersonality(_selected) != null)
          _typeBanner(findPersonality(_selected)!),
        VibeCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Өөрийн төрлөө нээ', style: context.tTitle),
          const SizedBox(height: 8),
          Text(
              '32 асуулт · 4 хэмжүүр · ойролцоогоор 5–8 минут. Зөв, буруу хариулт байхгүй.',
              style: context.tBody),
          const SizedBox(height: 14),
          GradientButton(
              label: 'Асуулга эхлүүлэх',
              icon: Icons.auto_awesome,
              onTap: _start),
        ])),
        Text('Төрлөө мэддэг үү?', style: context.tTitle),
        const SizedBox(height: 8),
        Text('16 төрлөөс өөрт тохирохыг сонгоно уу.', style: context.tSmall),
        for (final group in groupNames.keys) ...[
          const SizedBox(height: 20),
          Text(groupNames[group]!, style: context.tHeading),
          const SizedBox(height: 10),
          for (var i = 0; i < 4; i += 2)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: _typeCard(personalityTypes
                      .where((t) => t.group == group)
                      .elementAt(i))),
              const SizedBox(width: 10),
              Expanded(
                  child: _typeCard(personalityTypes
                      .where((t) => t.group == group)
                      .elementAt(i + 1))),
            ]),
        ],
        const SizedBox(height: 12),
        if (findPersonality(_selected) != null)
          GradientButton(
              label: '$_selected · Хадгалах',
              icon: Icons.check,
              loading: _saving,
              onTap: _saving ? null : () => _save(_selected!)),
        const SizedBox(height: 12),
        _disclaimer(),
      ]);

  Widget _typeBanner(PersonalityType type) => VibeCard(
      color: groupColors[type.group],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(groupIcons[type.group], color: midnight, size: 34),
          const SizedBox(width: 12),
          Expanded(
              child: Text('${type.code} · ${type.label}',
                  style: context.tTitle.copyWith(color: midnight)))
        ]),
        const SizedBox(height: 8),
        Text(type.prompt, style: const TextStyle(color: midnight, height: 1.5)),
      ]));

  Widget _typeCard(PersonalityType type) {
    final active = _selected == type.code;
    final color = groupColors[type.group]!;
    return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
            selected: active,
            button: true,
            child: Material(
              color: color,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: _saving
                      ? null
                      : () => setState(() => _selected = type.code),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 118),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: active ? midnight : Colors.transparent,
                            width: 3)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(groupIcons[type.group], color: midnight),
                            const Spacer(),
                            if (active)
                              const Icon(Icons.check_circle, color: midnight)
                          ]),
                          const SizedBox(height: 8),
                          Text(type.code,
                              style: const TextStyle(
                                  color: midnight,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 24)),
                          Text(type.label,
                              style: const TextStyle(
                                  color: midnight, fontSize: 12))
                        ]),
                  )),
            )));
  }

  Widget _quiz() {
    final q = personalityQuestions[_index];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text('АСУУЛТ ${_index + 1} / ${personalityQuestions.length}',
            style: context.tLabel),
        const Spacer(),
        Text('${((_index + 1) / personalityQuestions.length * 100).round()}%',
            style: context.tLabel)
      ]),
      const SizedBox(height: 10),
      LinearProgressIndicator(
          value: (_index + 1) / personalityQuestions.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8)),
      const SizedBox(height: 22),
      VibeCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(axisTitles[q.axis],
            style: context.tLabel.copyWith(color: context.accent)),
        const SizedBox(height: 12),
        Text(q.text, style: context.tTitle.copyWith(height: 1.35)),
        const SizedBox(height: 12),
        Text('Өөрт тань ердийн үед хэр нийцдэг вэ?', style: context.tSmall)
      ])),
      for (var i = 4; i >= 0; i--)
        Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
                color: context.pal.surface,
                borderRadius: BorderRadius.circular(18),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                          color: _answers[_index] == i
                              ? context.accent
                              : context.pal.border,
                          width: _answers[_index] == i ? 2 : 1)),
                  leading: Icon(
                      _answers[_index] == i
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: _answers[_index] == i
                          ? context.accent
                          : context.pal.muted),
                  title: Text(responseLabels[i]),
                  onTap: () => setState(() => _answers[_index] = i),
                ))),
      const SizedBox(height: 12),
      Row(children: [
        OutlinedButton(
            onPressed: _index == 0 ? null : () => setState(() => _index--),
            child: const Text('Өмнөх')),
        const SizedBox(width: 12),
        Expanded(
            child: GradientButton(
                label: _index == personalityQuestions.length - 1
                    ? 'Үр дүн үзэх'
                    : 'Дараах',
                icon: Icons.arrow_forward,
                onTap: _answers[_index] == null ? null : _next))
      ]),
    ]);
  }

  Widget _results() {
    final r = _result!;
    final code = _letters.map((v) => v ?? '?').join();
    final type = findPersonality(code);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const OrbitHero(
          title: 'Your vibe\nrevealed.',
          eyebrow: 'SELF-REFLECTION RESULT',
          subtitle: 'Өөрийгөө таних нэг шинэ өнцөг'),
      const SizedBox(height: 16),
      if (type != null)
        _typeBanner(type)
      else
        VibeCard(
            child: Text(
                'Санал болгож буй төрөл: $code. Тэнцсэн хэмжүүрийг өөрөө сонгоно уу.',
                style: context.tTitle)),
      Text('Хариултын хандлага', style: context.tTitle),
      const SizedBox(height: 8),
      Text(
          'Хувь нь энэ асуулгын хариултын чиглэлийг илэрхийлнэ. Магадлал, чадвар, албан ёсны MBTI оноо биш.',
          style: context.tSmall),
      const SizedBox(height: 12),
      for (var i = 0; i < 4; i++)
        VibeCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(axisTitles[i], style: context.tHeading),
          const SizedBox(height: 8),
          Row(children: [
            Text('${axisPairs[i][0]} ${r.firstShare(i)}%'),
            const Spacer(),
            Text('${100 - r.firstShare(i)}% ${axisPairs[i][1]}')
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(
              value: r.firstShare(i) / 100,
              minHeight: 9,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: context.pal.surface2),
          if (r.close(i)) ...[
            const SizedBox(height: 8),
            Text('Ойролцоо хариулттай. Өөрт тохирох талыг сонгоорой.',
                style: context.tSmall)
          ],
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final letter in axisPairs[i].split(''))
              ChoiceChip(
                  label: Text(letter),
                  selected: _letters[i] == letter,
                  onSelected: _saving
                      ? null
                      : (_) => setState(() => _letters[i] = letter))
          ]),
        ])),
      GradientButton(
          label: 'Профайлд $code хадгалах',
          icon: Icons.check_rounded,
          loading: _saving,
          onTap: type == null || _saving ? null : () => _save(code)),
      TextButton(
          onPressed: _saving ? null : () => setState(() => _stage = 0),
          child: const Text('16 төрлөөс өөрөө сонгох')),
      TextButton(
          onPressed: _saving ? null : _start,
          child: const Text('Дахин бөглөх')),
      _disclaimer(),
    ]);
  }

  Widget _disclaimer() => VibeCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Эх сурвалж ба нууцлал', style: context.tHeading),
        const SizedBox(height: 8),
        Text(
            'Энэ бол SkillMate-ийн албан бус, баталгаажуулаагүй өөрийгөө таних асуулга. Myers-Briggs Foundation-ийн 4 хэмжүүрийн тайлбараас санаа авсан. Асуултын хариулт серверт илгээгдэхгүй. Зөвшөөрсөн 4 үсэгтэй төрөл л профайлд хадгалагдана. Нийтэд харуулах эсэхийг Тохиргоо хэсгээс удирдана.',
            style: context.tSmall),
        TextButton(
            onPressed: () => _source(
                'https://www.myersbriggs.org/my-mbti-personality-type/the-mbti-preferences/'),
            child: const Text('Myers-Briggs · 4 хэмжүүр')),
        TextButton(
            onPressed: () => _source(
                'https://www.myersbriggs.org/my-mbti-personality-type/take-the-mbti-instrument/home.htm'),
            child: const Text('Албан ёсны MBTI үнэлгээ')),
      ]));
}
