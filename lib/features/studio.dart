import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import '../ui/vibe.dart';
import 'studio_data.dart';
import 'appearance.dart';
import 'media.dart';
import 'video.dart';
part 'dashboard.dart';
part 'posts.dart';
part 'rooms.dart';
part 'sessions.dart';
part 'growth.dart';
part 'preferences.dart';

String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
String _s(dynamic v) => v?.toString() ?? '';
void _open(BuildContext c, String path) {
  c.push(path);
}

Widget _gap() => const SizedBox(height: 12);
Widget _heading(BuildContext c, String title) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 10),
    child: Text(title, style: c.tTitle));
Widget _empty(BuildContext c, String title, String desc) => VibeCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: c.tHeading),
      const SizedBox(height: 8),
      Text(desc, style: c.tSmall)
    ]));
Widget _error(BuildContext c, Object? error, VoidCallback retry) => VibeCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Ачаалж чадсангүй', style: c.tHeading),
      const SizedBox(height: 8),
      Text(
          'Шинэ модульд supabase/additions.sql шаардлагатай байж болно. Холболт болон эрхээ шалгана уу.',
          style: c.tSmall),
      TextButton(onPressed: retry, child: const Text('Дахин оролдох'))
    ]));
Future<void> _run(
    BuildContext c, Future<void> Function() f, VoidCallback refresh) async {
  try {
    await f();
    if (c.mounted) refresh();
  } catch (e) {
    if (c.mounted) snack(c, 'Үйлдэл амжилтгүй: $e', error: true);
  }
}
