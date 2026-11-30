import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/widgets/actionable_state_view.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/video_player_state.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/player_error_overlay.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/vod_player_overlays.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayer extends Mock implements Player {}
class MockVideoController extends Mock implements VideoController {}

void main() {
  group('ActionableStateView Widget Tests (TDD)', () {
    testWidgets('renders OLED styling, title, diagnostic reason, and primary action button', (tester) async {
      // Arrange
      bool primaryClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.black,
            body: ActionableStateView(
              icon: Icons.signal_wifi_bad_rounded,
              title: 'Error de conexión con el servidor',
              message: 'El stream no respondió tras 3 intentos (Timeout HTTP 504).',
              primaryActionLabel: 'Reintentar señal',
              onPrimaryAction: () {
                primaryClicked = true;
              },
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(ActionableStateView), findsOneWidget);
      expect(find.byIcon(Icons.signal_wifi_bad_rounded), findsOneWidget);
      expect(find.text('Error de conexión con el servidor'), findsOneWidget);
      expect(find.text('El stream no respondió tras 3 intentos (Timeout HTTP 504).'), findsOneWidget);
      expect(find.text('Reintentar señal'), findsOneWidget);

      // Act
      await tester.tap(find.text('Reintentar señal'));
      await tester.pump();

      // Assert
      expect(primaryClicked, isTrue);
    });

    testWidgets('renders both primary and secondary actions when secondary is provided', (tester) async {
      // Arrange
      bool primaryClicked = false;
      bool secondaryClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ActionableStateView(
              icon: Icons.tv_off_rounded,
              title: 'Canal fuera de línea',
              message: 'La señal está inactiva temporalmente.',
              primaryActionLabel: 'Cambiar servidor',
              onPrimaryAction: () => primaryClicked = true,
              secondaryActionLabel: 'Reintentar',
              onSecondaryAction: () => secondaryClicked = true,
              errorCode: 'ERR_STREAM_OFFLINE',
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Cambiar servidor'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('ERR_STREAM_OFFLINE'), findsOneWidget);

      // Act & Assert Primary
      await tester.tap(find.text('Cambiar servidor'));
      await tester.pump();
      expect(primaryClicked, isTrue);

      // Act & Assert Secondary
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      expect(secondaryClicked, isTrue);
    });

    testWidgets('handles null message and optional widgets without overflows', (tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ActionableStateView(
              icon: Icons.inbox_rounded,
              title: 'No hay elementos guardados',
              primaryActionLabel: 'Explorar catálogo',
              onPrimaryAction: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('No hay elementos guardados'), findsOneWidget);
      expect(find.text('Explorar catálogo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('ActionableStateView Overlay Integration Tests (TDD)', () {
    testWidgets('PlayerErrorOverlay integrates ActionableStateView cleanly', (tester) async {
      // Arrange
      final mockPlayer = MockPlayer();
      final mockController = MockVideoController();
      bool nextServerCalled = false;
      bool retryCalled = false;

      final state = VideoPlayerState(
        player: mockPlayer,
        controller: mockController,
        sources: const [
          StreamSource(url: 'https://s1.test/live.m3u8', label: 'Server 1'),
          StreamSource(url: 'https://s2.test/live.m3u8', label: 'Server 2'),
        ],
        errorMessage: 'Error de decodificación de vídeo',
        hasRenderedFirstFrame: false,
        isPlaying: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlayerErrorOverlay(
              playerState: state,
              onNextServer: () => nextServerCalled = true,
              onRetry: () => retryCalled = true,
              onOpenServerSelector: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(ActionableStateView), findsOneWidget);
      expect(find.text('Error de decodificación de vídeo'), findsOneWidget);

      // Act
      await tester.tap(find.text('Probar siguiente servidor'));
      await tester.pump();
      expect(nextServerCalled, isTrue);

      await tester.tap(find.text('Reintentar señal'));
      await tester.pump();
      expect(retryCalled, isTrue);
    });

    testWidgets('VodErrorOverlay integrates ActionableStateView cleanly', (tester) async {
      // Arrange
      bool retryCalled = false;
      bool nextServerCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VodErrorOverlay(
              serverShortName: 'AutoEmbed Fast',
              currentServerIndex: 0,
              totalServers: 3,
              onRetry: () => retryCalled = true,
              onNextServer: () => nextServerCalled = true,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(ActionableStateView), findsOneWidget);
      expect(find.textContaining('AutoEmbed Fast'), findsOneWidget);

      // Act
      await tester.tap(find.text('Reintentar conexión'));
      await tester.pump();
      expect(retryCalled, isTrue);

      await tester.tap(find.text('Siguiente servidor'));
      await tester.pump();
      expect(nextServerCalled, isTrue);
    });
  });
}
