import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/episode_entity.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/entities/platform_badge.dart';
import '../../domain/entities/season_entity.dart';

/// Catálogo curado oficial de Disney+, Pixar, Marvel, Star Wars y National Geographic
/// con carátulas, fondos y ClearLogos 100% verificados en TMDB España.
final disneyPlusCatalogProvider = Provider<List<MediaEntity>>((ref) {
  return const [
    // 1. The Mandalorian
    MediaEntity(
      id: 'disney-the-mandalorian',
      title: 'The Mandalorian',
      overview:
          'Tras la caída del Imperio, un solitario cazarrecompensas se abre paso por los confines de la galaxia lejos de la Nueva República.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/iLg3DzrwCDsHNovNaWx5JnQAsiV.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/9zcbqSxdsRMZWHYtyCd1nXPr2xq.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/umNJYUzgeOilCwFzp341ysKBgL8.svg',
      genre: 'Ciencia Ficción, Aventura, Acción',
      rating: 8.5,
      releaseYear: 2019,
      type: MediaType.series,
      platform: PlatformBadge.disneyPlus,
      trailerYoutubeKey: 'aOC8E8R_N5c',
      seasons: [
        SeasonEntity(
          seasonNumber: 1,
          name: 'Temporada 1',
          episodes: [
            EpisodeEntity(
              id: 'disney-mando-s1e1',
              title: 'Capítulo 1: El Mandaloriano',
              episodeNumber: 1,
              seasonNumber: 1,
              durationMinutes: 39,
              streamUrl: '',
              thumbnailUrl: 'https://image.tmdb.org/t/p/w500/gz1hIpFhZB8tjsdYQQt9MGgPhI.jpg',
            ),
            EpisodeEntity(
              id: 'disney-mando-s1e2',
              title: 'Capítulo 2: El Niño',
              episodeNumber: 2,
              seasonNumber: 1,
              durationMinutes: 32,
              streamUrl: '',
              thumbnailUrl: 'https://image.tmdb.org/t/p/w500/b8y9qAq2ZdU27Ua1lJxyNQbmzQE.jpg',
            ),
          ],
        ),
      ],
    ),

    // 2. Loki
    MediaEntity(
      id: 'disney-loki',
      title: 'Loki',
      overview:
          'El Dios del Engaño retoma su papel en una serie de Marvel Studios ambientada tras los sucesos de Vengadores: Endgame.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/mLNTzVTF6lREjMWYaCVrhdvnF3C.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/q3jHCb4dMfYF6ojikKuHd6LscxC.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/6yb7XUr6l7ctCwf8OJ9NN5brQ53.png',
      genre: 'Fantasía, Aventura, Ciencia Ficción',
      rating: 8.2,
      releaseYear: 2021,
      type: MediaType.series,
      platform: PlatformBadge.disneyPlus,
      trailerYoutubeKey: 'nW948Va-l10',
      seasons: [
        SeasonEntity(
          seasonNumber: 1,
          name: 'Temporada 1',
          episodes: [
            EpisodeEntity(
              id: 'disney-loki-s1e1',
              title: 'Un glorioso propósito',
              episodeNumber: 1,
              seasonNumber: 1,
              durationMinutes: 51,
              streamUrl: '',
              thumbnailUrl: 'https://image.tmdb.org/t/p/w500/gxh0k3aADsYkt9tgkfm2kGn2qQj.jpg',
            ),
          ],
        ),
      ],
    ),

    // 3. Andor
    MediaEntity(
      id: 'disney-andor',
      title: 'Andor',
      overview:
          'En una era llena de peligros, engaños e intrigas, Cassian Andor descubre cómo marcar la diferencia frente al Imperio Galáctico.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/e3cWQzBxHK803AbZGjp1feQFgyS.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/ajztm40qDPqMONaSJhQ2PaNe2Xd.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/2vyPbpZVYkYAzU8QqyGi6EmawB5.png',
      genre: 'Ciencia Ficción, Acción, Suspense',
      rating: 8.4,
      releaseYear: 2022,
      type: MediaType.series,
      platform: PlatformBadge.disneyPlus,
      trailerYoutubeKey: 'cKOegEuCcfw',
      seasons: [
        SeasonEntity(
          seasonNumber: 1,
          name: 'Temporada 1',
          episodes: [
            EpisodeEntity(
              id: 'disney-andor-s1e1',
              title: 'Kassa',
              episodeNumber: 1,
              seasonNumber: 1,
              durationMinutes: 40,
              streamUrl: '',
              thumbnailUrl: 'https://image.tmdb.org/t/p/w500/mOL38zvzT4Xu1gcFNwzhtQfQVsc.jpg',
            ),
          ],
        ),
      ],
    ),

    // 4. Bruja Escarlata y Visión (WandaVision)
    MediaEntity(
      id: 'disney-wandavision',
      title: 'WandaVision (Bruja Escarlata y Visión)',
      overview:
          'Wanda Maximoff y Visión viven una vida idílica en las afueras hasta que sospechan que nada es lo que parece.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/j2VeSZ7tncd2p8z1CeMnxbxK76b.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/cq62fLH3vwOmiaLKMqkDI86tPtH.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/pGPIQ7Gc3JrWtcgeArcuf1g3feQ.png',
      genre: 'Drama, Misterio, Ciencia Ficción',
      rating: 8.0,
      releaseYear: 2021,
      type: MediaType.series,
      platform: PlatformBadge.disneyPlus,
      trailerYoutubeKey: 'UBhlqe2KVt4',
      seasons: [
        SeasonEntity(
          seasonNumber: 1,
          name: 'Miniserie',
          episodes: [
            EpisodeEntity(
              id: 'disney-wandavision-s1e1',
              title: 'Grabado con público en directo',
              episodeNumber: 1,
              seasonNumber: 1,
              durationMinutes: 30,
              streamUrl: '',
              thumbnailUrl: 'https://image.tmdb.org/t/p/w500/cbe8l0Hnbvu07ePgoOopyWYrcdL.jpg',
            ),
          ],
        ),
      ],
    ),

    // 5. Vengadores: Endgame
    MediaEntity(
      id: 'disney-avengers-endgame',
      title: 'Avengers: Endgame (Vengadores: Endgame)',
      overview:
          'Los Vengadores restantes se reúnen por última vez para revertir el chasquido de Thanos y restaurar el equilibrio del universo.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/br6krBFpaYmCSglLBWRuhui7tPc.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/7RyHsO4yDXtBv1zUU3mTpHeQ0d5.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/pfhSNFSTFZyTgl52npRg4eszH5U.png',
      genre: 'Acción, Aventura, Ciencia Ficción',
      rating: 8.4,
      releaseYear: 2019,
      type: MediaType.movie,
      platform: PlatformBadge.disneyPlus,
      streamUrl: '',
      trailerYoutubeKey: 'TcMBFSGVi1c',
    ),

    // 6. El rey león (The Lion King)
    MediaEntity(
      id: 'disney-the-lion-king',
      title: 'El Rey León (The Lion King)',
      overview:
          'Simba huye de su reino tras perder a su padre, hasta que regresa para reclamar su lugar legítimo en el ciclo de la vida.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/b0MxU37dNmMwKtoPVYPKOZSIrIn.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/wXsQvli6tWqja51pYxXNG1LFIGV.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/oIjNoucWBbtwk4TcJfsP0kffur0.png',
      genre: 'Animación, Familia, Aventura',
      rating: 8.5,
      releaseYear: 1994,
      type: MediaType.movie,
      platform: PlatformBadge.disneyPlus,
      streamUrl: '',
      trailerYoutubeKey: '7TavVZMewpY',
    ),

    // 7. Frozen 2
    MediaEntity(
      id: 'disney-frozen-2',
      title: 'Frozen 2',
      overview:
          'Elsa, Anna, Kristoff, Olaf y Sven emprenden un viaje más allá de Arendelle para descubrir el origen de la magia de Elsa.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/jnFCk7qGGWop2DgfnJXeKLZFuBq.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/AoSZyb37ljMAxw0RdeQEBHKtgcc.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/uVLjCFRS4cv1mFijWkzeKeI16DL.png',
      genre: 'Animación, Familia, Fantasía',
      rating: 7.3,
      releaseYear: 2019,
      type: MediaType.movie,
      platform: PlatformBadge.disneyPlus,
      streamUrl: '',
      trailerYoutubeKey: 'Zi4LMpSD3Nk',
    ),

    // 8. Encanto
    MediaEntity(
      id: 'disney-encanto',
      title: 'Encanto',
      overview:
          'Mirabel Madrigal intenta salvar la magia de su extraordinaria familia en lo profundo de las montañas de Colombia.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/d0ezQ1Jz0lpNsX1skEmIvqRL7mN.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/3G1Q5xF40HkUBJXxt2DQgQzKTp5.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/3z4mBxVu66FEIPia4md4ecmwP7W.png',
      genre: 'Animación, Familia, Musical',
      rating: 7.7,
      releaseYear: 2021,
      type: MediaType.movie,
      platform: PlatformBadge.disneyPlus,
      streamUrl: '',
      trailerYoutubeKey: 'CaimKeDcudo',
    ),

    // 9. Deadpool y Lobezno
    MediaEntity(
      id: 'disney-deadpool-wolverine',
      title: 'Deadpool y Lobezno',
      overview:
          'Wade Wilson une fuerzas con Lobezno en una misión que cambiará para siempre el Universo Cinematográfico de Marvel.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/9TFSqghEHrlBMRR63yTx80Orxva.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/by8z9Fe8y7p4jo2YlW2SZDnptyT.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/8tM2mDr1dj7eaXYrMdLlop3wypw.png',
      genre: 'Acción, Comedia, Ciencia Ficción',
      rating: 7.9,
      releaseYear: 2024,
      type: MediaType.movie,
      platform: PlatformBadge.disneyPlus,
      streamUrl: '',
      trailerYoutubeKey: 'Idh8n5XuYIA',
    ),

    // 10. Del Revés 2 (Inside Out 2)
    MediaEntity(
      id: 'disney-inside-out-2',
      title: 'Del Revés 2 (Inside Out 2)',
      overview:
          'Riley entra en la adolescencia y en la sede central irrumpen nuevas emociones encabezadas por Ansiedad.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/lE3DCRI7bQgHSiIuEPcFiXpiuGV.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/p5ozvmdgsmbWe0H8Xk7Rc8SCwAB.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/2pThxAbwd3L1XQ5LpHxWmADXzTx.png',
      genre: 'Animación, Familia, Aventura',
      rating: 8.0,
      releaseYear: 2024,
      type: MediaType.movie,
      platform: PlatformBadge.disneyPlus,
      streamUrl: '',
      trailerYoutubeKey: 'VWavstJydZU',
    ),

    // 11. Coco
    MediaEntity(
      id: 'disney-coco',
      title: 'Coco',
      overview:
          'Miguel sueña con convertirse en músico y viaja accidentalmente a la mágica Tierra de los Muertos.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/vwsFGblLYxWBNjg9pdWN1Mm5YfW.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/g7CHF8gTLGooTbP4GznIGwaqAGL.jpg',
      logoUrl: 'https://image.tmdb.org/t/p/w500/A5WVnUk6qcSQla6yMsPW2nQ7VB3.png',
      genre: 'Animación, Familia, Música',
      rating: 8.2,
      releaseYear: 2017,
      type: MediaType.movie,
      platform: PlatformBadge.disneyPlus,
      streamUrl: '',
      trailerYoutubeKey: 'xlnPHG3TLX8',
    ),
  ];
});
