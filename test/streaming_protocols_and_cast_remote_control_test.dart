import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/features/cast/data/adapters/airplay_protocol_adapter.dart';
import 'package:iptv_stream_app/features/cast/data/adapters/dlna_upnp_protocol_adapter.dart';
import 'package:iptv_stream_app/features/cast/data/adapters/generic_smart_tv_adapter.dart';
import 'package:iptv_stream_app/features/cast/data/adapters/google_cast_protocol_adapter.dart';
import 'package:iptv_stream_app/features/cast/data/datasources/upnp_soap_client.dart';
import 'package:iptv_stream_app/features/cast/data/services/cast_service.dart';
import 'package:iptv_stream_app/features/cast/domain/entities/cast_device_entity.dart';
import 'package:iptv_stream_app/features/cast/domain/entities/media_metadata_entity.dart';
import 'package:iptv_stream_app/features/cast/domain/entities/remote_playback_state.dart';
import 'package:iptv_stream_app/features/cast/presentation/providers/remote_playback_coordinator.dart';
import 'package:iptv_stream_app/features/cast/presentation/widgets/cast_dialog.dart';
import 'package:iptv_stream_app/features/cast/presentation/widgets/cast_remote_control_sheet.dart';
import 'package:iptv_stream_app/features/cast/presentation/widgets/cast_sync_indicator.dart';
import 'package:iptv_stream_app/features/cast/presentation/widgets/cast_transport_controls.dart';
import 'package:iptv_stream_app/features/cast/presentation/widgets/cast_volume_slider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prompt 76: RemotePlaybackState & MediaMetadataEntity Domain Tests', () {
    test('RemotePlaybackState formats duration and calculates progress correctly', () {
      final state = RemotePlaybackState(
        status: RemotePlayerStatus.playing,
        currentPosition: const Duration(minutes: 5, seconds: 30),
        totalDuration: const Duration(minutes: 20),
        volume: 0.85,
        lastSyncTimestamp: DateTime(2026, 11, 19, 20, 0),
      );

      expect(state.isPlaying, isTrue);
      expect(state.isPaused, isFalse);
      expect(state.positionFormatted, equals('05:30'));
      expect(state.durationFormatted, equals('20:00'));
      expect(state.progressPercent, closeTo(0.275, 0.001));
    });

    test('RemotePlaybackState formats hours correctly when duration > 1 hour', () {
      final state = RemotePlaybackState(
        currentPosition: const Duration(hours: 1, minutes: 23, seconds: 45),
        totalDuration: const Duration(hours: 2, minutes: 30),
        lastSyncTimestamp: DateTime(2026, 11, 19, 20, 0),
      );

      expect(state.positionFormatted, equals('01:23:45'));
      expect(state.durationFormatted, equals('02:30:00'));
    });

    test('RemotePlaybackState serialization roundtrip preserves all fields', () {
      final original = RemotePlaybackState(
        status: RemotePlayerStatus.paused,
        currentPosition: const Duration(seconds: 150),
        totalDuration: const Duration(seconds: 3600),
        volume: 0.5,
        isMuted: true,
        mediaUrl: 'https://cdn.example.com/stream.m3u8',
        mediaTitle: 'Gran Premio de Mónaco',
        syncLatencyMs: 42,
        lastSyncTimestamp: DateTime(2026, 11, 19, 20, 15),
      );

      final json = original.toJson();
      final restored = RemotePlaybackState.fromJson(json);

      expect(restored.status, equals(original.status));
      expect(restored.currentPosition, equals(original.currentPosition));
      expect(restored.totalDuration, equals(original.totalDuration));
      expect(restored.volume, equals(original.volume));
      expect(restored.isMuted, isTrue);
      expect(restored.mediaTitle, equals('Gran Premio de Mónaco'));
      expect(restored.syncLatencyMs, equals(42));
    });

    test('MediaMetadataEntity identifies HLS content and serializes properly', () {
      const hls = MediaMetadataEntity(
        url: 'https://stream.iptv.com/live/ch1/index.m3u8',
        title: 'Canal Deportes HD',
      );
      expect(hls.isHls, isTrue);

      const mp4 = MediaMetadataEntity(
        url: 'https://vod.stream.com/movies/film.mp4',
        title: 'Película 4K',
        contentType: 'video/mp4',
      );
      expect(mp4.isHls, isFalse);

      final json = mp4.toJson();
      final restored = MediaMetadataEntity.fromJson(json);
      expect(restored.url, equals(mp4.url));
      expect(restored.title, equals(mp4.title));
      expect(restored.contentType, equals('video/mp4'));
    });
  });

  group('Prompt 76: GoogleCastProtocolAdapter Tests', () {
    test('GoogleCastProtocolAdapter sends valid CastV2 JSON messages and commands', () async {
      final sentMessages = <Map<String, dynamic>>[];

      final adapter = GoogleCastProtocolAdapter(
        customSender: (namespace, payload) async {
          sentMessages.add(payload);
          return {'response': 'OK', 'mediaSessionId': 100};
        },
      );

      const device = CastDeviceEntity(
        id: 'chromecast-1',
        name: 'Chromecast Salón',
        protocol: CastProtocol.chromecast,
        host: '192.168.1.15',
      );

      final connected = await adapter.connect(device);
      expect(connected, isTrue);
      expect(sentMessages.first['type'], equals('CONNECT'));

      const media = MediaMetadataEntity(
        url: 'https://test.com/stream.m3u8',
        title: 'Partido en Directo',
        startPosition: Duration(seconds: 45),
      );

      await adapter.loadMedia(media);
      expect(sentMessages.any((m) => m['type'] == 'LOAD'), isTrue);

      await adapter.pause();
      expect(sentMessages.any((m) => m['type'] == 'PAUSE'), isTrue);

      await adapter.play();
      expect(sentMessages.any((m) => m['type'] == 'PLAY'), isTrue);

      await adapter.seek(const Duration(minutes: 2));
      expect(sentMessages.any((m) => m['type'] == 'SEEK'), isTrue);

      await adapter.setVolume(0.7);
      expect(sentMessages.any((m) => m['type'] == 'SET_VOLUME'), isTrue);

      await adapter.stop();
      expect(sentMessages.any((m) => m['type'] == 'STOP'), isTrue);

      adapter.dispose();
    });
  });

  group('Prompt 76: DlnaUpnpProtocolAdapter & UpnpSoapClient Tests', () {
    test('UpnpSoapClient generates correct SOAP XML envelopes and parses GetPositionInfo', () async {
      final sentPayloads = <String>[];

      final client = UpnpSoapClient(
        customPoster: (url, action, body) async {
          sentPayloads.add(body);
          if (action.contains('GetPositionInfo')) {
            return '<s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/">'
                '<s:Body>'
                '<u:GetPositionInfoResponse xmlns:u="urn:schemas-upnp-org:service:AVTransport:1">'
                '<TrackDuration>01:45:00</TrackDuration>'
                '<RelTime>00:15:30</RelTime>'
                '</u:GetPositionInfoResponse>'
                '</s:Body>'
                '</s:Envelope>';
          }
          return '<s:Envelope><s:Body><u:Response/></s:Body></s:Envelope>';
        },
      );

      final setUriSuccess = await client.setAvTransportUri(
        controlUrl: 'http://192.168.1.50:8080/upnp/AVTransport',
        mediaUrl: 'https://test.com/movie.mp4',
        title: 'Cine Premium',
      );
      expect(setUriSuccess, isTrue);
      expect(sentPayloads.first.contains('SetAVTransportURI'), isTrue);
      expect(sentPayloads.first.contains('DIDL-Lite'), isTrue);

      final seekSuccess = await client.seek(
        'http://192.168.1.50:8080/upnp/AVTransport',
        const Duration(minutes: 10, seconds: 5),
      );
      expect(seekSuccess, isTrue);
      expect(sentPayloads.any((p) => p.contains('<Target>00:10:05</Target>')), isTrue);

      final posInfo = await client.getPositionInfo('http://192.168.1.50:8080/upnp/AVTransport');
      expect(posInfo, isNotNull);
      expect(posInfo!['TrackDuration'], equals(const Duration(hours: 1, minutes: 45)));
      expect(posInfo['RelTime'], equals(const Duration(minutes: 15, seconds: 30)));
    });

    test('DlnaUpnpProtocolAdapter connects and controls DLNA Smart TV', () async {
      final client = UpnpSoapClient(
        customPoster: (url, action, body) async => '<Response/>',
      );

      final adapter = DlnaUpnpProtocolAdapter(soapClient: client);

      const device = CastDeviceEntity(
        id: 'dlna-tv',
        name: 'LG OLED Smart TV',
        protocol: CastProtocol.dlna,
        host: '192.168.1.40',
        controlUrl: 'http://192.168.1.40:8080/control',
      );

      await adapter.connect(device);
      expect(adapter.currentState.status, equals(RemotePlayerStatus.idle));

      const media = MediaMetadataEntity(
        url: 'https://test.com/stream.m3u8',
        title: 'Champions League',
      );

      final loadSuccess = await adapter.loadMedia(media);
      expect(loadSuccess, isTrue);
      expect(adapter.currentState.status, equals(RemotePlayerStatus.playing));

      await adapter.setVolume(0.65);
      expect(adapter.currentState.volume, equals(0.65));

      await adapter.setMute(true);
      expect(adapter.currentState.isMuted, isTrue);

      await adapter.pause();
      expect(adapter.currentState.status, equals(RemotePlayerStatus.paused));

      await adapter.stop();
      expect(adapter.currentState.status, equals(RemotePlayerStatus.stopped));

      adapter.dispose();
    });
  });

  group('Prompt 76: AirPlayProtocolAdapter & GenericSmartTvAdapter Tests', () {
    test('AirPlayProtocolAdapter sends REST commands and handles playback control', () async {
      final endpoints = <String>[];

      final adapter = AirPlayProtocolAdapter(
        customPoster: (endpoint, params) async {
          endpoints.add(endpoint);
          return '<plist/>';
        },
      );

      const device = CastDeviceEntity(
        id: 'apple-tv',
        name: 'Apple TV 4K',
        protocol: CastProtocol.airplay,
        host: '192.168.1.80',
      );

      await adapter.connect(device);
      expect(adapter.currentState.status, equals(RemotePlayerStatus.idle));

      await adapter.loadMedia(const MediaMetadataEntity(url: 'https://test.com/stream.m3u8', title: 'AirPlay'));
      expect(endpoints.contains('/play'), isTrue);

      await adapter.pause();
      expect(endpoints.contains('/rate'), isTrue);

      await adapter.seek(const Duration(seconds: 120));
      expect(endpoints.contains('/scrub'), isTrue);

      await adapter.setVolume(0.8);
      expect(endpoints.contains('/volume'), isTrue);

      await adapter.stop();
      expect(endpoints.contains('/stop'), isTrue);

      adapter.dispose();
    });

    test('GenericSmartTvAdapter dispatches commands to Smart TVs', () async {
      final actions = <String>[];

      final adapter = GenericSmartTvAdapter(
        customHandler: (action, params) async {
          actions.add(action);
          return true;
        },
      );

      const device = CastDeviceEntity(
        id: 'tizen-tv',
        name: 'Samsung Tizen TV',
        protocol: CastProtocol.genericSmartTv,
        host: '192.168.1.90',
      );

      await adapter.connect(device);
      await adapter.loadMedia(const MediaMetadataEntity(url: 'https://test.com/live', title: 'Samsung Live'));
      await adapter.play();
      await adapter.pause();
      await adapter.seek(const Duration(minutes: 5));
      await adapter.setVolume(0.5);
      await adapter.setMute(false);
      await adapter.stop();

      expect(actions, containsAll(['LOAD', 'PLAY', 'PAUSE', 'SEEK', 'SET_VOLUME', 'SET_MUTE', 'STOP']));
      adapter.dispose();
    });
  });

  group('Prompt 76: RemotePlaybackCoordinator & Anti-Drift Synchronization Tests', () {
    test('RemotePlaybackCoordinator coordinates transport commands and optimistic updates', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final coordinator = container.read(remotePlaybackCoordinatorProvider.notifier);

      final mockAdapter = GenericSmartTvAdapter();
      const device = CastDeviceEntity(
        id: 'test-device',
        name: 'Smart TV Test',
        protocol: CastProtocol.genericSmartTv,
        host: '192.168.1.100',
      );

      await coordinator.attachDevice(device, overrideAdapter: mockAdapter);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(remotePlaybackCoordinatorProvider).status, equals(RemotePlayerStatus.idle));

      await coordinator.loadMedia(const MediaMetadataEntity(
        url: 'https://stream.com/feed.m3u8',
        title: 'Informativo 24H',
        startPosition: Duration(seconds: 30),
      ));

      expect(container.read(remotePlaybackCoordinatorProvider).status, equals(RemotePlayerStatus.playing));
      expect(container.read(remotePlaybackCoordinatorProvider).mediaTitle, equals('Informativo 24H'));

      await coordinator.seekBy(const Duration(seconds: 10));
      expect(container.read(remotePlaybackCoordinatorProvider).currentPosition.inSeconds, equals(40));

      await coordinator.seekBy(const Duration(seconds: -15));
      expect(container.read(remotePlaybackCoordinatorProvider).currentPosition.inSeconds, equals(25));

      await coordinator.setVolume(0.60);
      expect(container.read(remotePlaybackCoordinatorProvider).volume, equals(0.60));

      await coordinator.togglePlayPause();
      expect(container.read(remotePlaybackCoordinatorProvider).isPaused, isTrue);

      await coordinator.togglePlayPause();
      expect(container.read(remotePlaybackCoordinatorProvider).isPlaying, isTrue);

      await coordinator.disconnect();
      expect(container.read(remotePlaybackCoordinatorProvider).hasActiveMedia, isFalse);
    });
  });

  group('Prompt 76: Presentation Layer & Responsive Multi-Viewport Widget Tests', () {
    testWidgets('CastSyncIndicator renders latency and status correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CastSyncIndicator(latencyMs: 35),
          ),
        ),
      );

      expect(find.text('Sincronizado • 35ms'), findsOneWidget);
    });

    testWidgets('CastVolumeSlider changes volume and toggles mute', (tester) async {
      double vol = 0.5;
      bool muted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (ctx, setState) => CastVolumeSlider(
                volume: vol,
                isMuted: muted,
                onVolumeChanged: (v) => setState(() => vol = v),
                onMuteToggled: () => setState(() => muted = !muted),
              ),
            ),
          ),
        ),
      );

      expect(find.text('50%'), findsOneWidget);
      await tester.tap(find.byType(IconButton));
      await tester.pump();
      expect(find.text('Mute'), findsOneWidget);
    });

    testWidgets('CastTransportControls triggers play, pause, seek and stop callbacks', (tester) async {
      bool playPauseTapped = false;
      bool seekBackTapped = false;
      bool seekForwardTapped = false;
      bool stopTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CastTransportControls(
              isPlaying: true,
              onPlayPause: () => playPauseTapped = true,
              onSeekBackward: () => seekBackTapped = true,
              onSeekForward: () => seekForwardTapped = true,
              onStop: () => stopTapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.pause_rounded));
      expect(playPauseTapped, isTrue);

      await tester.tap(find.byIcon(Icons.replay_10_rounded));
      expect(seekBackTapped, isTrue);

      await tester.tap(find.byIcon(Icons.forward_10_rounded));
      expect(seekForwardTapped, isTrue);

      await tester.tap(find.byIcon(Icons.stop_rounded));
      expect(stopTapped, isTrue);
    });

    testWidgets('CastRemoteControlSheet renders with zero overflow on Mobile (390 x 844)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: CastRemoteControlSheet(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Transmitiendo ahora'), findsOneWidget);
      expect(find.byType(CastTransportControls), findsOneWidget);
      expect(find.byType(CastVolumeSlider), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CastRemoteControlSheet renders with zero overflow on Tablet (820 x 1180)', (tester) async {
      tester.view.physicalSize = const Size(820, 1180);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: CastRemoteControlSheet(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Transmitiendo ahora'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CastRemoteControlSheet renders with zero overflow on Smart TV (1920 x 1080)', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: CastRemoteControlSheet(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Transmitiendo ahora'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CastDialog renders protocol filters and device items', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: CastDialog(
                currentMediaUrl: 'https://test.com/stream.m3u8',
                currentMediaTitle: 'Prueba de Emisión',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Transmitir a Pantalla'), findsOneWidget);
      expect(find.text('AirPlay Nativo'), findsOneWidget);
      expect(find.text('Chromecast'), findsOneWidget);
      expect(find.text('DLNA'), findsOneWidget);
      expect(find.text('Smart TV'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap on filter chip 'Chromecast'
      await tester.tap(find.text('Chromecast'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Prompt 76: Entity & Adapter Deep Coverage Tests', () {
    test('CastDeviceEntity copyWith, toJson, fromJson, operator == and toString', () {
      const original = CastDeviceEntity(
        id: 'dev-1',
        name: 'Smart TV Salon',
        protocol: CastProtocol.genericSmartTv,
        host: '192.168.1.10',
        port: 8080,
        controlUrl: 'http://192.168.1.10:8080/ctl',
        avTransportUrl: 'http://192.168.1.10:8080/av',
        renderingControlUrl: 'http://192.168.1.10:8080/rc',
        serviceType: 'AVTransport',
      );

      final json = original.toJson();
      final restored = CastDeviceEntity.fromJson(json);

      expect(restored.id, equals('dev-1'));
      expect(restored.name, equals('Smart TV Salon'));
      expect(restored.protocol, equals(CastProtocol.genericSmartTv));
      expect(restored.endpoint, equals('192.168.1.10:8080'));
      expect(restored == original, isTrue);
      expect(restored.hashCode, equals(original.hashCode));
      expect(restored.toString(), contains('Smart TV Salon'));

      final modified = original.copyWith(name: 'Nuevo Nombre', port: 9000);
      expect(modified.name, equals('Nuevo Nombre'));
      expect(modified.port, equals(9000));
    });

    test('MediaMetadataEntity copyWith, operator ==, hashCode and toString', () {
      const meta = MediaMetadataEntity(
        url: 'https://test.com/stream.m3u8',
        title: 'Canal Noticias',
        posterUrl: 'https://test.com/poster.jpg',
        startPosition: Duration(seconds: 15),
        subtitleUrl: 'https://test.com/sub.srt',
      );

      final copy = meta.copyWith(title: 'Canal 24H');
      expect(copy.title, equals('Canal 24H'));
      expect(copy.url, equals(meta.url));
      expect(meta == meta.copyWith(), isTrue);
      expect(meta.hashCode, equals(meta.copyWith().hashCode));
      expect(meta.toString(), contains('Canal Noticias'));
    });

    test('GoogleCastProtocolAdapter disconnect and status query with status list', () async {
      final adapter = GoogleCastProtocolAdapter(
        customSender: (namespace, payload) async {
          if (payload['type'] == 'GET_STATUS') {
            return {
              'status': [
                {
                  'currentTime': 45.5,
                  'media': {'duration': 180.0},
                }
              ]
            };
          }
          return {'status': 'OK'};
        },
      );

      const device = CastDeviceEntity(
        id: 'chromecast-status',
        name: 'Cast Test',
        protocol: CastProtocol.chromecast,
        host: '10.0.0.5',
      );

      await adapter.connect(device);
      await adapter.loadMedia(const MediaMetadataEntity(url: 'https://test.com/live', title: 'Live'));
      final status = await adapter.queryCurrentStatus();
      expect(status.currentPosition.inSeconds, equals(45));
      expect(status.totalDuration.inSeconds, equals(180));

      await adapter.disconnect();
      expect(adapter.currentState.hasActiveMedia, isFalse);
      adapter.dispose();
    });

    test('DlnaUpnpProtocolAdapter disconnect, status query and failed loadMedia', () async {
      final client = UpnpSoapClient(
        customPoster: (url, action, body) async {
          if (action.contains('GetPositionInfo')) {
            return '<s:Envelope><s:Body><u:GetPositionInfoResponse>'
                '<TrackDuration>00:50:00</TrackDuration>'
                '<RelTime>00:05:00</RelTime>'
                '</u:GetPositionInfoResponse></s:Body></s:Envelope>';
          }
          if (action.contains('SetAVTransportURI')) {
            return null; // Forzar error
          }
          return '<s:Envelope><s:Body><u:Ok/></s:Body></s:Envelope>';
        },
      );

      final adapter = DlnaUpnpProtocolAdapter(soapClient: client);
      const device = CastDeviceEntity(
        id: 'dlna-err',
        name: 'DLNA Test',
        protocol: CastProtocol.dlna,
        host: '10.0.0.8',
      );

      await adapter.connect(device);
      final success = await adapter.loadMedia(const MediaMetadataEntity(url: 'https://test.com/live', title: 'Live'));
      expect(success, isFalse);
      expect(adapter.currentState.status, equals(RemotePlayerStatus.error));

      await adapter.disconnect();
      adapter.dispose();
    });

    test('AirPlayProtocolAdapter disconnect and status query', () async {
      final adapter = AirPlayProtocolAdapter(
        customPoster: (endpoint, params) async => '<plist/>',
      );

      const device = CastDeviceEntity(
        id: 'airplay-test',
        name: 'AirPlay Living Room',
        protocol: CastProtocol.airplay,
        host: '10.0.0.12',
      );

      await adapter.connect(device);
      await adapter.loadMedia(const MediaMetadataEntity(url: 'https://test.com/stream', title: 'AirPlay Live'));
      final status = await adapter.queryCurrentStatus();
      expect(status.lastSyncTimestamp, isNotNull);

      await adapter.disconnect();
      expect(adapter.currentState.hasActiveMedia, isFalse);
      adapter.dispose();
    });

    test('RemotePlaybackState helpers and copyWith branches', () {
      final state = RemotePlaybackState(
        status: RemotePlayerStatus.buffering,
        currentPosition: Duration.zero,
        totalDuration: Duration.zero,
        lastSyncTimestamp: DateTime.now(),
      );

      expect(state.isBuffering, isTrue);
      expect(state.progressPercent, equals(0.0));

      final updated = state.copyWith(
        status: RemotePlayerStatus.stopped,
        errorMessage: 'Error de red',
      );
      expect(updated.status, equals(RemotePlayerStatus.stopped));
      expect(updated.errorMessage, equals('Error de red'));
    });
  });

  group('Prompt 76: CastService and CastState End-to-End Tests', () {
    test('CastState copyWith handles clearConnectedDevice properly', () {
      const device = CastDeviceEntity(
        id: 'tv-1',
        name: 'Samsung TV',
        protocol: CastProtocol.genericSmartTv,
        host: '192.168.1.50',
      );

      final state = const CastState().copyWith(
        isScanning: true,
        availableDevices: [device],
        connectedDevice: device,
        isCasting: true,
        currentMediaUrl: 'https://cdn.com/stream.m3u8',
        currentMediaTitle: 'Test Channel',
      );

      expect(state.isScanning, isTrue);
      expect(state.availableDevices.length, equals(1));
      expect(state.connectedDevice, equals(device));
      expect(state.isCasting, isTrue);

      final clearedState = state.copyWith(
        clearConnectedDevice: true,
        clearMedia: true,
        isCasting: false,
      );

      expect(clearedState.connectedDevice, isNull);
      expect(clearedState.isCasting, isFalse);
      expect(clearedState.currentMediaUrl, isNull);
      expect(clearedState.currentMediaTitle, isNull);
      expect(clearedState.availableDevices.length, equals(1));
    });

    test('CastService startDiscovery discovers default and smart devices', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final castService = container.read(castServiceProvider.notifier);
      expect(container.read(castServiceProvider).isScanning, isFalse);

      await castService.startDiscovery();

      final state = container.read(castServiceProvider);
      expect(state.isScanning, isFalse);
      expect(state.availableDevices, isNotEmpty);
      expect(
        state.availableDevices.any((d) => d.protocol == CastProtocol.chromecast),
        isTrue,
      );
      expect(
        state.availableDevices.any((d) => d.protocol == CastProtocol.airplay),
        isTrue,
      );
    });

    test('CastService lifecycle: connect, castMedia, stopCasting and disconnect', () async {
      final container = ProviderContainer(
        overrides: [
          remotePlaybackCoordinatorProvider.overrideWith(
            () => RemotePlaybackCoordinator(
              adapterFactory: (protocol) => GoogleCastProtocolAdapter(
                customSender: (channel, message) async => null,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final castService = container.read(castServiceProvider.notifier);

      // Verify cannot cast when no device is connected
      final failCast = await castService.castMedia(
        url: 'https://test.com/stream.m3u8',
        title: 'No Device Stream',
      );
      expect(failCast, isFalse);

      // Connect device
      const targetDevice = CastDeviceEntity(
        id: 'chromecast_living_room',
        name: 'Salón Principal (Google Cast)',
        protocol: CastProtocol.chromecast,
        host: '192.168.1.105',
        port: 8009,
      );

      final connectSuccess = await castService.connect(targetDevice);
      expect(connectSuccess, isTrue);
      expect(container.read(castServiceProvider).connectedDevice?.id, equals(targetDevice.id));

      // Cast media
      final castSuccess = await castService.castMedia(
        url: 'https://stream.provider.com/live/ch1.m3u8',
        title: 'Fútbol En Directo',
        posterUrl: 'https://stream.provider.com/poster.jpg',
      );
      expect(castSuccess, isTrue);

      final castingState = container.read(castServiceProvider);
      expect(castingState.isCasting, isTrue);
      expect(castingState.currentMediaTitle, equals('Fútbol En Directo'));
      expect(castingState.currentMediaUrl, equals('https://stream.provider.com/live/ch1.m3u8'));

      // Coordinator remote state should reflect playing
      final coordinatorState = container.read(remotePlaybackCoordinatorProvider);
      expect(coordinatorState.status, equals(RemotePlayerStatus.playing));
      expect(coordinatorState.mediaTitle, equals('Fútbol En Directo'));

      // Stop casting
      await castService.stopCasting();
      expect(container.read(castServiceProvider).isCasting, isFalse);
      expect(container.read(castServiceProvider).currentMediaUrl, isNull);

      // Disconnect
      await castService.disconnect();
      expect(container.read(castServiceProvider).connectedDevice, isNull);
    });
  });
}
