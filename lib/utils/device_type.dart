// lib/utils/device_type.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Retorna true se o app estiver em um contexto "mobile":
/// - Android / iOS nativo
/// - OU Web com largura de tela pequena (por exemplo, celular no navegador)
bool isMobileDevice(BuildContext context) {
  if (!kIsWeb) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return true;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return false;
      default:
        return false;
    }
  }

  // Se for Web: usa a largura da tela como heurística
  final width = MediaQuery.of(context).size.width;
  return width < 700; // < 700px = tratamos como mobile
}

/// Retorna true se o app estiver em "desktop-like":
/// - Windows / macOS / Linux
/// - OU Web com tela larga (notebook / PC)
bool isDesktopLike(BuildContext context) {
  if (!kIsWeb) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
        return true;
      default:
        return false;
    }
  }

  final width = MediaQuery.of(context).size.width;
  return width >= 700;
}
