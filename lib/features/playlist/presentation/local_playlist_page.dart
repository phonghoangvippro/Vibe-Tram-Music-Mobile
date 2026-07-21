import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';
import '../../navigation/main_shell.dart';

class LocalPlaylistPage extends StatefulWidget {
  const LocalPlaylistPage({required this.playlistId, super.key});
  final String playlistId;
  @override
  State<LocalPlaylistPage> createState() => _LocalPlaylistPageState();
}

class _LocalPlaylistPageState extends State<LocalPlaylistPage> {
  late final Future<Map<String, dynamic>> playlist;
  @override
  void initState() {
    super.initState();
    playlist = VibeApi.instance.localPlaylist(widget.playlistId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        bottomNavigationBar: PersistentBottomControls(
            selectedIndex: 2,
            onSelected: (index) => context.go(
                const ['/home', '/discover', '/library', '/profile'][index])),
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: FutureBuilder<Map<String, dynamic>>(
          future: playlist,
          builder: (context, snapshot) {
            if (!snapshot.hasData && !snapshot.hasError) {
              return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFF7A00)));
            }
            if (snapshot.hasError) {
              final message = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : '${snapshot.error}';
              return Center(
                  child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(message, textAlign: TextAlign.center)));
            }
            final data = snapshot.data!;
            final songs =
                (data['songs'] as List? ?? []).cast<Map<String, dynamic>>();
            return ListView(
                padding: const EdgeInsets.fromLTRB(5, 10, 5, 24),
                children: [
                  const Icon(Icons.queue_music,
                      color: Color(0xFFFF7A00), size: 90),
                  const SizedBox(height: 12),
                  Text('${data['name']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800)),
                  if ('${data['description'] ?? ''}'.isNotEmpty)
                    Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text('${data['description']}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFFE0C0AF)))),
                  const SizedBox(height: 20),
                  if (songs.isNotEmpty)
                    FilledButton.icon(
                        onPressed: () => context
                            .push('/player/${songs.first['spotify_id']}'),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Phát tất cả')),
                  const SizedBox(height: 16),
                  ...songs.map((song) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 5),
                      leading: song['cover_url'] == null
                          ? const Icon(Icons.music_note)
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(song['cover_url'],
                                  width: 48, height: 48, fit: BoxFit.cover)),
                      title: Text('${song['title']}',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${song['artist']?['name'] ?? ''}'),
                      trailing: const Icon(Icons.play_arrow),
                      onTap: () =>
                          context.push('/player/${song['spotify_id']}'))),
                  if (songs.isEmpty)
                    const Padding(
                        padding: EdgeInsets.all(30),
                        child: Text('Playlist chưa có bài hát.',
                            textAlign: TextAlign.center)),
                ]);
          },
        ),
      );
}
