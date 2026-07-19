import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Logo de la app
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/dexlog_icon.png',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'DEXLOG',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enciclopedia Digital Pokémon',
              style: TextStyle(fontSize: 16, color: AppColors.secondary),
            ),
            const Text(
              'v1.0.0',
              style: TextStyle(fontSize: 14, color: AppColors.secondary),
            ),
            const SizedBox(height: 32),

            // Tarjeta de desarrolladores
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'Desarrolladores',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Khalil
                    _buildDeveloperAvatar(
                      'assets/khalil.png',
                      'Khalil',
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Khalil',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pokémon favorito: Snorlax',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Andrés
                    _buildDeveloperAvatar(
                      'assets/foto andres.png',
                      'Andrés',
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Andrés',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pokémon favorito: Gengar',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Estudiantes de ING.de istemas',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow(Icons.school, 'Materia: Programación 3'),
                    _buildInfoRow(Icons.code, 'Stack: Flutter & Dart'),
                    _buildInfoRow(Icons.api, 'API: PokeAPI v2'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Acerca de la app
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Acerca de DexLog',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'DexLog es una aplicación móvil que sirve como enciclopedia '
                      'digital para explorar información de Pokémon. Utiliza la '
                      'PokeAPI para mostrar datos detallados de cada Pokémon, '
                      'incluyendo sus tipos, estadísticas, habilidades y más.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondary,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'El logo representa la fusión de una Pokéball con nodos '
                      'de conexión, simbolizando la integración entre el universo '
                      'Pokémon y la estructura tecnológica de los datos.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static Widget _buildDeveloperAvatar(String assetPath, String name) {
    return CircleAvatar(
      radius: 55,
      backgroundColor: AppColors.primary,
      child: CircleAvatar(
        radius: 52,
        backgroundImage: AssetImage(assetPath),
        onBackgroundImageError: (_, __) {},
        child: null,
      ),
    );
  }

  static Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
