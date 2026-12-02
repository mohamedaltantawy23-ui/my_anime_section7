import '../core/api_client.dart';
import '../models/anime.dart';

class AnimePageResponse {
  final List<Anime> items;
  final bool hasNextPage;
  final int totalCount;

  const AnimePageResponse({
    required this.items,
    required this.hasNextPage,
    required this.totalCount,
  });
}

class AnimeService {
  final _dio = ApiClient.instance.dio;

  static const String _fields =
      'canonicalTitle,slug,synopsis,averageRating,episodeCount,posterImage,coverImage';

  Future<AnimePageResponse> fetchAnime({
    int offset = 0,
    int limit = 20,
    String? searchQuery,
    bool upcomingOnly = false,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'fields[anime]': _fields,
        'page[limit]': limit,
        'page[offset]': offset,
      };

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        queryParams['filter[text]'] = searchQuery.trim();
      } else if (upcomingOnly) {
        queryParams['filter[status]'] = 'upcoming';
      }

      final response = await _dio.get('/anime', queryParameters: queryParams);
      final body = response.data as Map<String, dynamic>;

      final rawList = body['data'] as List<dynamic>? ?? [];
      final links = body['links'] as Map<String, dynamic>? ?? {};
      final meta = body['meta'] as Map<String, dynamic>? ?? {};

      final parsedList = <Anime>[];
      for (final item in rawList) {
        try {
          if (item is Map<String, dynamic>) {
            parsedList.add(Anime.fromJson(item));
          }
        } catch (_) {}
      }

      return AnimePageResponse(
        items: parsedList,
        hasNextPage: links['next'] != null,
        totalCount: (meta['count'] as num?)?.toInt() ?? parsedList.length,
      );
    } catch (e) {
      throw ApiClient.handleError(e);
    }
  }

  Future<List<Anime>> fetchFavouritesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    try {
      final response = await _dio.get(
        '/anime',
        queryParameters: {
          'fields[anime]': _fields,
          'filter[id]': ids.join(','),
          'page[limit]': 20,
        },
      );

      final body = response.data as Map<String, dynamic>;
      final rawList = body['data'] as List<dynamic>? ?? [];

      final parsedList = <Anime>[];
      for (final item in rawList) {
        try {
          if (item is Map<String, dynamic>) {
            parsedList.add(Anime.fromJson(item));
          }
        } catch (_) {}
      }
      return parsedList;
    } catch (e) {
      throw ApiClient.handleError(e);
    }
  }
}
