import 'dart:convert';
import 'package:http/http.dart' as http;

class PixService {
  /// URL base do WordPress, ex:
  /// http://mandramirezport-himalayas.nord:8080  (SEM barra no final)
  final String baseUrl;

  /// Token JWT (se algum endpoint precisar)
  final String? jwtToken;

  PixService(
    String rawBaseUrl, {
    this.jwtToken,
  }) : baseUrl = rawBaseUrl.endsWith('/')
            ? rawBaseUrl.substring(0, rawBaseUrl.length - 1)
            : rawBaseUrl;

  /// Monta headers padrão, incluindo Authorization se o token existir
  Map<String, String> _buildHeaders({String contentType = 'application/json'}) {
    return {
      'Content-Type': contentType,
      'Accept': 'application/json',
      if (jwtToken != null && jwtToken!.isNotEmpty)
        'Authorization': 'Bearer $jwtToken',
    };
  }

  /// Gera um pagamento PIX
  /// Esperado retorno: { qrCode, qrCodeBase64, pixCopyPaste, amount, expiresAt, ... }
  Future<Map<String, dynamic>> createPixPayment({
    required double amount,
    required String description,
    String? payerEmail,
    String? registrationId, // opcional: vincular registro ↔ pagamento
    required String recaptchaToken, // token do reCAPTCHA vindo do Flutter
  }) async {
    if (baseUrl.isEmpty) {
      throw Exception('WP_BASE_URL não configurada.');
    }

    // 👇 AGORA BATE NO NAMESPACE CERTO DO PLUGIN
    final uri = Uri.parse('$baseUrl/wp-json/acil-pix/v1/pix/create');

    final body = {
      'amount': amount,
      'description': description,
      'payer_email': payerEmail,
      if (registrationId != null) 'registration_id': registrationId,
      // o plugin PHP está lendo "$params['recaptcha_token']"
      'recaptcha_token': recaptchaToken,
    };

    final response = await http.post(
      uri,
      headers: _buildHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        'Erro ao criar pagamento PIX '
        '(HTTP ${response.statusCode}): ${response.body}',
      );
    }
  }

  /// Verifica o status de um pagamento PIX pelo ID/txid
  /// Esperado retorno de status: 'pending', 'approved', 'cancelled', etc.
  Future<String> checkPaymentStatus(String paymentId) async {
    if (baseUrl.isEmpty) {
      throw Exception('WP_BASE_URL não configurada.');
    }

    // 👇 Também ajustado para acil-pix/v1
    final uri =
        Uri.parse('$baseUrl/wp-json/acil-pix/v1/pix/status/$paymentId');

    final response = await http.get(
      uri,
      headers: _buildHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['status'] ?? '').toString();
    } else {
      throw Exception(
        'Erro ao verificar status PIX '
        '(HTTP ${response.statusCode}): ${response.body}',
      );
    }
  }
}
