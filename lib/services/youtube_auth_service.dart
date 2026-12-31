import 'dart:convert';
import 'package:http/http.dart' as http;

class YouTubeAuthService {
  static final Map<String, String> _memoryStore = <String, String>{};
  static const _kAccessToken = 'yt_access_token';
  static const _kRefreshToken = 'yt_refresh_token';
  static const _kChannelTitle = 'yt_channel_title';
  static const _kChannelId = 'yt_channel_id';

  Future<String?> getAccessToken() async {
    final token = _memoryStore[_kAccessToken];
    if (token == null || token.isEmpty) return null;
    return token;
  }

Future<Map<String, String>?> fetchAndCacheChannelInfo() async {
    final token = await getAccessToken();
    if (token == null) return null;

    final uri = Uri.parse(
      'https://www.googleapis.com/youtube/v3/channels?part=snippet&mine=true',
    );
    final res = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode != 200) return null;

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final items = (data['items'] as List?) ?? const [];
    if (items.isEmpty) return null;

    final item = items.first as Map<String, dynamic>;
    final id = item['id'] as String? ?? '';
    final snippet = (item['snippet'] as Map<String, dynamic>?) ?? const {};
    final title = snippet['title'] as String? ?? '';

    _memoryStore[_kChannelId] = id;
    _memoryStore[_kChannelTitle] = title;

    return {'id': id, 'title': title};
  }

  Future<void> disconnect() async {
    _memoryStore.remove(_kAccessToken);
    _memoryStore.remove(_kRefreshToken);
    _memoryStore.remove(_kChannelId);
    _memoryStore.remove(_kChannelTitle);
  }
}
