import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../extensions/domain/entities/subtitle_track.dart';
import '../../../extensions/presentation/providers/extension_providers.dart';
import '../../data/services/platform_catalog_service.dart';
import '../../domain/entities/media_entity.dart';

/// Hoja Desplegable de Selección de Subtítulos Automáticos (OpenSubtitles v3 Addon)
class SubtitlesSheet extends ConsumerStatefulWidget {
  final String title;
  final String type; // 'movie' o 'series'
  final String imdbId;
  final int? season;
  final int? episode;
  final ValueChanged<SubtitleTrack> onSubtitleSelected;
  final VoidCallback? onDisableSubtitles;

  const SubtitlesSheet({
    super.key,
    required this.title,
    required this.type,
    required this.imdbId,
    this.season,
    this.episode,
    required this.onSubtitleSelected,
    this.onDisableSubtitles,
  });

  @override
  ConsumerState<SubtitlesSheet> createState() => _SubtitlesSheetState();
}

class _SubtitlesSheetState extends ConsumerState<SubtitlesSheet> {
  late String _currentId;
  bool _isResolvingId = false;

  @override
  void initState() {
    super.initState();
    _currentId = widget.imdbId;
    _isResolvingId = !_currentId.startsWith('tt') && _currentId.isNotEmpty;
    if (_isResolvingId) {
      _resolveImdbId();
    }
  }

  Future<void> _resolveImdbId() async {
    try {
      final catalog = ref.read(platformCatalogServiceProvider);
      final media = MediaEntity(
        id: widget.imdbId,
        title: widget.title,
        type: widget.type == 'series' ? MediaType.series : MediaType.movie,
      );
      final resolved = await catalog.resolveImdbId(media);
      if (resolved.isNotEmpty && mounted) {
        setState(() {
          _currentId = resolved;
          _isResolvingId = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isResolvingId = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var queryId = _currentId;
    final isSeries = widget.type == 'series' || widget.season != null;
    if (isSeries) {
      final s = widget.season ?? 1;
      final e = widget.episode ?? 1;
      if (!queryId.contains(':')) {
        queryId = '$_currentId:$s:$e';
      }
    }
    final query = SubtitleQueryParams(type: isSeries ? 'series' : 'movie', id: queryId);
    final subsAsync = _isResolvingId ? null : ref.watch(addonSubtitlesProvider(query));

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.amberAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.subtitles_rounded, color: Colors.amberAccent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subtítulos Automáticos (${widget.title})',
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _isResolvingId
                          ? 'Resolviendo ID IMDb para OpenSubtitles v3...'
                          : 'Inyección vía OpenSubtitles v3 Oficial ($queryId)',
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white60, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 12),
          if (widget.onDisableSubtitles != null) ...[
            ListTile(
              dense: true,
              leading: const Icon(Icons.subtitles_off_rounded, color: Colors.redAccent, size: 22),
              title: const Text(
                'Desactivar Subtítulos',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              onTap: () {
                widget.onDisableSubtitles!();
                Navigator.of(context).pop();
              },
            ),
            const Divider(color: Colors.white10, height: 1),
          ],
          if (_isResolvingId || subsAsync == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
                    SizedBox(height: 12),
                    Text(
                      'Resolviendo identificador IMDb para OpenSubtitles...',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          else
            subsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
                    SizedBox(height: 12),
                    Text(
                      'Buscando subtítulos sincronizados en OpenSubtitles...',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No se pudieron cargar los subtítulos: $err',
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            data: (tracks) {
              if (tracks.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No hay pistas de subtítulos disponibles para este título.',
                      style: TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  ),
                );
              }

              return ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: tracks.length,
                  separatorBuilder: (_, _) => const Divider(color: Colors.white10, height: 1),
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    final isSpanish = track.langCode.startsWith('es') || track.langCode == 'spa';

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      leading: Icon(
                        Icons.closed_caption_rounded,
                        color: isSpanish ? Colors.greenAccent : Colors.white70,
                        size: 24,
                      ),
                      title: Text(
                        track.label,
                        style: TextStyle(
                          color: isSpanish ? Colors.greenAccent : Colors.white,
                          fontSize: 13,
                          fontWeight: isSpanish ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        'Codificación: ${track.encoding} • Addon: ${track.sourceAddonId.split(".").last}',
                        style: const TextStyle(color: Colors.white38, fontSize: 10),
                      ),
                      trailing: const Icon(Icons.download_rounded, color: Colors.white38, size: 18),
                      onTap: () {
                        widget.onSubtitleSelected(track);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
