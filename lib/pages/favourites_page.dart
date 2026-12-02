import 'package:flutter/material.dart';
import '../core/storage_service.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';

class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  final AnimeService _animeService = AnimeService();

  List<Anime> _favAnimeList = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final ids = StorageService.instance.getFavouriteIds();
    if (ids.isEmpty) {
      setState(() {
        _favAnimeList = [];
        _isLoading = false;
      });
      return;
    }

    try {
      final results = await _animeService.fetchFavouritesByIds(ids);
      if (!mounted) return;
      setState(() {
        _favAnimeList = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFavourite(String animeId) async {
    await StorageService.instance.toggleFavourite(animeId);
    if (!mounted) return;
    setState(() {
      _favAnimeList.removeWhere((item) => item.id == animeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Favourites')),
      drawer: const AppDrawer(),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadFavourites, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_favAnimeList.isEmpty) {
      return const Center(
        child: Text(
          'No favourites yet',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _favAnimeList.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final anime = _favAnimeList[index];
        return AnimeCard(
          anime: anime,
          isFavourite: true,
          onToggleFavourite: () => _removeFavourite(anime.id),
        );
      },
    );
  }
}
