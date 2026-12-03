import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data.dart';

/// Public profile/portfolio images. The user explicitly chooses to publish.
Future<String?> pickAndUploadPhoto({bool video = false}) async {
  final file = video
      ? await ImagePicker().pickVideo(source: ImageSource.gallery)
      : await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.length > (video ? 20 : 5) * 1024 * 1024) {
    throw StateError(video
        ? '20 MB-аас бага видео сонгоно уу'
        : '5 MB-аас бага зураг сонгоно уу');
  }
  final ext = file.name.split('.').last.toLowerCase();
  if (!(video ? ['mp4', 'webm'] : ['jpg', 'jpeg', 'png', 'webp'])
      .contains(ext)) {
    throw StateError(video
        ? 'MP4 эсвэл WEBM видео сонгоно уу'
        : 'JPG, PNG, WEBP зураг сонгоно уу');
  }
  final path = '$myId/${DateTime.now().microsecondsSinceEpoch}.$ext';
  final bucket = sb.storage.from('skillmate-media');
  await bucket.uploadBinary(path, bytes,
      fileOptions: FileOptions(
          contentType: video
              ? (ext == 'mp4' ? 'video/mp4' : 'video/webm')
              : ext == 'png'
                  ? 'image/png'
                  : ext == 'webp'
                      ? 'image/webp'
                      : 'image/jpeg'));
  return bucket.getPublicUrl(path);
}

Future<String?> confirmAndUploadPhoto(BuildContext context,
    {bool video = false}) async {
  final consent = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
              title: const Text('Зураг нийтэд харагдана'),
              content: const Text(
                  'Зураг Supabase-ийн public media storage-д хадгалагдана. Нууц мэдээлэлтэй зураг бүү сонгоорой.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Цуцлах')),
                FilledButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Үргэлжлүүлэх'))
              ]));
  return consent == true ? pickAndUploadPhoto(video: video) : null;
}
