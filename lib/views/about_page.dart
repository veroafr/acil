import 'package:flutter/material.dart';
import '../widgets/acil_page_shell.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AcilPageShell(
      currentRoute: '/about',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            _Section(title: 'História de Identidade', body: '...'),
            _Section(title: 'História do Prédio', body: '...'),
            _Section(title: 'Estratégico', body: '...'),
            _Section(title: 'Missão', body: '...'),
            _Section(title: 'Valores', body: '...'),
            _Section(title: 'Galeria de Ex-presidentes', body: '...'),
            _Section(title: 'Fronteira da Paz', body: '...'),
            _DocsPublicos(),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(body),
          ],
        ),
      ),
    );
  }
}

class _DocsPublicos extends StatelessWidget {
  const _DocsPublicos();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ExpansionTile(
          title: const Text('Documentos Públicos (Secretaria)'),
          children: const [
            ListTile(title: Text('Estatuto / Regimento Interno')),
            ListTile(title: Text('Mensalidades / Anuidades')),
            ListTile(title: Text('Plano Estrutural da Associação')),
            ListTile(title: Text('Formulário Associe-se')),
          ],
        ),
      ),
    );
  }
}
