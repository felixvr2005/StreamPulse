import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/community_localization/presentation/providers/community_localization_providers.dart';

extension LocalizationExtension on BuildContext {
  /// Devuelve la traducción para [key] usando las traducciones activas del paquete comunitario/base.
  String tr(String key, {Map<String, dynamic>? args}) {
    try {
      final container = ProviderScope.containerOf(this, listen: false);
      final state = container.read(communityLocalizationNotifierProvider);
      return state.translations.translate(key, args: args);
    } catch (_) {
      return key;
    }
  }
}

class AppLocalizations {
  final Locale locale;
  final Map<String, String> translations;

  const AppLocalizations(this.locale, this.translations);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  String translate(String key, {Map<String, dynamic>? args}) {
    var text = translations[key] ?? key;
    if (args != null && args.isNotEmpty) {
      args.forEach((k, v) {
        text = text.replaceAll('{$k}', v.toString());
      });
    }
    return text;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  final Map<String, String> translations;

  const AppLocalizationsDelegate(this.translations);

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale, translations);
  }

  @override
  bool shouldReload(covariant AppLocalizationsDelegate oldDelegate) {
    return oldDelegate.translations != translations;
  }
}
