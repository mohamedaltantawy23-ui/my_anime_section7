import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/storage_service.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AnimeService _animeService = AnimeService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<Anime> _animeList = [];
  List<String> _favouriteIds = [];

  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  bool _hasNextPage = true;
  String? _initialError;

  String _searchQuery = '';
  bool _upcomingOnly = false;

  @override
  void initState() {
    super.initState();
    debugPrint("Home: initState");
    _favouriteIds = StorageService.instance.getFavouriteIds();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 250) {
      _loadNextPage();
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _isInitialLoading = true;
      _initialError = null;
      _hasNextPage = true;
    });

    try {
      final result = await _animeService.fetchAnime(
        offset: 0,
        limit: 20,
        searchQuery: _searchQuery,
        upcomingOnly: _upcomingOnly,
      );
      if (!mounted) return;
      setState(() {
        _animeList = result.items;
        _hasNextPage = result.hasNextPage;
        _isInitialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initialError = e.toString();
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isInitialLoading || _isLoadingMore || !_hasNextPage) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await _animeService.fetchAnime(
        offset: _animeList.length,
        limit: 20,
        searchQuery: _searchQuery,
        upcomingOnly: _upcomingOnly,
      );
      if (!mounted) return;
      setState(() {
        _animeList.addAll(result.items);
        _hasNextPage = result.hasNextPage;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _toggleFavourite(String animeId) async {
    await StorageService.instance.toggleFavourite(animeId);
    if (!mounted) return;
    setState(() {
      _favouriteIds = StorageService.instance.getFavouriteIds();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        actions: [
          FilterChip(
            label: const Text('Upcoming'),
            selected: _upcomingOnly,
            onSelected: (selected) {
              setState(() {
                _upcomingOnly = selected;
                _searchController.clear();
                _searchQuery = '';
              });
              _loadFirstPage();
            },
          ),
          IconButton(
            tooltip: 'Favourites (go)',
            icon: const Icon(Icons.favorite),
            onPressed: () => context.go('/fav'),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                          _loadFirstPage();
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (val) {
                setState(() {
                  _searchQuery = val.trim();
                  _upcomingOnly = false;
                });
                _loadFirstPage();
              },
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_initialError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 54, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(_initialError!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadFirstPage,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_animeList.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isNotEmpty
              ? 'No results for "$_searchQuery"'
              : 'No anime available',
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final anime = _animeList[index];
                  return AnimeCard(
                    anime: anime,
                    isFavourite: _favouriteIds.contains(anime.id),
                    onToggleFavourite: () => _toggleFavourite(anime.id),
                  );
                },
                childCount: _animeList.length,
              ),
            ),
          ),
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
