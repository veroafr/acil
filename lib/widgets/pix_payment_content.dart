// lib/widgets/pix_payment_content.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/device_type.dart';

class PixPaymentContent extends StatelessWidget {
  final Map<String, dynamic> pixData;

  const PixPaymentContent({
    super.key,
    required this.pixData,
  });

  @override
  Widget build(BuildContext context) {
    final mobile = isMobileDevice(context);

    final String? pixCopyPaste = pixData['pixCopyPaste'] as String?;
    final String? qrCodeBase64 = pixData['qrCodeBase64'] as String?;

    if (mobile) {
      // 📱 MOBILE → mostrar chave copiable
      return _PixMobileView(pixCopyPaste: pixCopyPaste ?? '');
    } else {
      // 💻 DESKTOP / WEB → mostrar QR (y opcionalmente la chave también)
      return _PixDesktopView(
        qrCodeBase64: qrCodeBase64,
        pixCopyPaste: pixCopyPaste,
      );
    }
  }
}

class _PixMobileView extends StatelessWidget {
  final String pixCopyPaste;

  const _PixMobileView({required this.pixCopyPaste});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Pague com PIX',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          'Copie a chave PIX abaixo e cole no aplicativo do seu banco.',
        ),
        const SizedBox(height: 12),
        SelectableText(
          pixCopyPaste,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: pixCopyPaste));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Chave PIX copiada')),
            );
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copiar chave PIX'),
        ),
      ],
    );
  }
}

class _PixDesktopView extends StatelessWidget {
  final String? qrCodeBase64;
  final String? pixCopyPaste;

  const _PixDesktopView({
    this.qrCodeBase64,
    this.pixCopyPaste,
  });

  @override
  Widget build(BuildContext context) {
    Uint8List? qrBytes;
    if (qrCodeBase64 != null && qrCodeBase64!.isNotEmpty) {
      try {
        qrBytes = base64Decode(qrCodeBase64!);
      } catch (_) {
        qrBytes = null;
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Pague com PIX',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          'Aponte a câmera do seu aplicativo bancário para o QR Code abaixo.',
        ),
        const SizedBox(height: 16),

        if (qrBytes != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Image.memory(
              qrBytes,
              width: 220,
              height: 220,
              fit: BoxFit.contain,
            ),
          )
        else
          const Text(
            'Não foi possível carregar o QR Code. Use a chave PIX abaixo.',
            textAlign: TextAlign.center,
          ),

        const SizedBox(height: 16),

        if (pixCopyPaste != null && pixCopyPaste!.isNotEmpty)
          Column(
            children: [
              const Text(
                'Ou use a chave PIX:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SelectableText(
                pixCopyPaste!,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
      ],
    );
  }
}
