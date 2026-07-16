# 🔴 DexLog - Enciclopedia Digital Pokémon

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![PokeAPI](https://img.shields.io/badge/PokeAPI-EF5350?style=for-the-badge&logo=pokemon&logoColor=white)

**DexLog** es una aplicación móvil desarrollada con Flutter que funciona como una enciclopedia digital para explorar información detallada de Pokémon, consumiendo datos de la [PokeAPI](https://pokeapi.co/).

</div>

---

## 📱 ¿Qué hace DexLog?

DexLog te permite explorar el mundo Pokémon directamente desde tu dispositivo móvil:

- **Explorar Pokémon**: Navega por una lista completa de Pokémon con scroll infinito
- **Buscar**: Encuentra cualquier Pokémon por nombre usando el buscador integrado
- **Detalles completos**: Visualiza estadísticas, tipos, habilidades, altura y peso de cada Pokémon
- **Información del desarrollador**: Conoce al creador de la aplicación

## 📸 Pantallas

La aplicación cuenta con **4 vistas principales**:

| Pantalla          | Descripción                                                                       |
| ----------------- | --------------------------------------------------------------------------------- |
| **HomeScreen**    | Pantalla principal con la Pokédex en formato grid con scroll infinito             |
| **SearchScreen**  | Buscador de Pokémon por nombre con resultados en tiempo real                      |
| **DetailsScreen** | Vista detallada con imagen, tipos, estadísticas base, habilidades y datos físicos |
| **InfoScreen**    | Información del desarrollador con CircleAvatar y detalles de la aplicación        |

## 🎨 Identidad Visual

- **Color Primario**: `#DD4D4C` (Rojo Pokéball)
- **Color Secundario**: `#4E5C68` (Gris azulado)
- **Tipografía**: Cooper BT
- **Logo**: Fusión de Pokéball con nodos de conexión, representando la integración entre el universo Pokémon y la estructura tecnológica de datos

## 🛠️ Tecnologías

- **Flutter** - Framework de desarrollo multiplataforma
- **Dart** - Lenguaje de programación
- **PokeAPI v2** - API REST de datos Pokémon
- **cached_network_image** - Caché de imágenes de red
- **http** - Cliente HTTP para consumo de API

## 📂 Estructura del Proyecto

```
lib/
├── main.dart                  # Punto de entrada de la app
├── models/
│   └── pokemon.dart           # Modelos de datos (Pokemon, Stats, Abilities)
├── providers/
│   └── pokemon_provider.dart  # Servicio de consumo de API
├── routes/
│   └── app_routes.dart        # Definición de rutas
├── screens/
│   ├── home_screen.dart       # Pantalla principal con Pokédex
│   ├── details_screen.dart    # Detalle de Pokémon
│   ├── search_screen.dart     # Búsqueda de Pokémon
│   └── info_screen.dart       # Info del desarrollador
├── themes/
│   └── app_theme.dart         # Tema y colores de la app
└── widgets/
    ├── pokemon_card.dart      # Tarjeta de Pokémon para el grid
    ├── pokemon_type_chip.dart # Chip de tipo de Pokémon
    └── stat_bar.dart          # Barra de estadísticas
```

## 🚀 Cómo ejecutar

1. Asegúrate de tener Flutter instalado
2. Clona el repositorio:
   ```bash
   git clone https://github.com/tu-usuario/dexlog.git
   ```
3. Instala las dependencias:
   ```bash
   flutter pub get
   ```
4. Ejecuta la aplicación:
   ```bash
   flutter run
   ```

## 📦 Generar APK

```bash
flutter build apk --release
```

El archivo APK se generará en `build/app/outputs/flutter-apk/app-release.apk`

## 👨‍💻 Desarrollador

- **Materia**: Programación Móvil
- **Stack**: Flutter & Dart
- **API utilizada**: [PokeAPI v2](https://pokeapi.co/)

---

<div align="center">
  <strong>Hecho con ❤️ y Flutter</strong>
</div>
