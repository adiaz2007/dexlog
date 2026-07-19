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
}
