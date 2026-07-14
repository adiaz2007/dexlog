import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class PokemonProvider {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';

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

  Future<Pokemon> getPokemonDetail(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/pokemon/$id'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Pokemon.fromJson(data);
    } else {
      throw Exception('Error al cargar el detalle del Pokémon');
    }
  }

  Future<String> getPokemonDescription(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/pokemon-species/$id'),
    );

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
