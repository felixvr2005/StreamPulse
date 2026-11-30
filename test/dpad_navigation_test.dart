import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/iptv_providers.dart';
import 'package:iptv_stream_app/features/iptv/presentation/screens/channel_catalog_screen.dart';

void main() {
  testWidgets('Prompt 26: D-Pad and Keyboard Remote Navigation on Smart TV',
      (WidgetTester tester) async {
    final sampleChannels = List.generate(
      30,
      (index) => ChannelEntity(
        id: 'tv-$index',
        name: 'Canal TV $index HD',
        urlStream: 'https://stream.example.com/live/$index.m3u8',
        category: index.isEven ? 'Deportes' : 'Cine',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          iptvChannelsProvider.overrideWith(
            (ref) => sampleChannels,
          ),
        ],
        child: const MaterialApp(
          home: ChannelCatalogScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verificar que la pantalla se renderiza
    expect(find.text('Catálogo de Canales (Paginación 60fps)'), findsOneWidget);
    expect(find.text('Canal TV 0 HD'), findsOneWidget);

    // Simular pulsaciones del mando a distancia de Smart TV (D-Pad)
    // 1. Flecha Abajo para enfocar elementos
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    // 2. Flecha Derecha para navegar en filtros horizontales
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    // 3. Tecla Select / Enter para seleccionar
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();

    // 4. Flecha Abajo hacia la lista de canales
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsWidgets);
  });
}
