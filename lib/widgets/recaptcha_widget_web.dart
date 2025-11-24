// lib/widgets/recaptcha_widget_web.dart

import 'dart:async';
import 'dart:convert';

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

// Disponível apenas em Flutter Web; este arquivo só é usado quando
// dart.library.html está presente (via export condicional).
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Implementação web do reCAPTCHA.
/// Só é usada quando dart.library.html está disponível
/// (veja recaptcha_widget.dart).
class RecaptchaWidget extends StatefulWidget {
  final ValueChanged<String> onVerified;

  const RecaptchaWidget({
    super.key,
    required this.onVerified,
  });

  @override
  State<RecaptchaWidget> createState() => _RecaptchaWidgetState();
}

class _RecaptchaWidgetState extends State<RecaptchaWidget> {
  static bool _viewRegistered = false;
  StreamSubscription<html.MessageEvent>? _sub;

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      // Registra o viewType apenas uma vez
      if (!_viewRegistered) {
        ui_web.platformViewRegistry.registerViewFactory(
          'recaptcha-view',
          (int viewId) {
            final iframe = html.IFrameElement()
              ..src = 'recaptcha.html' // arquivo em /web
              ..style.border = '0'
              ..style.width = '100%'
              ..style.height = '80px';

            return iframe;
          },
        );
        _viewRegistered = true;
      }

      // Ouve mensagens vindas do recaptcha.html (window.postMessage)
      _sub = html.window.onMessage.listen((event) {
        try {
          final data = event.data;
          Map<String, dynamic>? map;

          if (data is String) {
            map = jsonDecode(data) as Map<String, dynamic>;
          } else if (data is Map) {
            map = Map<String, dynamic>.from(data);
          }

          if (map != null &&
              map['type'] == 'recaptcha' &&
              map['token'] is String) {
            final token = map['token'] as String;
            widget.onVerified(token);
          }
        } catch (_) {
          // Se vier algo estranho, ignora
        }
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      // Segurança extra, embora este arquivo só seja usado na Web
      return const SizedBox.shrink();
    }

    return const SizedBox(
      height: 80,
      child: HtmlElementView(viewType: 'recaptcha-view'),
    );
  }
}
