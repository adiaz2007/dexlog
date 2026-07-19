# 🔴 DexLog - Enciclopedia Digital Pokémon

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![PokeAPI](https://img.shields.io/badge/PokeAPI-EF5350?style=for-the-badge&logo=pokemon&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)

**DexLog** es una aplicación móvil desarrollada con Flutter que funciona como una enciclopedia digital interactiva para explorar información detallada de Pokémon, consumiendo datos en tiempo real de la [PokeAPI](https://pokeapi.co/).

</div>

---

## ✨ Características Principales

DexLog te permite explorar el mundo Pokémon directamente desde tu dispositivo móvil con funciones avanzadas:

- 🔍 **Exploración y Búsqueda**: Navega por una lista completa de Pokémon con scroll infinito o encuentra tu favorito rápidamente usando el buscador integrado.
- 📊 **Detalles Exhaustivos**: Visualiza estadísticas base (con barras de progreso), tipos, habilidades, altura, peso y sprites oficiales de cada Pokémon.
- ⭐ **Sistema de Favoritos**: Guarda tus Pokémon preferidos localmente usando una base de datos SQLite para acceder a ellos incluso sin conexión.
- 🔊 **Text-to-Speech (TTS)**: Escucha la descripción y los datos de los Pokémon leídos en voz alta gracias a la integración de síntesis de voz.
- 🎵 **Efectos de Sonido**: Experiencia inmersiva con sonidos de interfaz y el clásico sonido de curación Pokémon.
- 🎨 **Diseño Temático**: Colores dinámicos basados en los tipos de Pokémon y una interfaz limpia y moderna.

## 📱 Pantallas de la Aplicación

La aplicación cuenta con **5 vistas principales**:

| Pantalla | Descripción |
| :--- | :--- |
| 🏠 **HomeScreen** | Pantalla principal con la Pokédex en formato grid y scroll infinito. |
| 🔍 **SearchScreen** | Buscador de Pokémon por nombre con resultados en tiempo real. |
| ⭐ **FavoritesScreen** | Galería de los Pokémon que has marcado como favoritos (almacenamiento local). |
| 📊 **DetailsScreen** | Vista detallada con imagen, tipos, estadísticas base, habilidades, botón de favoritos y lectura por voz. |
| ℹ️ **InfoScreen** | Información del desarrollador y detalles técnicos de la aplicación. |

## 🎨 Identidad Visual

- **Color Primario**: `#DD4D4C` (Rojo Pokéball)
- **Color Secundario**: `#4E5C68` (Gris azulado)
- **Tipografía**: Cooper BT
- **Logo**: Fusión de una Pokéball con nodos de conexión, representando la integración entre el universo Pokémon y la estructura tecnológica de datos.

## 🛠️ Tecnologías y Paquetes

- **Framework**: Flutter & Dart
- **API**: PokeAPI v2 (REST)
- **Base de Datos**: `sqflite` (SQLite para almacenamiento local de favoritos)
- **Multimedia**: `audioplayers` (Efectos de sonido) y `flutter_tts` (Síntesis de voz)
- **Red y Caché**: `http` (Peticiones REST) y `cached_network_image` (Caché de imágenes)

## 📂 Estructura del Proyecto

```text
lib/
├── main.dart                  # Punto de entrada y configuración de la app
├── models/
│   └── pokemon.dart           # Modelos de datos (Pokemon, Stats, Abilities)
├── providers/
│   ├── pokemon_provider.dart  # Servicio de consumo de PokeAPI
│   └── favorites_service.dart # Servicio de base de datos SQLite
├── routes/
│   └── app_routes.dart        # Definición de rutas de navegación
├── screens/
│   ├── home_screen.dart       # Pantalla principal (Pokédex)
│   ├── details_screen.dart    # Detalle del Pokémon (TTS, Favoritos)
│   ├── search_screen.dart     # Búsqueda de Pokémon
│   ├── favorites_screen.dart  # Lista de Pokémon favoritos
│   └── info_screen.dart       # Info del desarrollador
├── themes/
│   ├── app_theme.dart         # Tema global y colores de la app
│   └── type_colors.dart       # Colores específicos por tipo de Pokémon
└── widgets/
    ├── pokemon_card.dart      # Tarjeta de Pokémon para el grid
    ├── pokemon_type_chip.dart # Chip visual para los tipos
    └── stat_bar.dart          # Barra animada de estadísticas
```


## 📦 Descargar APK

Puedes descargar e instalar la aplicación directamente en tu dispositivo Android:

📥 **[Descargar DexLog APK](https://drive.google.com/file/d/1HSqVNZBV6KxZPP94IjO4o_mZLjXXSNtc/view?usp=drive_link)**


## 👨‍💻 Desarrollador

- **Autor**: Andrés Kharajli
- **Materia**: Programación 3
- **Institución**: Universidad de Margarita (UNIMAR)
- **Stack**: Flutter & Dart

---
<div align="center">
  <i>Hecho con ❤️ para el proyecto final de Programación Móvil</i>
</div>

