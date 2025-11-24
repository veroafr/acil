import 'package:flutter/material.dart';
import 'package:getwidget/components/button/gf_button.dart';
import 'package:getwidget/shape/gf_button_shape.dart';
import 'package:getwidget/size/gf_size.dart';
import 'package:provider/provider.dart';
import 'package:acil_webpage/providers/auth_provider.dart';

class AcilHeader extends StatelessWidget implements PreferredSizeWidget {
  const AcilHeader({super.key, required this.currentRoute});
  final String currentRoute;

  // Cores e estilos
  static const _roxo = Color.fromARGB(255, 22, 7, 84);
  static const _roxoHover = Color.fromARGB(255, 31, 14, 100);
  static const _borderRadius = BorderRadius.all(Radius.circular(30));

  // Dimensões
  static const double _toolbarH = 72;

  // Breakpoints
  static const double _compactBp = 1250; // abaixo disso usamos drawer
  static const double _denseBp = 1600;   // abaixo disso tabs “densas”

  bool _isActive(String route) => route == currentRoute;

  void _go(BuildContext context, String route) {
    if (route == currentRoute) return;
    Navigator.pushReplacementNamed(context, route);
  }

  // ---------- Botão de tab (com versão densa) ----------
  GFButton _tab(
    BuildContext ctx,
    String text,
    String route, {
    required bool dense,
  }) {
    final bool active = _isActive(route);
    return GFButton(
      onPressed: () => _go(ctx, route),
      text: text,
      shape: GFButtonShape.square,
      size: dense ? GFSize.MEDIUM : GFSize.LARGE,
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 12 : 16,
        vertical: dense ? 8 : 12,
      ),
      borderShape: RoundedRectangleBorder(borderRadius: _borderRadius),
      color: active ? _roxoHover : _roxo,
      hoverColor: _roxoHover,
      textStyle: TextStyle(
        color: Colors.white,
        fontSize: dense ? 14 : 16,
      ),
    );
  }

  // ---------- Visual do “tab” que abre o submenu ----------
  Widget _menuTabLookInteractive({
    required bool active,
    required bool dense,
    required VoidCallback onTap,
    String text = 'Institucional',
  }) {
    final vPad = dense ? 8.0 : 12.0;
    final fSize = dense ? 14.0 : 16.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        borderRadius: _borderRadius,
        child: InkWell(
          borderRadius: _borderRadius,
          splashColor: Colors.white24,
          highlightColor: Colors.white12,
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: vPad),
            decoration: BoxDecoration(
              color: active ? _roxoHover : _roxo,
              borderRadius: _borderRadius,
            ),
            child: Text(
              text,
              style: TextStyle(color: Colors.white, fontSize: fSize),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Submenu “Institucional” ----------
  Widget _institucionalMenu(BuildContext context, {required bool dense}) {
    final bool active = _isActive('/about');
    final key = GlobalKey<PopupMenuButtonState<String>>();

    final vPad = dense ? 8.0 : 12.0;
    final fSize = dense ? 14.0 : 16.0;
    final menuDy = (_toolbarH - (vPad * 2 + fSize)) / 2 + 2; // alinha na base

    return PopupMenuButton<String>(
      key: key,
      tooltip: '',
      position: PopupMenuPosition.under,
      offset: Offset(0, menuDy),
      onSelected: (value) =>
          Navigator.pushReplacementNamed(context, '/about', arguments: value),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'identidade', child: Text('História de Identidade')),
        PopupMenuItem(value: 'predio', child: Text('História do Prédio')),
        PopupMenuItem(value: 'estrategico', child: Text('Estratégico')),
        PopupMenuItem(value: 'missao', child: Text('Missão')),
        PopupMenuItem(value: 'valores', child: Text('Valores')),
        PopupMenuItem(value: 'galeria', child: Text('Galeria de Ex-presidentes')),
        PopupMenuItem(value: 'docs', child: Text('Documentos Públicos')),
      ],
      child: _menuTabLookInteractive(
        active: active,
        dense: dense,
        onTap: () => key.currentState?.showButtonMenu(),
        text: 'Institucional',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isCompact = width < _compactBp;
    final bool denseTabs = width < _denseBp;

    bool showInstMenu = false;

    // 🔸 Breakpoint solo para el botón "Área de Associado"
    final bool isSmallAssocBtn = width < 720; // icono en pantallas chicas

    final auth = context.watch<AuthProvider>();

    final navItems = [
      {'text': 'Home',            'route': '/landing'},
      {'text': 'Noticias',        'route': '/news'},
      {'text': 'Eventos',         'route': '/events'},
      {'text': 'Institucional',   'route': '/about'},
      {'text': 'Fronteira da Paz','route': '/fronteira'},
      {'text': 'Multimídia',      'route': '/media'},
    ];

    Widget socioWidget;

    // 🔸 Si el usuario está logueado → muestra avatar + menú
    if (auth.logged) {
      final avatar = auth.avatarUrl;
      final name = auth.displayName ?? 'Usuário';
      socioWidget = PopupMenuButton<String>(
        offset: const Offset(0, kToolbarHeight),
        onSelected: (value) async {
          if (value == 'logout') {
            await context.read<AuthProvider>().logout();
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, '/landing');
            }
          }
        },
        itemBuilder: (ctx) => [
          PopupMenuItem(
            enabled: false,
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'logout',
            child: Text('Sair'),
          ),
        ],
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: _roxo,
              backgroundImage: (avatar != null && avatar.isNotEmpty)
                  ? NetworkImage(avatar)
                  : null,
              child: (avatar == null || avatar.isEmpty)
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 8),
            Text(name, style: const TextStyle(color: Colors.white)),
            const Icon(Icons.arrow_drop_down, color: Colors.white),
          ],
        ),
      );
    } else {
      // 🟣 Área do Associado (RESPONSIVO):
      // - Pantallas grandes: botón con texto + menú contextual
      // - Pantallas pequeñas: ícono con showMenu anclado justo debajo
      if (isSmallAssocBtn) {
        final GlobalKey assocIconKey = GlobalKey();

        socioWidget = Builder(
          builder: (context) => Tooltip(
            message: 'Área de Associado',
            child: InkResponse(
              key: assocIconKey,
              radius: 24,
              containedInkWell: false,
              highlightShape: BoxShape.circle,
              onTapDown: (details) {
                final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
                final box = assocIconKey.currentContext!.findRenderObject() as RenderBox;
                final iconTopLeft = box.localToGlobal(Offset.zero);
                final iconSize = box.size;

                final left = iconTopLeft.dx;
                final top = iconTopLeft.dy + iconSize.height;
                final right = overlay.size.width - (left + iconSize.width);
                final bottom = overlay.size.height - top;

                showMenu<String>(
                  context: context,
                  position: RelativeRect.fromLTRB(left, top, right, bottom),
                  color: Colors.white,
                  items: const [
                    PopupMenuItem(
                      value: 'login',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.login),
                        title: Text('Login Associado'),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'register',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.person_add_alt),
                        title: Text('Associar-se'),
                      ),
                    ),
                  ],
                ).then((value) {
                  if (value == 'login' && currentRoute != '/login') {
                    Navigator.pushReplacementNamed(context, '/login');
                  } else if (value == 'register' && currentRoute != '/register') {
                    Navigator.pushReplacementNamed(context, '/register');
                  }
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.person_outline, color: _roxo),
              ),
            ),
          ),
        );

      } else {
        // Botón completo con texto + menú contextual (desktop/tablet)
        socioWidget = Builder(
          builder: (context) => InkWell(
            borderRadius: BorderRadius.circular(30),
            onTapDown: (details) {
              final RenderBox overlay =
                  Overlay.of(context).context.findRenderObject() as RenderBox;
              final position = RelativeRect.fromLTRB(
                details.globalPosition.dx,
                details.globalPosition.dy,
                overlay.size.width - details.globalPosition.dx,
                overlay.size.height - details.globalPosition.dy,
              );

              showMenu<String>(
                context: context,
                position: position,
                color: Colors.white,
                items: const [
                  PopupMenuItem(
                    value: 'login',
                    child: Text('Login Associado'),
                  ),
                  PopupMenuItem(
                    value: 'register',
                    child: Text('Associar-se'),
                  ),
                ],
              ).then((value) {
                if (value == 'login' && currentRoute != '/login') {
                  Navigator.pushReplacementNamed(context, '/login');
                } else if (value == 'register' && currentRoute != '/register') {
                  Navigator.pushReplacementNamed(context, '/register');
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white, // fondo blanco real
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: _roxo, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.person, color: _roxo),
                  SizedBox(width: 6),
                  Text(
                    'Área de Associado',
                    style: TextStyle(
                      color: _roxo,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_drop_down, color: _roxo),
                ],
              ),
            ),
          ),
        );
      }
    }

    // 🔹 AppBar principal
    return AppBar(
      centerTitle: true,
      backgroundColor: _roxo,
      toolbarHeight: _toolbarH,
      titleSpacing: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                if (currentRoute != "/landing") {
                  Navigator.pushReplacementNamed(context, "/landing");
                }
              },
              child: Image.asset('assets/img/logo.png', height: 36),
            ),

            const SizedBox(width: 16),

            if (!isCompact) ...[
              Row(
                children: [
                  for (final item in navItems) ...[
                    if (item['route'] == '/about')
                      _institucionalMenu(context, dense: denseTabs)
                    else
                      _tab(
                        context,
                        item['text']!,
                        item['route']!,
                        dense: denseTabs,
                      ),
                    SizedBox(width: denseTabs ? 8 : 12),
                  ],
                ],
              ),
            ],
              
            const Spacer(),

            // Direita: avatar/botão — não força overflow
            Flexible(
              fit: FlexFit.loose,
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: socioWidget,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarH);
}
