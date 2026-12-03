import '../data.dart';

class StudioData {
  static Future<List<Map<String, dynamic>>> posts({bool mine = false}) async {
    final q = sb.from('posts').select();
    return mine
        ? await q
            .eq('author_id', myId)
            .eq('kind', 'portfolio')
            .order('created_at', ascending: false)
        : await q
            .eq('kind', 'feed')
            .order('created_at', ascending: false)
            .limit(60);
  }

  static Future<void> post(String title, String caption, String? media,
      String kind, String mediaType) async {
    await sb.from('posts').insert({
      'author_id': myId,
      'title': title,
      'caption': caption,
      'media_url': media,
      'kind': kind,
      'media_type': mediaType
    });
  }

  static Future<Map<String, dynamic>> engagement(int id) async {
    final likes =
        await sb.from('post_likes').select('user_id').eq('post_id', id);
    final comments =
        await sb.from('post_comments').select('id').eq('post_id', id);
    final saved = await sb
        .from('saved_posts')
        .select('post_id')
        .eq('post_id', id)
        .eq('user_id', myId);
    return {
      'likes': likes.length,
      'liked': likes.any((r) => r['user_id'] == myId),
      'comments': comments.length,
      'saved': saved.isNotEmpty
    };
  }

  static Future<void> react(int id, bool like) async {
    if (like) {
      await sb.from('post_likes').upsert({'post_id': id, 'user_id': myId});
    } else {
      await sb
          .from('post_likes')
          .delete()
          .eq('post_id', id)
          .eq('user_id', myId);
    }
  }

  static Future<void> savePost(int id, bool save) async {
    if (save) {
      await sb.from('saved_posts').upsert({'post_id': id, 'user_id': myId});
    } else {
      await sb
          .from('saved_posts')
          .delete()
          .eq('post_id', id)
          .eq('user_id', myId);
    }
  }

  static Future<List<Map<String, dynamic>>> savedPosts() async {
    final rows =
        await sb.from('saved_posts').select('post_id').eq('user_id', myId);
    if (rows.isEmpty) return [];
    return await sb
        .from('posts')
        .select()
        .inFilter('id', rows.map((r) => r['post_id']).toList())
        .order('created_at', ascending: false);
  }

  static Future<List<Map<String, dynamic>>> comments(int id) async => await sb
      .from('post_comments')
      .select()
      .eq('post_id', id)
      .order('created_at');
  static Future<void> comment(int id, String body) async {
    await sb
        .from('post_comments')
        .insert({'post_id': id, 'author_id': myId, 'body': body});
  }

  static Future<void> removePost(int id) async {
    await sb.from('posts').delete().eq('id', id).eq('author_id', myId);
  }

  static Future<List<Map<String, dynamic>>> rooms() async =>
      await sb.from('rooms').select().order('created_at', ascending: false);
  static Future<void> createRoom(String title, String body) async {
    await sb
        .from('rooms')
        .insert({'owner_id': myId, 'title': title, 'description': body});
  }

  static Future<void> join(int room) async {
    await sb.from('room_members').upsert({'room_id': room, 'user_id': myId});
  }

  static Future<List<Map<String, dynamic>>> roomMessages(int room) async =>
      await sb
          .from('room_messages')
          .select()
          .eq('room_id', room)
          .order('created_at')
          .limit(100);
  static Future<void> message(int room, String text) async {
    await sb
        .from('room_messages')
        .insert({'room_id': room, 'sender_id': myId, 'body': text});
  }

  static Future<List<Map<String, dynamic>>> sessions() async => await sb
      .from('sessions')
      .select()
      .or('host_id.eq.$myId,guest_id.eq.$myId')
      .order('starts_at');
  static Future<void> book(
      int request, String guest, String title, DateTime start) async {
    await sb.from('sessions').insert({
      'request_id': request,
      'host_id': myId,
      'guest_id': guest,
      'title': title,
      'starts_at': start.toUtc().toIso8601String()
    });
  }

  static Future<void> respondSession(int id, String status) async {
    await sb.rpc('respond_session',
        params: {'session_key': id, 'new_status': status});
  }

  static Future<void> complete(int id) async {
    await sb.rpc('confirm_completion', params: {'session_key': id});
  }

  static Future<void> review(int id, int rating, String body) async {
    await sb.from('reviews').insert({
      'session_id': id,
      'reviewer_id': myId,
      'rating': rating,
      'body': body
    });
  }

  static Future<List<Map<String, dynamic>>> reviews() async =>
      await sb.from('reviews').select().eq('reviewer_id', myId);
}
