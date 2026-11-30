# StreamPulse (iptv_stream_app) - Arquitectura y Contexto Técnico del Proyecto

Documento maestro de arquitectura, stack tecnológico, dependencias y flujos críticos de la aplicación.

---

## 1. VISIÓN GENERAL DEL PROYECTO
- **Nombre de la app:** StreamPulse (`iptv_stream_app` / Bundle ID: `com.felixvr.streampulse`)
- **Propósito principal:** Plataforma unificada de entretenimiento multimedia de alto rendimiento para streaming de VOD (catálogos de Netflix, Prime Video, HBO Max, Disney+, Crunchyroll), reproducción de listas IPTV con EPG, centro de eventos deportivos en vivo y descargas offline, todo con cero anuncios intrusivos y aceleración por hardware.
- **Plataformas objetivo:** iOS (despliegue principal actual en iPhone con iOS 17/18/27+), Android, macOS, Windows, Linux.
- **Estado actual:** Producción local / Release desplegado en dispositivo real (`iPhone de Felix`). Arquitectura limpia modular, pipelines de pruebas automatizadas y soporte multilingüe completo (Español, Inglés, Francés, Alemán).

---

## 2. STACK TECNOLÓGICO Y VERSIONES

### Frontend / Cliente
- **Framework:** Flutter SDK `^3.13.7` (Dart SDK 3.x)
- **Gestión de Estado & Inyección de Dependencias:** `flutter_riverpod: ^3.5.0` (Notifiers, Provider, NotifierProvider, AsyncValue)
- **Motor de Renderizado & UI:** Material 3 con tema oscuro inmersivo (OLED True Black), gradientes personalizados y extensiones tipográficas.
- **Carga y Caché de Imágenes:** `cached_network_image: ^4.0.7` con políticas de reintento y dimensionamiento adaptativo (`ImageDimensionTier`).

### Reproducción y Streaming Multimedia
- **Reproductor Nativo HD:** `media_kit: ^1.2.6`, `media_kit_video: ^2.0.1`, `media_kit_libs_video: ^1.0.7` (soporte Direct HLS `.m3u8`, MP4, TS con decodificación por hardware, selección de pistas de audio y subtítulos embebidos).
- **Reproductor Web VOD Seguro:** `webview_flutter: ^4.14.1`, `webview_flutter_wkwebview: ^3.27.2` (WebKit nativo sin bypasses de seguridad, motor AdShield anti-publicidad, neutralización de interstitials y auto-failover en 7s).
- **Línea de Servidores VOD Verificados:**
  1. `VidLink Pro`: 4K/1080p, sin anuncios, selector dinámico de audio/subtítulos (`sub.default`).
  2. `AutoEmbed Fast` (`player.autoembed.me`): Carga directa instantánea, HTTP 200, sin verificación bot.
  3. `VidPrime Cinema` (`vidprime.top`): CDN de alta velocidad para películas y series.
  4. `AutoEmbed Multi` (`autoembed.me`): Selector interno multifuente de alta disponibilidad.
  5. `MultiEmbed Cinema` (`multiembed.mov`): Respaldo internacional.

### Persistencia y Almacenamiento Local
- **Base de Datos NoSQL Local:** `isar: ^3.1.0+1`, `isar_flutter_libs: ^3.1.0+1` (progreso de reproducción, historial, canales favoritos, perfiles de usuario, sesiones de recuperación).
- **Almacenamiento en Disco:** `path_provider: ^2.1.6` para gestión de descargas offline y almacenamiento de segmentos HLS/MP4.

### Red, Datos & APIs
- **Cliente HTTP:** `dio: ^5.11.1` (gestión de cabeceras, perfiles `HeaderProfile`, timeouts y streaming).
- **Resolución de Metadatos VOD:** TMDB API (`PlatformCatalogService` y `TmdbService`) para sincronización de sinopsis, pósters, backdrops, trailers verificados de YouTube e IMDb IDs (`tt...`).
- **Seguridad & Cifrado:** `encrypt: ^5.0.3`, `crypto: ^3.0.8`, `pointycastle: ^3.9.1` (sandboxing de extensiones y protección de credenciales locales).
- **Procesamiento de Listas & EPG:** `xml: ^7.1.0`, `archive: ^4.7.1` (parser XMLTV y descompresión GZIP de guías electrónicas).

### Calidad y Testing
- **Linter & Análisis:** `flutter_lints: ^6.0.0` (0 advertencias, 0 errores en `flutter analyze`).
- **Pruebas Automatizadas:** `flutter_test`, `mocktail: ^1.0.5` (cobertura integral de resolución de trailers, persistencia, proveedores VOD, catálogos y streaming).

---

## 3. ARQUITECTURA Y ESTRUCTURA DE CARPETAS

La aplicación sigue el patrón **Clean Architecture** estructurado por **Feature-First**:

```text
PROYECTO VIDEO/
├── ARCHITECTURE.md                 <-- [Este documento maestro]
├── README.md
├── pubspec.yaml
├── lib/
│   ├── main.dart                   <-- Punto de entrada, inicialización de Riverpod y servicios core
│   ├── core/                       <-- Módulos transversales y utilidades compartidas
│   │   ├── constants/              <-- Claves y constantes del sistema
│   │   ├── image/                  <-- Sistema de optimización y tiers de dimensiones de imágenes
│   │   ├── localization/           <-- Motor de internacionalización (ES, EN, FR, DE)
│   │   ├── network/                <-- HeaderProfile, interceptores Dio y cliente de red
│   │   ├── performance/            <-- Optimizaciones de renderizado y throttling
│   │   ├── services/               <-- Servicios compartidos del sistema
│   │   ├── storage/                <-- Configuración e inicialización de Isar Database
│   │   ├── theme/                  <-- Tokens, paletas OLED / Dark y tipografías
│   │   └── widgets/                <-- Componentes reusables (listas virtualizadas, badges)
│   └── features/                   <-- Módulos funcionales desacoplados
│       ├── vod/                    <-- Catálogos VOD, Hubs de plataforma, Details, VodPlayer, AdShield
│       ├── iptv/                   <-- Parser M3U, listas de canales, EPG XMLTV y categorías
│       ├── player/                 <-- VideoPlayerScreen (MediaKit), controles, preferencias de idioma
│       ├── sports/                 <-- Match Center en vivo, Motorsport (F1/MotoGP), enlace de canales
│       ├── downloads/              <-- Gestor de descargas offline en segundo plano
│       ├── cast/                   <-- Emisión remota (Chromecast, AirPlay, DLNA) y diálogos
│       ├── personalization/        <-- Ajustes de idioma general, colores de acento y UI
│       ├── metadata_language/      <-- Sincronización multi-idioma de sinopsis y títulos VOD
│       ├── favorites/              <-- Favoritos, historial y persistencia de progreso (WatchProgress)
│       ├── profiles/               <-- Perfiles de usuario y preferencias independientes
│       ├── state_persistence/      <-- Coordinador de recuperación de sesión y ciclo de vida de app
│       ├── search/                 <-- Búsqueda global unificada con debouncing
│       ├── extensions/             <-- Motor de complementos Stremio y sandbox seguro
│       ├── p2p/                    <-- Sincronización P2P en red local
│       ├── sync/                   <-- Sincronización de datos entre dispositivos
│       ├── diagnostics/            <-- Pantalla de telemetría, logs y diagnóstico de red
│       └── home/                   <-- Pantalla principal y barra de navegación adaptativa
└── test/                           <-- Suites de tests unitarios, widgets y pruebas de integración
```

---

## 4. FLUJOS CRÍTICOS Y CONVENCIONES CLAVE

1. **Resolución de Contenidos VOD & Enrutamiento de Reproducción:**
   - Si un elemento posee un flujo HLS/MP4 genuino verificado por `_isRealDirectStream(url)`, se reproduce inmediatamente en `VideoPlayerScreen` (nativo).
   - Si el contenido pertenece a catálogos oficiales de streaming (Netflix, Prime, HBO, Disney+), se extrae o resuelve su IMDb ID (`tt...`) mediante TMDB y se abre en `VodPlayerScreen`.
   - Quedan permanentemente prohibidas las URLs dummy de prueba (como el corto *Tears of Steel* de 12:14).

2. **Propagación Centralizada de Idiomas (ES, EN, FR, DE):**
   - El estado de `mediaLanguagePreferencesProvider` gobierna el idioma preferido de audio y subtítulos.
   - `VodPlayerScreen` inyecta automáticamente los parámetros (`sub.default` y `sub`) en el servidor activo y expone un selector en vivo en la barra superior.

3. **Escudo Anti-Publicidad y Resiliencia (AdShieldEngine):**
   - Bloquea esquemas ajenos (`market://`, `itms://`) y más de 150 dominios de popunders y rastreadores publicitarios.
   - Si un servidor presenta bloqueo bot o tarda más de 7 segundos en responder, el motor de **Auto-Failover** conmuta automáticamente al siguiente servidor sin interrumpir al usuario.

4. **Inmutabilidad y Calidad de Código:**
   - Todas las entidades del dominio deben ser inmutables con métodos `copyWith`, constructores `const` y colecciones inmodificables (`List.unmodifiable`).
   - Funciones cortas (< 50 líneas) y archivos contenidos dentro del límite de mantenibilidad.
