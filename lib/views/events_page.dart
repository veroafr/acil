// lib/views/events_page.dart

// ─────────────────────────────────────────────────────────────────────────────
// Imports de widgets y paquetes usados en la pantalla de Eventos
// ─────────────────────────────────────────────────────────────────────────────
import 'package:acil_webpage/models/event.dart';
import 'package:acil_webpage/viewmodels/event_viewmodel.dart';
import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:provider/provider.dart';
import 'package:flutter_html/flutter_html.dart';

import 'package:acil_webpage/viewmodels/post_viewmodel.dart';
import 'package:acil_webpage/widgets/acil_header.dart';
import 'package:acil_webpage/widgets/acil_footer.dart';
import 'package:acil_webpage/widgets/media_image.dart';
import 'package:acil_webpage/widgets/event_card.dart';

// ID de la categoría "Eventos" en WordPress (ajustar según el backend)
const int kEventsCategoryId = 6;

// ─────────────────────────────────────────────────────────────────────────────
class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  // Helper: convierte dinámicos a DateTime (acepta DateTime o String ISO)
  DateTime? _toDate(dynamic d) {
    if (d is DateTime) return d;
    if (d is String) return DateTime.tryParse(d);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Color de fondo general de la pantalla
    const bg = Color(0xFFFAFAFA);

    // Layout responsive: considera "compacto" si el ancho es menor a 900
    final isCompact = MediaQuery.of(context).size.width < 1250;

    // ChangeNotifierProvider: inyecta PostViewModel y carga events de la categoría
    return ChangeNotifierProvider(
      create: (_) => EventViewModel()..loadEvents(categoryId: kEventsCategoryId)/*PostViewModel()..loadevents(categoryId: kEventsCategoryId)*/,
      child: Scaffold(
        // Drawer lateral solo en pantallas angostas (mobile/tablet)
        drawer: isCompact ? const AcilDrawer(currentRoute: "/events") : null,

        // Color de fondo del Scaffold
        backgroundColor: bg,

        // AppBar custom de la app (logo/menú, etc.)
        appBar: AcilHeader(currentRoute: '/events'),

        // Cuerpo principal de la pantalla
        body: Column(
          children: [
            // Expanded: ocupa todo el espacio disponible (el footer va dentro del scroll)
            Expanded(
              // Consumer escucha cambios del PostViewModel (carga, error, datos)
              child: Consumer<EventViewModel>(
                builder: (context, vm, _) {
                  // Estado de carga inicial (sin events aún)
                  if (vm.isLoading && vm.events.isEmpty) {
                    return const Center(
                      child: GFLoader(type: GFLoaderType.circle),
                    );
                  }

                  // Manejo de errores (cuando vm.error trae mensaje)
                  if (vm.error != null && vm.error!.isNotEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Error: ${vm.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }

                  // Separa los events en futuros y pasados usando la fecha del post
                  final now = DateTime.now();

                  // Lista de eventos futuros (fecha > ahora)
                  final futuros = vm.events.where((p) {
                    final d = _toDate(p.date);
                    return d != null && d.isAfter(now);
                  }).toList();

                  // Lista de eventos pasados (fecha nula o <= ahora)
                  final pasados = vm.events.where((p) {
                    final d = _toDate(p.date);
                    return d == null || !d.isAfter(now);
                  }).toList();

                  // Widget helper para renderizar una sección con título y grilla
                  Widget section(String titulo, List events) {
                    // Si no hay events, no muestra nada
                    if (events.isEmpty) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Título de la sección (Próximos / Pasados)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                          child: Text(
                            titulo,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF160754),
                            ),
                          ),
                        ),

                        // LayoutBuilder para definir columnas según ancho disponible
                        LayoutBuilder(
                          builder: (ctx, cs) {
                            final w = cs.maxWidth;
                            int cross = 1; // por defecto 1 columna

                            // 2 columnas para >=700px; 3 columnas para >=1200px
                            if (w >= 1200) {
                              cross = 3;
                            } else if (w >= 700) {
                              cross = 2;
                            }

                            // Grilla de tarjetas de eventos
                            return GridView.builder(
                              // Se incrusta dentro de SingleChildScrollView
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cross,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                // Altura fija de cada card (ajustar si se desea)
                                mainAxisExtent: 420,
                              ),
                              itemCount: events.length,
                              // Crea una tarjeta por post
                              itemBuilder: (_, i) => EventCard(post: events[i]),
                            );
                          },
                        ),
                      ],
                    );
                  }

                  // Scroll vertical que contiene cabecera + secciones + FOOTER al final
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        // Sección "Próximos"
                        // Si no hay futuros, muestra todos los events en esta sección
                        section(
                          'Próximos',
                          futuros.isNotEmpty ? futuros : vm.events,
                        ),

                        // Si existen futuros, además muestra la sección "Pasados"
                        if (futuros.isNotEmpty) section('Pasados', pasados),

                        const SizedBox(height: 16),

                        const AcilFooter(
                          logoAsset: 'assets/img/logo.png',
                          address: 'Av. Tamandaré nº 2101 - Centro',
                          phone: '(55) 3242-3200',
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            
          ],
        ),
      ),
    );
  }
}

