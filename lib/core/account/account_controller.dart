import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import '../network/vibe_api.dart';

class AccountController {
  AccountController._();
  static final instance = AccountController._();

  final user = ValueNotifier<Map<String, dynamic>?>(null);
  Future<Map<String, dynamic>>? _loading;

  Future<Map<String, dynamic>> load({bool refresh = false}) {
    if (!ApiClient.instance.isAuthenticated) {
      return Future.value(<String, dynamic>{});
    }
    if (!refresh && user.value != null) return Future.value(user.value!);
    if (!refresh && _loading != null) return _loading!;
    final request = VibeApi.instance.me().then((value) {
      user.value = value;
      return value;
    }).whenComplete(() => _loading = null);
    _loading = request;
    return request;
  }

  Future<Map<String, dynamic>> update(Map<String, dynamic> data) async {
    final value = await VibeApi.instance.updateProfile(data);
    user.value = value;
    return value;
  }

  Future<Map<String, dynamic>> uploadAvatar(String path) async {
    final value = await VibeApi.instance.uploadAvatar(path);
    user.value = value;
    return value;
  }

  void clear() => user.value = null;
}
