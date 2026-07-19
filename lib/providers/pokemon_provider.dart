import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class PokemonProvider {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';

  // Rangos de IDs por generación
  static const Map<int, List<int>> generationRanges = {
    1: [1, 151],
    2: [152, 251],
    3: [252, 386],
    4: [387, 493],
    5: [494, 649],
    6: [650, 721],
    7: [722, 809],
    8: [810, 905],
    9: [906, 1025],
  };

  static const List<String> allTypes = [
    'normal', 'fire', 'water', 'electric', 'grass', 'ice',
    'fighting', 'poison', 'ground', 'flying', 'psychic', 'bug',
    'rock', 'ghost', 'dragon', 'dark', 'steel', 'fairy',
  ];

  Future<List<PokemonListItem>> getPokemonList({
    int offset = 0,
    int limit = 20,
  }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/pokemon?offset=$offset&limit=$limit'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      return results.map((p) => PokemonListItem.fromJson(p)).toList();
    } else {
      throw Exception('Error al cargar la lista de Pokémon');
    }
  }

  Future<List<PokemonListItem>> getPokemonByType(String type) async {
    final response = await http.get(Uri.parse('$_baseUrl/type/$type'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final pokemon = data['pokemon'] as List;
      return pokemon.map((p) {
        final entry = p['pokemon'];
        return PokemonListItem.fromJson(entry);
      }).toList();
    } else {
      throw Exception('Error al cargar Pokémon por tipo');
    }
  }

  Future<Pokemon> getPokemonDetail(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/pokemon/$id'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Pokemon.fromJson(data);
    } else {
      throw Exception('Error al cargar el detalle del Pokémon');
    }
  }

  Future<String> getPokemonDescription(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/pokemon-species/$id'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final entries = data['flavor_text_entries'] as List;
      final esEntry = entries.firstWhere(
        (e) => e['language']['name'] == 'es',
        orElse: () => entries.firstWhere(
          (e) => e['language']['name'] == 'en',
          orElse: () => {'flavor_text': 'Sin descripción disponible.'},
        ),
      );
      return (esEntry['flavor_text'] as String)
          .replaceAll('\n', ' ')
          .replaceAll('\f', ' ');
    } else {
      return 'Sin descripción disponible.';
    }
  }

  Future<List<Map<String, dynamic>>> getEvolutionChain(int pokemonId) async {
    // Primero obtener el URL de la cadena evolutiva
    final speciesResponse = await http.get(Uri.parse('$_baseUrl/pokemon-species/$pokemonId'));
    if (speciesResponse.statusCode != 200) return [];

    final speciesData = json.decode(speciesResponse.body);
    final evolutionUrl = speciesData['evolution_chain']['url'] as String;

    final evoResponse = await http.get(Uri.parse(evolutionUrl));
    if (evoResponse.statusCode != 200) return [];

    final evoData = json.decode(evoResponse.body);
    final List<Map<String, dynamic>> chain = [];
    _parseEvolutionChain(evoData['chain'], chain);
    return chain;
  }

  void _parseEvolutionChain(Map<String, dynamic> node, List<Map<String, dynamic>> chain) {
    final speciesUrl = node['species']['url'] as String;
    final parts = speciesUrl.split('/');
    final id = int.parse(parts[parts.length - 2]);

    String? trigger;
    String? detail;
    if (node['evolution_details'] != null && (node['evolution_details'] as List).isNotEmpty) {
      final evoDetail = (node['evolution_details'] as List).first;
      trigger = evoDetail['trigger']?['name'];
      if (evoDetail['min_level'] != null) {
        detail = 'Nv. ${evoDetail['min_level']}';
      } else if (evoDetail['item'] != null) {
        detail = evoDetail['item']['name'].toString().replaceAll('-', ' ');
      } else if (evoDetail['min_happiness'] != null) {
        detail = 'Felicidad ${evoDetail['min_happiness']}';
      } else if (trigger == 'trade') {
        detail = 'Intercambio';
      }
    }

    chain.add({
      'id': id,
      'name': node['species']['name'],
      'imageUrl': 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
      'trigger': trigger,
      'detail': detail,
    });

    final evolvesTo = node['evolves_to'] as List;
    for (final next in evolvesTo) {
      _parseEvolutionChain(next, chain);
    }
  }
}
