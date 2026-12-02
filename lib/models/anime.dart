class Anime {
  final String id;
  final String canonicalTitle;
  final String synopsis;
  final String averageRating;
  final int? episodeCount;
  final String? posterImage;

  const Anime({
    required this.id,
    required this.canonicalTitle,
    required this.synopsis,
    required this.averageRating,
    required this.episodeCount,
    required this.posterImage,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'] as Map<String, dynamic>? ?? {};

    final rawTitle = attributes['canonicalTitle']?.toString().trim();
    final rawSlug = attributes['slug']?.toString().trim();
    final title = (rawTitle != null && rawTitle.isNotEmpty)
        ? rawTitle
        : (rawSlug != null && rawSlug.isNotEmpty ? rawSlug : 'Unknown Title');

    final rawSynopsis = attributes['synopsis']?.toString().trim();
    final desc = (rawSynopsis != null && rawSynopsis.isNotEmpty)
        ? rawSynopsis
        : 'No description';

    final rawRating = attributes['averageRating']?.toString().trim();
    final rating = (rawRating != null && rawRating.isNotEmpty && rawRating != 'null')
        ? rawRating
        : 'N/A';

    final rawEpisodes = attributes['episodeCount'];
    int? episodes;
    if (rawEpisodes is int) {
      episodes = rawEpisodes;
    } else if (rawEpisodes != null) {
      episodes = int.tryParse(rawEpisodes.toString());
    }

    final posterMap = attributes['posterImage'] as Map<String, dynamic>?;
    final coverMap = attributes['coverImage'] as Map<String, dynamic>?;
    final imageUrl = posterMap?['medium']?.toString() ??
        posterMap?['small']?.toString() ??
        coverMap?['small']?.toString();

    return Anime(
      id: json['id']?.toString() ?? '',
      canonicalTitle: title,
      synopsis: desc,
      averageRating: rating,
      episodeCount: episodes,
      posterImage: imageUrl,
    );
  }
}
