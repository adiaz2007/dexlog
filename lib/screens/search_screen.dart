import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../providers/pokemon_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/pokemon_card.dart';
import 'details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final PokemonProvider _provider = PokemonProvider();
  final TextEditingController _searchController = TextEditingController();
  List<PokemonListItem> _allPokemon = [];
  List<PokemonListItem> _filtered = [];
  bool _isLoading = true;

  // Filtros
  int? _selectedGeneration;
  String? _selectedType;

  static const Map<int, String> _generationNames = {
    1: 'Gen I (Kanto)',
    2: 'Gen II (Johto)',
    3: 'Gen III (Hoenn)',
    4: 'Gen IV (Sinnoh)',
    5: 'Gen V (Unova)',
    6: 'Gen VI (Kalos)',
    7: 'Gen VII (Alola)',
    8: 'Gen VIII (Galar)',
    9: 'Gen IX (Paldea)',
  };

  static const Map<String, String> _typeNames = {
    'normal': 'Normal',
    'fire': 'Fuego',
    'water': 'Agua',
    'electric': 'Eléctrico',
    'grass': 'Planta',
    'ice': 'Hielo',
    'fighting': 'Lucha',
    'poison': 'Veneno',
    'ground': 'Tierra',
    'flying': 'Volador',
    'psychic': 'Psíquico',
    'bug': 'Bicho',
    'rock': 'Roca',
    'ghost': 'Fantasma',
    'dragon': 'Dragón',
    'dark': 'Siniestro',
    'steel': 'Acero',
    'fairy': 'Hada',
  };

  static const Map<String, Color> _typeColors = {
    'normal': Color(0xFFA8A878),
    'fire': Color(0xFFF08030),
    'water': Color(0xFF6890F0),
    'electric': Color(0xFFF8D030),
    'grass': Color(0xFF78C850),
    'ice': Color(0xFF98D8D8),
    'fighting': Color(0xFFC03028),
    'poison': Color(0xFFA040A0),
    'ground': Color(0xFFE0C068),
    'flying': Color(0xFFA890F0),
    'psychic': Color(0xFFF85888),
    'bug': Color(0xFFA8B820),
    'rock': Color(0xFFB8A038),
    'ghost': Color(0xFF705898),
    'dragon': Color(0xFF7038F8),
    'dark': Color(0xFF705848),
    'steel': Color(0xFFB8B8D0),
    'fairy': Color(0xFFEE99AC),
  };

  // Pokémon filtrados por tipo (cache)
  final Map<String, Set<int>> _typeCache = {};

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    try {
      final list = await _provider.getPokemonList(offset: 0, limit: 1025);
      if (mounted) {
        setState(() {
          _allPokemon = list;
          _filtered = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadTypeFilter(String type) async {
    if (_typeCache.containsKey(type)) {
      _applyFilters();
      return;
    }
    setState(() => _isLoading = true);
    try {
      final typePokemon = await _provider.getPokemonByType(type);
      _typeCache[type] = typePokemon.map((p) => p.id).toSet();
      if (mounted) {
        setState(() => _isLoading = false);
        _applyFilters();
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      List<PokemonListItem> result = _allPokemon;

      // Filtro por generación
      if (_selectedGeneration != null) {
        final range = PokemonProvider.generationRanges[_selectedGeneration]!;
        result =
            result.where((p) => p.id >= range[0] && p.id <= range[1]).toList();
      }

      // Filtro por tipo
      if (_selectedType != null && _typeCache.containsKey(_selectedType)) {
        final ids = _typeCache[_selectedType]!;
        result = result.where((p) => ids.contains(p.id)).toList();
      }

      // Filtro por búsqueda de texto
      final query = _searchController.text.toLowerCase();
      if (query.isNotEmpty) {
        result =
            result.where((p) => p.name.toLowerCase().contains(query)).toList();
      }

      _filtered = result;
    });
  }

  void _onSearch(String query) {
    _applyFilters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar Pokémon')),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Escribe el nombre del Pokémon...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.secondary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: AppColors.secondary,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilters();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),

          // Filtros
          _buildFilterRow(),

          // Chips activos
          if (_selectedGeneration != null || _selectedType != null)
            _buildActiveFilters(),

          // Contador de resultados
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${_filtered.length} Pokémon encontrados',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),

          // Grid
          Expanded(
            child: _isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.primary),
                  )
                : _filtered.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: AppColors.secondary,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No se encontraron Pokémon',
                              style: TextStyle(color: AppColors.secondary),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.8,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final pokemon = _filtered[index];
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
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          // Filtro de generación
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int?>(
                  value: _selectedGeneration,
                  isExpanded: true,
                  hint: const Text(
                    'Generación',
                    style: TextStyle(fontSize: 13),
                  ),
                  icon: const Icon(
                    Icons.expand_more,
                    color: AppColors.secondary,
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Todas', style: TextStyle(fontSize: 13)),
                    ),
                    ...PokemonProvider.generationRanges.keys.map((gen) {
                      return DropdownMenuItem<int?>(
                        value: gen,
                        child: Text(
                          _generationNames[gen]!,
                          style: const TextStyle(fontSize: 13),
                        ),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    _selectedGeneration = value;
                    _applyFilters();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Filtro de tipo
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  value: _selectedType,
                  isExpanded: true,
                  hint: const Text('Tipo', style: TextStyle(fontSize: 13)),
                  icon: const Icon(
                    Icons.expand_more,
                    color: AppColors.secondary,
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Todos', style: TextStyle(fontSize: 13)),
                    ),
                    ...PokemonProvider.allTypes.map((type) {
                      return DropdownMenuItem<String?>(
                        value: type,
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _typeColors[type],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _typeNames[type] ?? type,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    _selectedType = value;
                    if (value != null) {
                      _loadTypeFilter(value);
                    } else {
                      _applyFilters();
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          if (_selectedGeneration != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  _generationNames[_selectedGeneration]!,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
                backgroundColor: AppColors.primary,
                deleteIconColor: Colors.white,
                side: BorderSide.none,
                onDeleted: () {
                  _selectedGeneration = null;
                  _applyFilters();
                },
              ),
            ),
          if (_selectedType != null)
            Chip(
              label: Text(
                _typeNames[_selectedType] ?? _selectedType!,
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
              backgroundColor:
                  _typeColors[_selectedType] ?? AppColors.secondary,
              deleteIconColor: Colors.white,
              side: BorderSide.none,
              onDeleted: () {
                _selectedType = null;
                _applyFilters();
              },
            ),
        ],
      ),
    );
  }
}
