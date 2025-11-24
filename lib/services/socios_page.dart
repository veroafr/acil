
// lib/services/socios_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:acil_webpage/providers/auth_provider.dart';
import 'package:acil_webpage/widgets/acil_header.dart';
import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:acil_webpage/widgets/acil_footer.dart';

import 'socios_files_service.dart';

class SociosPage extends StatefulWidget {
  const SociosPage({super.key});

  @override
  State<SociosPage> createState() => _SociosPageState();
}

class _SociosPageState extends State<SociosPage> {
  late final SociosFilesService _service;
  late Future<List<SociosFile>> _future;

  @override
  void initState() {
    super.initState();
    _service = SociosFilesService();
    _future = _service.fetchMemberFiles();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isCompact = MediaQuery.of(context).size.width < 1000;

    return Scaffold(
      appBar: const AcilHeader(currentRoute: '/socios'),
      drawer: isCompact ? const AcilDrawer(currentRoute: '/socios') : null,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _header(auth),
                      const SizedBox(height: 24),
                      _filesCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const AcilFooter(
            logoAsset: 'assets/img/logo.png',
            address: 'Av. Tamandaré nº 2101 - Centro',
            phone: '(55) 3242-3200',
          ),
        ],
      ),
    );
  }

  Widget _header(AuthProvider auth) {
    final name = auth.displayName ?? 'Associado';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Área do Associado', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Bem-vindo, $name'),
          ],
        ),
        if (auth.avatarUrl != null && auth.avatarUrl!.isNotEmpty)
          CircleAvatar(
            radius: 28,
            backgroundImage: NetworkImage(auth.avatarUrl!),
          )
      ],
    );
  }

  Widget _filesCard() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Arquivos exclusivos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            FutureBuilder<List<SociosFile>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('Erro ao carregar arquivos: ${snap.error}',
                      style: const TextStyle(color: Colors.red)),
                  );
                }
                final files = snap.data ?? const [];
                if (files.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Nenhum arquivo disponível por enquanto.'),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: files.length,
                  separatorBuilder: (_, __) => const Divider(height: 12),
                  itemBuilder: (_, i) {
                    final f = files[i];
                    return ListTile(
                      leading: const Icon(Icons.picture_as_pdf),
                      title: Text(f.title),
                      subtitle: f.uploadedAt != null
                        ? Text('Enviado em ${f.uploadedAt!.toLocal().toIso8601String().substring(0,10)}')
                        : null,
                      trailing: const Icon(Icons.download),
                      onTap: () async {
                        final uri = Uri.parse(f.url);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
