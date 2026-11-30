import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:media_kit/media_kit.dart';

import 'core/localization/app_localizations.dart';
import 'core/performance/app_image_cache_manager.dart';
import 'core/storage/isar_service.dart';
import 'core/storage/web_isar.dart';
import 'core/theme/app_theme.dart';
import 'features/ai_core/presentation/providers/ai_controller_provider.dart';
import 'features/auth/presentation/providers/auth_gate_provider.dart';
import 'features/auth/presentation/screens/login_gate_screen.dart';
import 'features/community_localization/presentation/providers/community_localization_providers.dart';
import 'features/diagnostics/presentation/screens/debug_console_screen.dart';
import 'features/profiles/presentation/screens/profile_selection_screen.dart';
import 'features/theme/presentation/providers/theme_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Captura de errores globales en producción para evitar pantallas rojas o grises (Prompt 18)
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.instance.error(
      'Error no capturado en Flutter Engine: $error',
      stack.toString(),
    );
    return true; // Controlado, no colapsar la app
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    AppLogger.instance.error(
      'Error en construcción de Widget: ${details.exception}',
      details.stack.toString(),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF121212),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: AppTheme.primary, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Error en la reproducción',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  details.exceptionAsString(),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  textAlign: TextAlign.center,
                  maxLines: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };

  // 2. Inicializar motor de reproducción multimedia nativo
  try {
    MediaKit.ensureInitialized();
  } catch (e, st) {
    AppLogger.instance.error('Error inicializando MediaKit: $e', st.toString());
  }

  // 3. Inicializar políticas de caché de memoria RAM para 60/120 FPS
  try {
    AppImageCacheManager.init();
  } catch (e, st) {
    AppLogger.instance.error('Error inicializando ImageCache: $e', st.toString());
  }

  // 4. Inicializar base de datos local Isar
  Isar isar;
  try {
    isar = await IsarService.init();
  } catch (e, st) {
    AppLogger.instance.error('Error inicializando Isar: $e', st.toString());
    isar = WebIsar();
  }

  runApp(
    ProviderScope(
      overrides: [
        isarProvider.overrideWithValue(isar),
      ],
      child: const IptvStreamApp(),
    ),
  );
}

class IptvStreamApp extends ConsumerWidget {
  const IptvStreamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeConfig = ref.watch(themeConfigProvider);
    final locState = ref.watch(communityLocalizationNotifierProvider);
    final authState = ref.watch(authGateProvider);
    if (authState.isAuthenticated) {
      // Arranque autónomo de la IA Local solo tras autenticar para no frenar el login
      ref.watch(streamPulseAiControllerProvider.select((s) => s.isInitialized));
    }

    return MaterialApp(
      title: 'StreamPulse IPTV & VOD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(themeConfig),
      locale: Locale(locState.activeLanguageCode.split('-').first),
      localizationsDelegates: [
        AppLocalizationsDelegate(locState.translations.translations),
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
      ],
      home: authState.isAuthenticated
          ? const ProfileSelectionScreen()
          : const LoginGateScreen(),
    );
  }
}
