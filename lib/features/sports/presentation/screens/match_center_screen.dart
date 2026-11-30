import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/actionable_state_view.dart';
import '../../../iptv/presentation/providers/iptv_providers.dart';
import '../../data/services/match_linking_service.dart';
import '../../domain/entities/match_entity.dart';
import '../providers/sports_providers.dart';
import '../widgets/match_card.dart';

class MatchCenterScreen extends ConsumerStatefulWidget {
  const MatchCenterScreen({super.key});

  @override
  ConsumerState<MatchCenterScreen> createState() => _MatchCenterScreenState();
}

class _MatchCenterScreenState extends ConsumerState<MatchCenterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCompetition = 'Todas';

  // Partidos internacionales y nacionales en directo y próximos con escudos oficiales
  final List<MatchEntity> _baseMatches = [
    // --- EN VIVO (LIVE) ---
    MatchEntity(
      id: 'ucl-1',
      leagueName: 'UEFA Champions League',
      localTeam: 'Real Madrid',
      awayTeam: 'Manchester City',
      localBadgeUrl: 'https://crests.football-data.org/86.png',
      awayBadgeUrl: 'https://crests.football-data.org/65.png',
      status: MatchStatus.live,
      score: '2 - 1',
      startTime: DateTime.now().subtract(const Duration(minutes: 68)),
    ),
    MatchEntity(
      id: 'ucl-2',
      leagueName: 'UEFA Champions League',
      localTeam: 'FC Barcelona',
      awayTeam: 'Bayern Múnich',
      localBadgeUrl: 'https://crests.football-data.org/81.png',
      awayBadgeUrl: 'https://crests.football-data.org/5.png',
      status: MatchStatus.live,
      score: '1 - 1',
      startTime: DateTime.now().subtract(const Duration(minutes: 42)),
    ),
    MatchEntity(
      id: 'ucl-3',
      leagueName: 'UEFA Champions League',
      localTeam: 'Paris Saint-Germain',
      awayTeam: 'Borussia Dortmund',
      localBadgeUrl: 'https://crests.football-data.org/524.png',
      awayBadgeUrl: 'https://crests.football-data.org/4.png',
      status: MatchStatus.live,
      score: '2 - 0',
      startTime: DateTime.now().subtract(const Duration(minutes: 81)),
    ),
    MatchEntity(
      id: 'laliga-1',
      leagueName: 'LaLiga EA Sports',
      localTeam: 'Atlético de Madrid',
      awayTeam: 'Sevilla FC',
      localBadgeUrl: 'https://crests.football-data.org/78.png',
      awayBadgeUrl: 'https://crests.football-data.org/559.png',
      status: MatchStatus.live,
      score: '2 - 0',
      startTime: DateTime.now().subtract(const Duration(minutes: 75)),
    ),
    MatchEntity(
      id: 'laliga-2',
      leagueName: 'LaLiga EA Sports',
      localTeam: 'Athletic Club',
      awayTeam: 'Real Sociedad',
      localBadgeUrl: 'https://crests.football-data.org/77.png',
      awayBadgeUrl: 'https://crests.football-data.org/92.png',
      status: MatchStatus.live,
      score: '1 - 2',
      startTime: DateTime.now().subtract(const Duration(minutes: 55)),
    ),
    MatchEntity(
      id: 'laliga-3',
      leagueName: 'LaLiga EA Sports',
      localTeam: 'Real Betis',
      awayTeam: 'Valencia CF',
      localBadgeUrl: 'https://crests.football-data.org/90.png',
      awayBadgeUrl: 'https://crests.football-data.org/95.png',
      status: MatchStatus.live,
      score: '0 - 0',
      startTime: DateTime.now().subtract(const Duration(minutes: 24)),
    ),
    MatchEntity(
      id: 'prem-1',
      leagueName: 'Premier League',
      localTeam: 'Arsenal',
      awayTeam: 'Liverpool',
      localBadgeUrl: 'https://crests.football-data.org/57.png',
      awayBadgeUrl: 'https://crests.football-data.org/64.png',
      status: MatchStatus.live,
      score: '2 - 2',
      startTime: DateTime.now().subtract(const Duration(minutes: 62)),
    ),
    MatchEntity(
      id: 'prem-2',
      leagueName: 'Premier League',
      localTeam: 'Chelsea',
      awayTeam: 'Manchester United',
      localBadgeUrl: 'https://crests.football-data.org/61.png',
      awayBadgeUrl: 'https://crests.football-data.org/66.png',
      status: MatchStatus.live,
      score: '1 - 1',
      startTime: DateTime.now().subtract(const Duration(minutes: 34)),
    ),
    MatchEntity(
      id: 'seriea-1',
      leagueName: 'Serie A',
      localTeam: 'Inter Milan',
      awayTeam: 'Juventus',
      localBadgeUrl: 'https://crests.football-data.org/108.png',
      awayBadgeUrl: 'https://crests.football-data.org/109.png',
      status: MatchStatus.live,
      score: '1 - 0',
      startTime: DateTime.now().subtract(const Duration(minutes: 50)),
    ),

    // --- PRÓXIMOS PARTIDOS (UPCOMING) ---
    MatchEntity(
      id: 'laliga-clasico',
      leagueName: 'LaLiga EA Sports',
      localTeam: 'Real Madrid',
      awayTeam: 'FC Barcelona',
      localBadgeUrl: 'https://crests.football-data.org/86.png',
      awayBadgeUrl: 'https://crests.football-data.org/81.png',
      status: MatchStatus.upcoming,
      startTime: DateTime.now().add(const Duration(hours: 3, minutes: 30)),
    ),
    MatchEntity(
      id: 'prem-next',
      leagueName: 'Premier League',
      localTeam: 'Manchester City',
      awayTeam: 'Arsenal',
      localBadgeUrl: 'https://crests.football-data.org/65.png',
      awayBadgeUrl: 'https://crests.football-data.org/57.png',
      status: MatchStatus.upcoming,
      startTime: DateTime.now().add(const Duration(hours: 5)),
    ),

    // --- FINALIZADOS (FINISHED) ---
    MatchEntity(
      id: 'ucl-fin',
      leagueName: 'UEFA Champions League',
      localTeam: 'Borussia Dortmund',
      awayTeam: 'Atlético de Madrid',
      localBadgeUrl: 'https://crests.football-data.org/4.png',
      awayBadgeUrl: 'https://crests.football-data.org/78.png',
      status: MatchStatus.finished,
      score: '3 - 2',
      startTime: DateTime.now().subtract(const Duration(hours: 4)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<MatchEntity> _filterMatches(List<MatchEntity> matches) {
    if (_selectedCompetition == 'Todas') return matches;
    return matches.where((m) => m.leagueName == _selectedCompetition).toList();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<MatchEntity>>>(footballMatchesProvider(null), (previous, next) {
      final matches = next.asData?.value;
      if (matches == null) return;
      final chs = ref.read(iptvChannelsProvider).asData?.value ?? [];
      final preWarm = ref.read(sportsPreWarmServiceProvider);
      final now = DateTime.now();

      for (final m in matches) {
        final linked = MatchLinkingService.linkBroadcastChannels(match: m, channels: chs);
        final enriched = m.copyWith(broadcastLinks: linked);
        if (preWarm.shouldPreWarmMatch(match: enriched, currentTime: now) && linked.isNotEmpty) {
          preWarm.preWarmMatchSignals(match: enriched, candidates: linked);
        }
      }
    });

    final channels = ref.watch(iptvChannelsProvider).asData?.value ?? [];
    final matchesAsync = ref.watch(footballMatchesProvider(null));
    final baseMatches = matchesAsync.asData?.value ?? _baseMatches;

    // Enlazar dinámicamente señales IPTV a cada partido mediante fuzzy matching (puro y síncrono)
    final enrichedMatches = baseMatches.map((m) {
      final linkedSources = MatchLinkingService.linkBroadcastChannels(
        match: m,
        channels: channels,
      );
      return m.copyWith(broadcastLinks: linkedSources);
    }).toList();

    final filtered = _filterMatches(enrichedMatches);
    final liveMatches = filtered.where((m) => m.isLive).toList();
    final upcomingMatches =
        filtered.where((m) => m.status == MatchStatus.upcoming).toList();
    final finishedMatches =
        filtered.where((m) => m.status == MatchStatus.finished).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF181818),
        title: const Row(
          children: [
            Icon(Icons.sports_soccer, color: AppTheme.primary),
            SizedBox(width: 8),
            Text(
              'Match Center Internacional',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('EN VIVO (${liveMatches.length})'),
                ],
              ),
            ),
            Tab(text: 'PRÓXIMOS (${upcomingMatches.length})'),
            Tab(text: 'FINALIZADOS (${finishedMatches.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filtro por Competición
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                'Todas',
                'UEFA Champions League',
                'LaLiga EA Sports',
                'Premier League',
                'Serie A',
              ].map((comp) {
                final isSelected = _selectedCompetition == comp;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(comp),
                    selected: isSelected,
                    selectedColor: AppTheme.primary.withValues(alpha: 0.25),
                    checkmarkColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    backgroundColor: const Color(0xFF222222),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color:
                            isSelected ? AppTheme.primary : Colors.transparent,
                      ),
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _selectedCompetition = comp;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. Tab En Vivo
                _buildMatchList(liveMatches,
                    emptyMessage: 'No hay partidos en juego ahora mismo'),
                // 2. Tab Próximos
                _buildMatchList(upcomingMatches,
                    emptyMessage: 'No hay partidos programados próximamente'),
                // 3. Tab Finalizados
                _buildMatchList(finishedMatches,
                    emptyMessage: 'No hay partidos finalizados recientes'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchList(List<MatchEntity> matches,
      {required String emptyMessage}) {
    if (matches.isEmpty) {
      return ActionableStateView(
        icon: Icons.sports_soccer_rounded,
        title: emptyMessage,
        message: _selectedCompetition != 'Todas'
            ? 'No hay eventos en la competición "$_selectedCompetition".'
            : 'Los marcadores se actualizan automáticamente en tiempo real.',
        primaryActionLabel: _selectedCompetition != 'Todas'
            ? 'Ver todas las competiciones'
            : 'Actualizar marcadores',
        onPrimaryAction: () {
          setState(() {
            _selectedCompetition = 'Todas';
          });
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        return MatchCard(match: match);
      },
    );
  }
}
