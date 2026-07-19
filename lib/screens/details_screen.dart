import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/pokemon.dart';
import '../providers/pokemon_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/pokemon_type_chip.dart';
import '../widgets/stat_bar.dart';

class DetailsScreen extends StatefulWidget {
  final int pokemonId;
  final String pokemonName;

  const DetailsScreen({
    super.key,
    required this.pokemonId,
    required this.pokemonName,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final PokemonProvider _provider = PokemonProvider();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();
  Pokemon? _pokemon;
  String _description = '';
  bool _isLoading = true;
  bool _isPlayingCry = false;
  bool _isSpeakingName = false;

  @override
  void initState() {
    super.initState();
    _loadPokemon();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isPlayingCry = state == PlayerState.playing);
      }
    });
    _flutterTts.setLanguage('en-US');
    _flutterTts.setSpeechRate(0.4);
    _flutterTts.setStartHandler(() {
      if (mounted) setState(() => _isSpeakingName = true);
    });
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeakingName = false);
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _playCry() async {
    final cryUrl =
        'https://raw.githubusercontent.com/PokeAPI/cries/main/cries/pokemon/latest/${widget.pokemonId}.ogg';
    try {
      await _audioPlayer.play(UrlSource(cryUrl));
    } catch (_) {}
  }

  Future<void> _speakName() async {
    if (_pokemon == null) return;
    await _flutterTts.speak(_pokemon!.name);
  }

  Future<void> _loadPokemon() async {
    try {
      final results = await Future.wait([
        _provider.getPokemonDetail(widget.pokemonId),
        _provider.getPokemonDescription(widget.pokemonId),
      ]);
      if (mounted) {
        setState(() {
          _pokemon = results[0] as Pokemon;
          _description = results[1] as String;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _pokemon == null
          ? const Center(child: Text('Error al cargar el Pokémon'))
          : CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(child: _buildBody()),
              ],
            ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primary, AppColors.primary.withAlpha(200)],
            ),
          ),
          child: Stack(
            children: [
              // Pokeball decorativa de fondo
              Positioned(
                right: -30,
                bottom: -30,
                child: Icon(
                  Icons.catching_pokemon,
                  size: 200,
                  color: Colors.white.withAlpha(30),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    Hero(
                      tag: 'pokemon-${widget.pokemonId}',
                      child: CachedNetworkImage(
                        imageUrl: _pokemon!.imageUrl,
                        height: 180,
                        fit: BoxFit.contain,
                        placeholder: (context, url) =>
                            const CircularProgressIndicator(
                              color: Colors.white,
                            ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.catching_pokemon,
                          size: 100,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nombre y número
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _pokemon!.name[0].toUpperCase() + _pokemon!.name.substring(1),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '#${_pokemon!.id.toString().padLeft(3, '0')}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Tipos
          Row(
            children: _pokemon!.types
                .map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: PokemonTypeChip(type: t),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),

          // Descripción
          Text(
            _description,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.secondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),

          // Sonidos del Pokémon
          _buildSectionTitle('Sonidos'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _playCry,
                  icon: Icon(
                    _isPlayingCry
                        ? Icons.graphic_eq
                        : Icons.music_note_outlined,
                    color: Colors.white,
                  ),
                  label: Text(
                    _isPlayingCry ? 'Reproduciendo...' : 'Grito',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _speakName,
                  icon: Icon(
                    _isSpeakingName
                        ? Icons.record_voice_over
                        : Icons.record_voice_over_outlined,
                    color: Colors.white,
                  ),
                  label: Text(
                    _isSpeakingName ? 'Hablando...' : 'Nombre',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Datos físicos
          _buildSectionTitle('Datos'),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildDataCard(
                'Altura',
                '${(_pokemon!.height / 10).toStringAsFixed(1)} m',
                Icons.height,
              ),
              const SizedBox(width: 16),
              _buildDataCard(
                'Peso',
                '${(_pokemon!.weight / 10).toStringAsFixed(1)} kg',
                Icons.fitness_center,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Habilidades
          _buildSectionTitle('Habilidades'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _pokemon!.abilities.map((a) {
              return Chip(
                label: Text(
                  a.name.replaceAll('-', ' ').toUpperCase(),
                  style: const TextStyle(fontSize: 12),
                ),
                backgroundColor: a.isHidden
                    ? AppColors.secondary.withAlpha(30)
                    : AppColors.primary.withAlpha(30),
                side: BorderSide.none,
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Estadísticas
          _buildSectionTitle('Estadísticas Base'),
          const SizedBox(height: 8),
          ..._pokemon!.stats.map(
            (s) => StatBar(label: s.name, value: s.baseStat),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildDataCard(String label, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
