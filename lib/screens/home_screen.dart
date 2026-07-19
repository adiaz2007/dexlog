import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../providers/pokemon_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/pokemon_card.dart';
import 'details_screen.dart';
import 'search_screen.dart';
import 'info_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PokemonProvider _provider = PokemonProvider();
  final ScrollController _scrollController = ScrollController();
  final List<PokemonListItem> _pokemonList = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  static const int _limit = 20;
  int _currentIndex = 0;
  final GlobalKey<FavoritesScreenState> _favoritesKey = GlobalKey<FavoritesScreenState>();

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading) return;
    if (_offset >= 1025) {
      setState(() => _hasMore = false);
      return;
    }
    setState(() => _isLoading = true);

    try {
      final remaining = 1025 - _offset;
      final fetchLimit = _limit > remaining ? remaining : _limit;
      final newPokemon = await _provider.getPokemonList(
        offset: _offset,
        limit: fetchLimit,
      );
      if (mounted) {
        setState(() {
          _pokemonList.addAll(newPokemon);
          _offset += fetchLimit;
          _isLoading = false;
          if (newPokemon.length < fetchLimit || _offset >= 1025) {
            _hasMore = false;
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildHomeContent(),
      const SearchScreen(),
      FavoritesScreen(key: _favoritesKey),
      const InfoScreen(),
    ];

    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/dexlog_icon.png', height: 32),
                  const SizedBox(width: 8),
                  const Text('DEXLOG'),
                ],
              ),
            )
          : null,
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          setState(() => _currentIndex = i);
          if (i == 2) {
            _favoritesKey.currentState?.reload();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_rounded),
            label: 'Mi DexLog',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_rounded),
            label: 'Info',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    if (_pokemonList.isEmpty && _isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        setState(() {
          _pokemonList.clear();
          _offset = 0;
          _hasMore = true;
        });
        await _loadMore();
      },
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Banner superior
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '¡Bienvenido a DexLog!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Explora ${_pokemonList.length}+ Pokémon',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    'assets/dexlog_icon.png',
                    height: 60,
                    opacity: const AlwaysStoppedAnimation(0.4),
                  ),
                ],
              ),
            ),
          ),
          // Título de sección
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                'Pokédex',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          // Grid de Pokémon
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index >= _pokemonList.length) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                final pokemon = _pokemonList[index];
                return PokemonCard(
                  pokemon: pokemon,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailsScreen(
                          pokemonId: pokemon.id,
                          pokemonName: pokemon.name,
                        ),
                      ),
                    );
                  },
                );
              }, childCount: _pokemonList.length + (_hasMore ? 1 : 0)),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
