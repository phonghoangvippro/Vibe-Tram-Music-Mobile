class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artistName,
    this.coverUrl,
    this.audioUrl,
  });

  final int id;
  final String title;
  final String artistName;
  final String? coverUrl;
  final String? audioUrl;

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        id: json['id'] as int,
        title: json['title'] as String,
        artistName:
            (json['artist'] as Map<String, dynamic>?)?['name'] as String? ?? '',
        coverUrl: json['cover_url'] as String?,
        audioUrl: json['audio_url'] as String?,
      );
}
