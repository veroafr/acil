import 'package:acil_webpage/models/event.dart';
import 'package:acil_webpage/widgets/media_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart'; // Add this import

// ─────────────────────────────────────────────────────────────────────────────
// Tarjeta individual de evento (imagen, fecha, título, resumen y diálogo)
// ─────────────────────────────────────────────────────────────────────────────
class EventCard extends StatelessWidget {
  // Event object (from the new model)
  final Event post;

  const EventCard({required this.post});

  // Helper: convierte a DateTime
  DateTime? _toDate(dynamic d) {
    if (d is DateTime) {
      debugPrint("d is DateTime");
      return d;
    }
    
    if (d is String) {
      debugPrint("d is String: $d");
      return DateTime.tryParse(d);
    }
    return null;
  }

  // Helper: nombre corto de mes en PT-BR (JAN, FEV, MAR, ...)
  String _mes(int m) {
    const meses = [
      'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
      'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
    ];
    return meses[m - 1];
  }

  // Helper: elimina etiquetas HTML y trim
  String _stripHtml(String? s) =>
      (s ?? '').replaceAll(RegExp(r'<[^>]*>'), '').trim();

  // >>> NUEVO (Opción 2): formatea HTML simple a texto plano con saltos de línea
  String _formatExcerpt(String? html) {
    if (html == null) return '';
    return html
        // Saltos de línea comunes
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n')
        // Listas simples (opcionalmente convertir <li> en viñetas)
        .replaceAll(RegExp(r'<li\s*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'</li\s*>', caseSensitive: false), '\n')
        // Eliminar el resto de etiquetas
        .replaceAll(RegExp(r'<[^>]+>'), '')
        // Unescape básico de entidades comunes
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Diálogo modal: muestra imagen destacada (si existe) y contenido completo
  // Usa Html() para renderizar el post.content (o excerpt si content es nulo)
  // ───────────────────────────────────────────────────────────────────────────
  void _showFullDialog(BuildContext context, bool isCompact) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        // Márgenes del diálogo en la pantalla
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        // Bordes redondeados para el modal
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        constraints: BoxConstraints(
          maxWidth: isCompact ? MediaQuery.of(context).size.width / 1 : MediaQuery.of(context).size.width / 2,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera con imagen destacada si existe mediaId
              if (post.featureMediaIds != null &&
                  post.featureMediaIds.isNotEmpty)
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(50),
                    topRight: Radius.circular(50),
                  ),
                  child: SizedBox(
                    height: 500,
                    width: double.infinity,
                    child: MediaImage(
                      mediaId: post.featureMediaIds.first,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else
                const SizedBox(
                  height: 180,
                  child: ColoredBox(color: Colors.black12),
                ),

              // Contenido textual del modal
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Título del post (sin HTML)
                    Text(
                      _stripHtml(post.title),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF160754),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Contenido completo en HTML (o excerpt como fallback)
                    Html(
                      data: post.content ?? post.excerpt ?? '',
                      style: {
                        "body": Style(
                          fontSize: FontSize(16),
                          color: Colors.black87,
                        ),
                      },
                    ),

                    const SizedBox(height: 16),

                    // Botón para cerrar el diálogo
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFF160754),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          "Fechar",
                          style: TextStyle(
                            color: Color.fromARGB(255, 255, 255, 255),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Process event dates (dataInicio and dataFin)
    final startDate = _toDate(post.dataInicio);
    final endDate = _toDate(post.dataFin);
    final bool isCompact = MediaQuery.of(context).size.width < 1250;

    // Helper to format date as "DD MMM"
    String _formatDate(DateTime? d) {
      if (d == null) return '--';
      return '${d.day}'.padLeft(2, '0') + ' ' + _mes(d.month);
    }

    final startText = _formatDate(startDate);
    final endText = _formatDate(endDate);

    return Material(
      elevation: 0,
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showFullDialog(context, isCompact),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Zona de imagen destacada ────────────────────────────────────
            Expanded(
              child: (post.featureMediaIds != null &&
                  post.featureMediaIds.isNotEmpty)
                  ? MediaImage(
                      mediaId: post.featureMediaIds.first,
                      fit: BoxFit.cover,
                    )
                  : const SizedBox(
                      height: 180,
                      child: ColoredBox(color: Colors.black12),
                    ),
            ),

            // ─── Zona de texto (fecha, título, excerpt, botón) ───────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Chip de fechas (dataInicio - dataFin)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF160754),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '$startText - $endText',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Título del evento (máx 2 líneas, con elipsis)
                    Text(
                      _stripHtml(post.title),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF160754),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Excerpt con saltos de línea preservados
                    Text(
                      _formatExcerpt(post.excerpt),
                      maxLines: 2,
                      overflow: TextOverflow.fade,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                        height: 2,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Botón para ver el texto completo
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _showFullDialog(context, isCompact),
                        style: TextButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          backgroundColor: const Color(0xFF160754),
                        ),
                        child: const Text(
                          'Ver completo',
                          style: TextStyle(
                            color: Color.fromARGB(255, 255, 255, 255),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
