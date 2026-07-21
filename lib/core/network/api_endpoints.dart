import '../config/app_config.dart';

abstract final class ApiEndpoints {
  static const baseUrl = AppConfig.apiBaseUrl;
  static const songs = '/songs';
  static const playlists = '/playlists';
  static const artists = '/artists';
  static const auth = '/auth';
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const logout = '/auth/logout';
  static const home = '/home';
  static const discover = '/discover';
  static const search = '/search';
  static const library = '/library';
  static const me = '/me';
  static const subscriptionPlans = '/subscription-plans';
  static const subscriptions = '/subscriptions';
}
