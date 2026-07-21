import 'song.dart';

class Playlist {
  const Playlist(
      {required this.id,
      required this.name,
      this.coverUrl,
      this.songs = const []});

  final int id;
  final String name;
  final String? coverUrl;
  final List<Song> songs;
}
