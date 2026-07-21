import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/vibe_api.dart';

class AudiusArtistPage extends StatefulWidget {
  const AudiusArtistPage({required this.spotifyId, super.key});
  final String spotifyId;
  @override
  State<AudiusArtistPage> createState() => _AudiusArtistPageState();
}

class _AudiusArtistPageState extends State<AudiusArtistPage> {
  late final Future<Map<String, dynamic>> artist;
  @override
  void initState() {
    super.initState();
    artist = VibeApi.instance.artist(widget.spotifyId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: FutureBuilder<Map<String, dynamic>>(
          future: artist,
          builder: (context, snapshot) {
            if (!snapshot.hasData && !snapshot.hasError) {
              return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFF7A00)));
            }
            if (snapshot.hasError) {
              return Center(child: Text('${snapshot.error}'));
            }
            final data = snapshot.data!;
            final tracks = (data['top_tracks'] as List? ?? [])
                .cast<Map<String, dynamic>>();
            return ListView(
                padding: const EdgeInsets.fromLTRB(5, 8, 5, 24),
                children: [
                  Center(
                      child: CircleAvatar(
                          radius: 90,
                          backgroundColor: const Color(0xFF242426),
                          backgroundImage: data['avatar_url'] == null
                              ? null
                              : NetworkImage(data['avatar_url']),
                          child: data['avatar_url'] == null
                              ? const Icon(Icons.person, size: 80)
                              : null)),
                  const SizedBox(height: 18),
                  Text('${data['name']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 22),
                  const Text('Bài hát nổi bật',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  ...tracks.map((track) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 5),
                      leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                              width: 48,
                              height: 48,
                              child: track['cover_url'] == null
                                  ? const Icon(Icons.music_note)
                                  : Image.network(track['cover_url'],
                                      fit: BoxFit.cover))),
                      title: Text('${track['title']}',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${track['album']?['name'] ?? ''}',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () =>
                          context.push('/player/${track['spotify_id']}'))),
                ]);
          },
        ),
      );
}
