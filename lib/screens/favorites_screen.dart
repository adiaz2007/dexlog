import 'package:flutter/material.dart';
import '../providers/favorites_service.dart';
import '../themes/app_theme.dart';
import '../widgets/pokemon_card.dart';
import '../models/pokemon.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  FavoritesScreenState createState() => FavoritesScreenState();
}

class FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> _favorites = [];
  bool _isLoading = true;
  String _filter = 'all'; // all, caught, seen

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void reload() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    List<Map<String, dynamic>> data;
    
    if (_filter == 'caught') {
      data = await FavoritesService.getCaughtPokemon();
    } else if (_filter == 'seen') {
      data = await FavoritesService.getSeenPokemon();
    } else {
      data = await FavoritesService.getAllFavorites();
    }

    if (mounted) {
      setState(() {
        _favorites = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi DexLog'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() => _filter = value);
              _loadFavorites();
            },
            icon: const Icon(Icons.filter_list),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Todos')),
              const PopupMenuItem(value: 'caught', child: Text('Capturados')),
              const PopupMenuItem(value: 'seen', child: Text('Vistos')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.catching_pokemon_outlined,
                        size: 80,
                        color: AppColors.secondary.withAlpha(100),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _filter == 'caught' 
                            ? 'No has capturado ningún Pokémon'
                            : _filter == 'seen'
                                ? 'No has marcado ningún Pokémon como visto'
                                : 'Tu DexLog está vacío',
                        style: const TextStyle(color: AppColors.secondary, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final fav = _favorites[index];
                    final pokemon = PokemonListItem(
                      name: fav['pokemon_name'],
                      url: 'https://pokeapi.co/api/v2/pokemon/${fav['pokemon_id']}/',
                    );
                    
                    return Stack(
                      children: [
                        PokemonCard(
                          pokemon: pokemon,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailsScreen(
                                  pokemonId: pokemon.id,
                                  pokemonName: pokemon.name,
                                ),
                              ),
                            );
                            _loadFavorites(); // Recargar al volver por si cambió el estado
                          },
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(200),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              fav['status'] == 'caught' ? Icons.catching_pokemon : Icons.visibility,
                              size: 16,
                              color: fav['status'] == 'caught' ? AppColors.primary : AppColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}
