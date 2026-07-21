import 'api_client.dart';
import 'api_endpoints.dart';

class VibeApi {
  VibeApi._();
  static final instance = VibeApi._();
  final client = ApiClient.instance;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await client.post(ApiEndpoints.login, body: {
      'email': email,
      'password': password,
      'device_name': 'vibe-tram-flutter',
    }) as Map<String, dynamic>;
    await client.saveToken(data['token'] as String);
    return data;
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final data = await client.post(ApiEndpoints.register, body: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'device_name': 'vibe-tram-flutter',
    }) as Map<String, dynamic>;
    await client.saveToken(data['token'] as String);
    return data;
  }

  Future<void> logout() async {
    try {
      await client.post(ApiEndpoints.logout);
    } finally {
      await client.saveToken(null);
    }
  }

  Future<Map<String, dynamic>> home() async =>
      await client.get(ApiEndpoints.home) as Map<String, dynamic>;
  Future<Map<String, dynamic>> discover({String genre = 'pop'}) async =>
      await client.get(ApiEndpoints.discover, query: {'genre': genre})
          as Map<String, dynamic>;
  Future<Map<String, dynamic>> search(String query,
          {int offset = 0, int limit = 50}) async =>
      await client.get(ApiEndpoints.search,
              query: {'q': query, 'offset': '$offset', 'limit': '$limit'})
          as Map<String, dynamic>;
  Future<Map<String, dynamic>> track(String id) async =>
      await client.get('/audius/tracks/$id') as Map<String, dynamic>;
  Future<Map<String, dynamic>> localPlaylist(String id) async =>
      await client.get('/library/playlists/$id') as Map<String, dynamic>;
  Future<Map<String, dynamic>> artist(String id) async =>
      await client.get('/audius/artists/$id') as Map<String, dynamic>;
  Future<Map<String, dynamic>> library() async =>
      await client.get(ApiEndpoints.library) as Map<String, dynamic>;
  Future<Map<String, dynamic>> me() async =>
      await client.get(ApiEndpoints.me) as Map<String, dynamic>;
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async =>
      await client.patch(ApiEndpoints.me, body: data) as Map<String, dynamic>;
  Future<Map<String, dynamic>> uploadAvatar(String filePath) async =>
      await client.upload('/me/avatar', 'avatar', filePath)
          as Map<String, dynamic>;
  Future<void> changePassword(String current, String password) =>
      client.put('/me/password', body: {
        'current_password': current,
        'password': password,
        'password_confirmation': password
      });
  Future<Map<String, dynamic>> updateSettings(
          Map<String, dynamic> data) async =>
      await client.put('/me/settings', body: data) as Map<String, dynamic>;
  Future<List<dynamic>> plans() async =>
      (await client.get(ApiEndpoints.subscriptionPlans)
          as Map<String, dynamic>)['data'] as List<dynamic>;
  Future<void> subscribe(String plan) =>
      client.post(ApiEndpoints.subscriptions, body: {'plan': plan});

  Future<void> favorite(String id, bool value) async {
    if (value) {
      await client.put('/library/favorites/$id');
    } else {
      await client.delete('/library/favorites/$id');
    }
  }

  Future<void> addHistory(String id, {int progressSeconds = 0}) =>
      client.post('/library/history',
          body: {'spotify_id': id, 'progress_seconds': progressSeconds});
}
