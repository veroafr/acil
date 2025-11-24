// lib/widgets/recaptcha_widget_stub.dart

import 'package:flutter/material.dart';

/// Versão "vazia" do reCAPTCHA para plataformas não-web
/// (Android, iOS, desktop). Aqui não mostramos nada.
class RecaptchaWidget extends StatelessWidget {
  final ValueChanged<String> onVerified;

  const RecaptchaWidget({
    super.key,
    required this.onVerified,
  });

  @override
  Widget build(BuildContext context) {
    // Em mobile/desktop não renderizamos o captcha
    return const SizedBox.shrink();
  }
}
