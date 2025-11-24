import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

class AcilDrawer extends StatelessWidget {
  const AcilDrawer({super.key, required this.currentRoute});

  final String currentRoute;

  static const _roxo = Color.fromARGB(255, 22, 7, 84);
  static const _roxoHover = Color.fromARGB(255, 47, 22, 146);
  static const double _iconBoxW = 28; // largura fixa da coluna de ícones

  bool _isActive(String route) => route == currentRoute;

  void _go(BuildContext context, String route, {Object? args}) {
    Navigator.pop(context); // fecha o drawer
    if (route == currentRoute && args == null) return;
    Navigator.pushReplacementNamed(context, route, arguments: args);
  }

  Widget _item(
    BuildContext ctx, {
    required IconData icon,
    required String text,
    required String route,
    Object? args,
    bool highlight = true, // <- controla se aplica “ativo”
  }) {
    final activeRoute = _isActive(route);
    final active = highlight && activeRoute;

    return ListTile(
      leading: SizedBox(
        width: _iconBoxW,
        child: Icon(icon, color: active ? _roxoHover : _roxo),
      ),
      title: Text(
        text,
        style: TextStyle(
          color: active ? _roxoHover : _roxo,
          fontWeight: active ? FontWeight.bold : FontWeight.w400,
        ),
      ),
      selected: active,
      selectedTileColor: active ? _roxo.withOpacity(0.06) : Colors.transparent,
      onTap: () => _go(ctx, route, args: args),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      minLeadingWidth: _iconBoxW,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        bottom: true,
        child: Column(
          children: [
            // topo com logo
            Container(
              color: _roxo,
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              child: Image.asset('assets/img/logo.png', height: 48),
            ),
            const Divider(height: 1),

            // navegação
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _item(
                    context,
                    icon: Icons.home_outlined,
                    text: 'Home',
                    route: '/landing',
                  ),
                  _item(
                    context,
                    icon: Icons.article_outlined,
                    text: 'Noticias',
                    route: '/news',
                  ),
                  _item(
                    context,
                    icon: Icons.event_outlined,
                    text: 'Eventos',
                    route: '/events',
                  ),

                  // --- Submenu Institucional (sem fundo diferente)
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      expansionTileTheme: const ExpansionTileThemeData(
                        backgroundColor: Colors.transparent,
                        collapsedBackgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(side: BorderSide.none),
                        collapsedShape: RoundedRectangleBorder(
                          side: BorderSide.none,
                        ),
                      ),
                      iconTheme: IconThemeData(
                        color: _isActive('/about') ? _roxoHover : _roxo,
                      ),
                    ),
                    child: Container(
                      color: Colors.transparent,
                      child: ExpansionTile(
                        initiallyExpanded: _isActive('/about'),
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                        leading: SizedBox(
                          width: _iconBoxW,
                          child: Icon(
                            Icons.apartment_outlined,
                            color: _isActive('/about') ? _roxoHover : _roxo,
                          ),
                        ),
                        title: Text(
                          'Institucional',
                          style: TextStyle(
                            color: _isActive('/about') ? _roxoHover : _roxo,
                            fontWeight:
                                _isActive('/about')
                                    ? FontWeight.bold
                                    : FontWeight.w400,
                          ),
                        ),
                        childrenPadding: const EdgeInsets.only(left: 32),
                        backgroundColor: Colors.transparent,
                        collapsedBackgroundColor: Colors.transparent,
                        children: [
                          _item(
                            context,
                            icon: Icons.remove,
                            text: 'História de Identidade',
                            route: '/about',
                            args: 'identidade',
                            highlight:
                                false, // <- não marcar como ativo para não pintar fundo
                          ),
                          _item(
                            context,
                            icon: Icons.remove,
                            text: 'História do Prédio',
                            route: '/about',
                            args: 'predio',
                            highlight: false,
                          ),
                          _item(
                            context,
                            icon: Icons.remove,
                            text: 'Estratégico',
                            route: '/about',
                            args: 'estrategico',
                            highlight: false,
                          ),
                          _item(
                            context,
                            icon: Icons.remove,
                            text: 'Missão',
                            route: '/about',
                            args: 'missao',
                            highlight: false,
                          ),
                          _item(
                            context,
                            icon: Icons.remove,
                            text: 'Valores',
                            route: '/about',
                            args: 'valores',
                            highlight: false,
                          ),
                          _item(
                            context,
                            icon: Icons.remove,
                            text: 'Galeria de Ex-presidentes',
                            route: '/about',
                            args: 'galeria',
                            highlight: false,
                          ),
                          _item(
                            context,
                            icon: Icons.remove,
                            text: 'Documentos Públicos',
                            route: '/about',
                            args: 'docs',
                            highlight: false,
                          ),
                        ],
                      ),
                    ),
                  ),

                  _item(
                    context,
                    icon: Icons.perm_media_outlined,
                    text: 'Multimídia',
                    route: '/media',
                  ),
                  _item(
                    context,
                    icon: Icons.public_outlined,
                    text: 'Fronteira da Paz',
                    route: '/fronteira',
                  ),
                ],
              ),
            ),

            
          ],
        ),
      ),
    );
  }
}
