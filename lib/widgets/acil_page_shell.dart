import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:flutter/material.dart';
import 'acil_header.dart';
import 'acil_footer.dart';

class AcilPageShell extends StatelessWidget {
  final String currentRoute;
  final Widget child;

  const AcilPageShell({
    super.key,
    required this.currentRoute,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    bool isCompact = MediaQuery.of(context).size.width < 1250;
    return Scaffold(
      drawer: isCompact? AcilDrawer(currentRoute: currentRoute) : null,
      appBar: AcilHeader(currentRoute: currentRoute),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // contenido de la página
                  child,

                  // footer siempre al final
                  const AcilFooter(
                    logoAsset: 'assets/img/logo.png',
                    address: 'Av. Tamandaré nº 2101 - Centro',
                    phone: '(55) 3242-3200',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
