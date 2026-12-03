import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../theme.dart';
import '../widgets.dart';
import '../ui/vibe.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        context.go('/home'); // нэвтрээгүй бол router /login руу шилжүүлнэ
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: C.hero),
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Opacity(
                opacity: v.clamp(0.0, 1.0).toDouble(),
                child: Transform.scale(scale: 0.8 + 0.2 * v, child: child),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const LogoMark(size: 96, onDark: true),
                const SizedBox(height: 22),
                Text('SkillMate',
                    style: context.tDisplay
                        .copyWith(color: Colors.white, fontSize: 34)),
                const SizedBox(height: 8),
                Text('Зааж өг. Суралц. Холбогд.',
                    style: context.tBody
                        .copyWith(color: Colors.white70, fontSize: 16)),
              ]),
            ),
          ),
        ),
      );
}

String authError(Object e) {
  final m = e is AuthException ? e.message : e.toString();
  if (m.contains('Email not confirmed')) {
    return 'Имэйлээ баталгаажуулаагүй байна. Имэйл дэх холбоос дээр дарна уу.';
  }
  if (m.contains('Invalid login credentials')) {
    return 'Имэйл эсвэл нууц үг буруу байна.';
  }
  if (m.contains('already registered')) return 'Энэ имэйл бүртгэлтэй байна.';
  if (m.contains('.edu.mn')) {
    return 'Зөвхөн их сургуулийн (.edu.mn) имэйлээр бүртгүүлнэ.';
  }
  return m;
}

/// Нэвтрэх / бүртгүүлэх дэлгэцийн нэг загвар: градиент толгой + форм
class _AuthScaffold extends StatelessWidget {
  final String title, subtitle;
  final List<Widget> children;
  const _AuthScaffold(
      {required this.title, required this.subtitle, required this.children});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: ListView(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                        children: [
                          Row(children: [
                            const LogoMark(size: 44),
                            const SizedBox(width: 10),
                            Text('skillmate.',
                                style: context.tDisplay.copyWith(fontSize: 26)),
                            const Spacer(),
                            const Icon(Icons.auto_awesome, color: lime)
                          ]),
                          const SizedBox(height: 24),
                          const OrbitHero(
                              title: 'Learn.\nConnect.\nGrow.',
                              eyebrow: 'SKILLMATE / 2026',
                              subtitle: 'Find your skill chemistry.',
                              height: 210),
                          const SizedBox(height: 28),
                          Text(title, style: context.tDisplay),
                          const SizedBox(height: 8),
                          Text(subtitle, style: context.tSmall),
                          const SizedBox(height: 24),
                          ...children,
                        ])))),
      );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final _key = GlobalKey<FormState>();
  final _email = TextEditingController(), _pass = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth
          .signInWithPassword(email: _email.text.trim(), password: _pass.text);
    } catch (e) {
      if (mounted) snack(context, authError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      return snack(context, 'Эхлээд имэйлээ бичнэ үү', error: true);
    }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      if (mounted) snack(context, 'Нууц үг сэргээх холбоос илгээлээ');
    } catch (e) {
      if (mounted) snack(context, authError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Тавтай морил',
        subtitle: 'Их сургуулийн имэйлээрээ нэвтэрнэ үү',
        children: [
          Form(
            key: _key,
            child: Column(children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                    labelText: 'Имэйл',
                    hintText: 'name@university.edu.mn',
                    prefixIcon: Icon(Icons.mail_outline_rounded)),
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Имэйл буруу байна'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pass,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Нууц үг',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Нууц үгээ оруулна уу' : null,
              ),
            ]),
          ),
          Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                  onPressed: _reset,
                  child: const Text('Нууц үгээ мартсан уу?'))),
          const SizedBox(height: 8),
          GradientButton(
              label: 'Нэвтрэх', loading: _busy, onTap: _busy ? null : _login),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Бүртгэлгүй юу?',
                style: context.tSmall.copyWith(fontSize: 14)),
            TextButton(
                onPressed: () => context.go('/register'),
                child: const Text('Бүртгүүлэх')),
          ]),
        ],
      );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterState();
}

class _RegisterState extends State<RegisterScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _pass = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final res = await Supabase.instance.client.auth.signUp(
        email: _email.text.trim(),
        password: _pass.text,
        data: {'full_name': _name.text.trim()},
      );
      if (!mounted) return;
      // Имэйл баталгаажуулалт унтраалттай үед шууд нэвтэрсэн байна: router өөрөө /home руу явуулна
      if (res.session != null) return;
      await showDialog(
        context: context,
        builder: (c) => appDialog(
          c,
          title: 'Имэйлээ баталгаажуулна уу',
          content: Text(
              '${_email.text.trim()} хаяг руу илгээсэн холбоос дээр дарж бүртгэлээ баталгаажуулсны дараа нэвтэрнэ үү.',
              style: c.tBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Ойлголоо'))
          ],
        ),
      );
      if (mounted) context.go('/login');
    } catch (e) {
      if (mounted) snack(context, authError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _AuthScaffold(
      title: 'Бүртгүүлэх',
      subtitle: 'Ур чадвараа солилцох аяллаа эхлүүл',
      children: [
        Form(
          key: _key,
          child: Column(children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Нэр',
                  prefixIcon: Icon(Icons.person_outline_rounded)),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Нэрээ оруулна уу'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  labelText: 'Их сургуулийн имэйл',
                  hintText: 'name@university.edu.mn',
                  prefixIcon: Icon(Icons.mail_outline_rounded)),
              validator: (v) => (v == null ||
                      !v.trim().toLowerCase().endsWith(allowedEmailSuffix))
                  ? 'Зөвхөн $allowedEmailSuffix имэйл зөвшөөрнө'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _pass,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Нууц үг',
                hintText: 'Дор хаяж 8 тэмдэгт',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(_obscure
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) => (v == null || v.length < 8)
                  ? 'Дор хаяж 8 тэмдэгт байна'
                  : null,
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: p.mintBg, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Icon(Icons.mark_email_read_rounded, size: 20, color: p.mintFg),
            const SizedBox(width: 10),
            Expanded(
                child: Text(
                    'Баталгаажуулах холбоос таны сургуулийн имэйлээр ирнэ.',
                    style: context.tSmall.copyWith(
                        color: p.mintFg, fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 18),
        GradientButton(
            label: 'Бүртгүүлэх',
            loading: _busy,
            onTap: _busy ? null : _register),
        const SizedBox(height: 18),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Бүртгэлтэй юу?', style: context.tSmall.copyWith(fontSize: 14)),
          TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Нэвтрэх')),
        ]),
      ],
    );
  }
}
