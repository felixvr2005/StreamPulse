import 'package:flutter/material.dart';
import '../../../../core/network/header_profile.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';
import '../../domain/entities/grand_prix_weekend.dart';
import '../../domain/entities/camera_feed_entity.dart';
import '../../domain/entities/alternative_signal_entity.dart';
import '../../domain/entities/signal_quality_tier.dart';

class PaddockScreen extends StatefulWidget {
  final GrandPrixWeekend? grandPrix;

  const PaddockScreen({super.key, this.grandPrix});

  @override
  State<PaddockScreen> createState() => _PaddockScreenState();
}

class _PaddockScreenState extends State<PaddockScreen> {
  late int _selectedCategoryIndex; // 0 = F1, 1 = MotoGP
  late GrandPrixWeekend _currentGp;
  late GpSession _selectedSession;

  static final GrandPrixWeekend _f1GrandPrix = GrandPrixWeekend(
    id: 'f1-montmelo',
    name: 'Gran Premio de España (F1)',
    category: 'Fórmula 1',
    circuitName: 'Circuit de Barcelona-Catalunya',
    countryFlag: '🇪🇸',
    sessions: [
      GpSession(
        name: 'Libres 1 & 2',
        startTime: DateTime.now().subtract(const Duration(hours: 3)),
        cameraFeeds: const [
          StreamSource(
            label: 'Señal Principal F1 HD',
            url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'Teledeporte Motor & Paddock',
            url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'A Spor Motor & Deportes HD',
            url: 'https://rnttwmjcin.turknet.ercdn.net/lcpmvefbyo/aspor/aspor.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
        ],
      ),
      GpSession(
        name: 'Clasificación Pole',
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
        cameraFeeds: const [
          StreamSource(
            label: 'Señal Oficial Clasificación HD',
            url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'Teledeporte Clasificación',
            url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'Canal Internacional Deportes',
            url: 'https://rnttwmjcin.turknet.ercdn.net/lcpmvefbyo/aspor/aspor.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
        ],
      ),
      GpSession(
        name: 'Carrera Oficial (En Vivo)',
        startTime: DateTime.now().subtract(const Duration(minutes: 25)),
        cameraFeeds: const [
          StreamSource(
            label: 'Señal Carrera Principal HD',
            url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'Teledeporte Directo HD',
            url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'TVE La 1 HD (Directo Deportes)',
            url: 'https://rtvelivestream.rtve.es/rtvesec/la1/la1_main_dvr.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'A Spor Deportes Internacional HD',
            url: 'https://rnttwmjcin.turknet.ercdn.net/lcpmvefbyo/aspor/aspor.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
        ],
      ),
    ],
  );

  static final GrandPrixWeekend _motoGpGrandPrix = GrandPrixWeekend(
    id: 'motogp-jerez',
    name: 'Gran Premio de España (MotoGP)',
    category: 'MotoGP',
    circuitName: 'Circuito de Jerez-Ángel Nieto',
    countryFlag: '🇪🇸',
    sessions: [
      GpSession(
        name: 'Warm Up & Prácticas',
        startTime: DateTime.now().subtract(const Duration(hours: 4)),
        cameraFeeds: const [
          StreamSource(
            label: 'Señal Principal MotoGP HD',
            url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'Teledeporte Paddock HD',
            url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
        ],
      ),
      GpSession(
        name: 'Carrera Sprint',
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
        cameraFeeds: const [
          StreamSource(
            label: 'Señal Oficial Sprint HD',
            url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'Teledeporte Sprint Directo',
            url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
        ],
      ),
      GpSession(
        name: 'Gran Carrera MotoGP (En Vivo)',
        startTime: DateTime.now().subtract(const Duration(minutes: 15)),
        cameraFeeds: const [
          StreamSource(
            label: 'Señal Principal MotoGP HD',
            url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'Teledeporte Gran Premio HD',
            url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'TVE La 1 HD (Directo Deportes)',
            url: 'https://rtvelivestream.rtve.es/rtvesec/la1/la1_main_dvr.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
          StreamSource(
            label: 'A Spor Deportes Internacional HD',
            url: 'https://rnttwmjcin.turknet.ercdn.net/lcpmvefbyo/aspor/aspor.m3u8',
            headerProfile: HeaderProfile.sportsLive,
          ),
        ],
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    if (widget.grandPrix != null) {
      _currentGp = widget.grandPrix!;
      _selectedCategoryIndex =
          _currentGp.category.toLowerCase().contains('moto') ? 1 : 0;
    } else {
      _selectedCategoryIndex = 0;
      _currentGp = _f1GrandPrix;
    }
    _selectedSession =
        _currentGp.currentOrNextSession ?? _currentGp.sessions.last;
  }

  void _switchCategory(int index) {
    setState(() {
      _selectedCategoryIndex = index;
      _currentGp = index == 0 ? _f1GrandPrix : _motoGpGrandPrix;
      _selectedSession =
          _currentGp.currentOrNextSession ?? _currentGp.sessions.last;
    });
  }

  @override
  Widget build(BuildContext context) {
    final gp = _currentGp;

    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161616),
        title: const Text(
          'Motorsport Hub (F1 & MotoGP)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selector de Disciplina: Fórmula 1 vs MotoGP
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1F1F1F),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _switchCategory(0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedCategoryIndex == 0
                              ? AppTheme.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.sports_motorsports,
                                color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'FÓRMULA 1',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _switchCategory(1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedCategoryIndex == 1
                              ? const Color(0xFFE52020)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.two_wheeler,
                                color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'MOTOGP',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cabecera del Paddock con circuito y categoría
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _selectedCategoryIndex == 0
                      ? const [Color(0xFF2C0A0D), Color(0xFF1A1A1A)]
                      : const [Color(0xFF1E0A2C), Color(0xFF1A1A1A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          gp.category.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(
                        gp.countryFlag,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    gp.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    gp.circuitName,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                          color: Colors.greenAccent.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.circle,
                            color: Colors.greenAccent, size: 8),
                        const SizedBox(width: 6),
                        Text(
                          'EN VIVO: ${_selectedSession.name}',
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Selector de Sesiones (Prácticas, Clasificación, Carrera)
            const Text(
              'Sesiones del Fin de Semana',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: gp.sessions.length,
                itemBuilder: (context, index) {
                  final s = gp.sessions[index];
                  final isSelected = s.name == _selectedSession.name;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(s.name),
                      selected: isSelected,
                      selectedColor: AppTheme.primary,
                      backgroundColor: const Color(0xFF202020),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedSession = s);
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),

            // Cuadrícula Multi-Cámara (Prompt 14: Señal Oficial, Onboards, Telemetría)
            const Text(
              'Señales y Cámaras Disponibles (Multi-Feed HD)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),

            if (_selectedSession.cameraFeeds.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.0),
                  child: Text(
                    'Las cámaras se activarán al comenzar la sesión.',
                    style: TextStyle(color: Colors.white38),
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _selectedSession.cameraFeeds.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
                itemBuilder: (context, feedIndex) {
                  final feed = _selectedSession.cameraFeeds[feedIndex];

                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      final multiFeeds = _selectedSession.cameraFeeds.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final f = entry.value;
                        final l = f.label.toLowerCase();
                        CameraAngleType angle = CameraAngleType.main;
                        int? dNum;
                        String? dName;
                        if (l.contains('onboard')) {
                          angle = CameraAngleType.onboard;
                          final isMoto = _selectedCategoryIndex == 1 ||
                              gp.category.toLowerCase().contains('moto');
                          if (isMoto) {
                            dNum = 93;
                            dName = 'Marc Márquez';
                          } else {
                            dNum = 14;
                            dName = 'Fernando Alonso';
                          }
                        } else if (l.contains('pit') || l.contains('box')) {
                          angle = CameraAngleType.pitlane;
                        } else if (l.contains('tiempo') || l.contains('telemet')) {
                          angle = CameraAngleType.timing;
                        }
                        return CameraFeedEntity(
                          id: 'paddock-cam-$idx',
                          name: f.label,
                          angleType: angle,
                          streamSource: f,
                          driverNumber: dNum,
                          driverName: dName,
                        );
                      }).toList();

                      final altSignals = _selectedSession.cameraFeeds.map((f) {
                        return AlternativeSignalEntity(
                          id: 'alt-paddock-${f.url.hashCode}',
                          name: f.label,
                          streamSource: f,
                          tier: SignalQualityTier.fromResolution(label: f.label),
                        );
                      }).toList();

                      PlayerLaunchCoordinator.instance.pushPlayerRoute(
                        Navigator.of(context),
                        MaterialPageRoute<void>(
                          builder: (_) => VideoPlayerScreen(
                            title: '${gp.name} - ${feed.label}',
                            sources: [
                              feed,
                              ..._selectedSession.cameraFeeds.where((f) => f != feed),
                            ],
                            logoUrl: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/international/red-bull-tv-int.png',
                            multiFeeds: multiFeeds,
                            alternativeSignals: altSignals,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            feed.label.toLowerCase().contains('onboard')
                                ? Icons.videocam
                                : feed.label.toLowerCase().contains('telemet') ||
                                        feed.label.toLowerCase().contains('tiempo')
                                    ? Icons.analytics
                                    : Icons.tv,
                            color: AppTheme.primary,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            feed.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
