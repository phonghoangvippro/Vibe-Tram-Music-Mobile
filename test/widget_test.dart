import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibe_tram/app/app.dart';
import 'package:vibe_tram/app/router.dart';
import 'package:vibe_tram/core/playback/playback_controller.dart';
import 'package:vibe_tram/features/library/presentation/library_page.dart';

void main() {
  setUp(() => PlaybackController.instance.current.value = null);

  testWidgets('home uses API-backed shell without a visible mini player',
      (tester) async {
    await tester.pumpWidget(const VibeTramApp());
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(LibraryMiniPlayer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mini player appears only after selecting a track',
      (tester) async {
    await tester.pumpWidget(const VibeTramApp());
    await tester.pumpAndSettle();
    expect(find.byType(LibraryMiniPlayer), findsNothing);

    PlaybackController.instance.select({
      'spotify_id': 'track-test',
      'title': 'Bài hát API',
      'artist': {'name': 'Nghệ sĩ API'},
    });
    await tester.pump();

    expect(find.byType(LibraryMiniPlayer), findsOneWidget);
    expect(find.text('Bài hát API'), findsOneWidget);
  });

  for (final route in ['/library', '/discover', '/profile']) {
    testWidgets('$route renders on a compact phone without overflow',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 700));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.binding.setSurfaceSize(null);
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      appRouter.go(route);
      await tester.pumpWidget(const VibeTramApp());
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsWidgets);
      expect(find.byType(LibraryMiniPlayer), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
