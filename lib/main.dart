import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/network/api_client.dart';
import 'app/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient.instance.restoreToken();
  appRouter.go(ApiClient.instance.isAuthenticated ? '/home' : '/login');
  runApp(const VibeTramApp());
}
