class SongItem {
  final String id;
  final String title;
  final String artist;
  final String imageUrl;
  final int likes;
  final bool isFavorite;

  SongItem({
    required this.id,
    required this.title,
    required this.artist,
    required this.imageUrl,
    required this.likes,
    this.isFavorite = true,
  });
}