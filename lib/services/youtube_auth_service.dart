import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class YouTubeAuthService {
  static const _storage = FlutterSecureStorage();
  static const _kAccessToken = 'yt_access_token';
  static const _kRefreshToken = 'yt_refresh_token';
  static const _kChannelTitle = 'yt_channel_title';
  static const _kChannelId = 'yt_channel_id';

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _storage.write(key: _kAccessToken, value: accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _kRefreshToken, value: refreshToken);
    }
  }

  Future<String?> getAccessToken() => _storage.read(key: _kAccessToken);
  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<String?> refreshAccessToken({
    required String clientId,
    String? clientSecret,
  }) async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final body = <String, String>{
      'client_id': clientId,
      'grant_type': 'refresh_token',
      'refresh_token': refreshToken,
    };
    if (clientSecret != null && clientSecret.isNotEmpty) {
      body['client_secret'] = clientSecret;
    }

    final res = await http.post(
      Uri.parse('https://oauth2.googleapis.com/token'),
      body: body,
    );
    if (res.statusCode != 200) return null;

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final newToken = data['access_token'] as String?;
    if (newToken == null) return null;

    await _storage.write(key: _kAccessToken, value: newToken);
    return newToken;
  }

  Future?> fetchAndCacheChannelInfo() async {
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

    await _storage.write(key: _kChannelId, value: id);
    await _storage.write(key: _kChannelTitle, value: title);

    return {'id': id, 'title': title};
  }

  Future<void> disconnect() async {
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kRefreshToken);
    await _storage.delete(key: _kChannelId);
    await _storage.delete(key: _kChannelTitle);
  }
}
