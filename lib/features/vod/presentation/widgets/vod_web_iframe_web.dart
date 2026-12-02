import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../../../../core/network/url_security_validator.dart';
import '../../data/services/ad_shield_engine.dart';
import '../helpers/vod_server_resolver_helper.dart';

/// Widget de iframe para Flutter Web con sandbox reforzado y actualización reactiva de src.
class VodWebIframeWidget extends StatefulWidget {
  final String url;
  final String viewKey;

  const VodWebIframeWidget({
    super.key,
    required this.url,
    required this.viewKey,
  });

  @override
  State<VodWebIframeWidget> createState() => _VodWebIframeWidgetState();
}

class _VodWebIframeWidgetState extends State<VodWebIframeWidget> {
  late final String _viewType;
  web.HTMLIFrameElement? _iframe;

  @override
  void initState() {
    super.initState();
    _viewType = 'streampulse-iframe-${widget.viewKey}-${DateTime.now().microsecondsSinceEpoch}';
    _registerFactory();
  }

  void _registerFactory() {
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) {
        final iframe = web.HTMLIFrameElement()
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.backgroundColor = '#000000'
          ..allow = 'autoplay; fullscreen; encrypted-media; picture-in-picture'
          ..allowFullscreen = true
          ..referrerPolicy = 'no-referrer'
          ..setAttribute('sandbox', 'allow-scripts allow-same-origin allow-forms allow-presentation');

        _applySafeUrl(iframe, widget.url);
        _iframe = iframe;
        return iframe;
      },
    );
  }

  void _applySafeUrl(web.HTMLIFrameElement iframe, String url) {
    final isAllowed = UrlSecurityValidator.isSafeExternalUrl(url) &&
        !AdShieldEngine().isBlockedDomain(url) &&
        !VodServerResolverHelper.isKnownAd(url);

    if (isAllowed) {
      iframe.src = url;
    } else {
      iframe.src = 'about:blank';
    }
  }

  @override
  void didUpdateWidget(covariant VodWebIframeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url && _iframe != null) {
      _applySafeUrl(_iframe!, widget.url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}

Widget buildVodWebIframe({
  required String viewId,
  required String url,
}) {
  return VodWebIframeWidget(
    key: ValueKey('iframe-$viewId-$url'),
    viewKey: viewId,
    url: url,
  );
}
