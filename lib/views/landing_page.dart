import 'package:acil_webpage/views/full_new_page.dart';
import 'package:acil_webpage/widgets/sponsors_strip.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:provider/provider.dart';
import 'package:flutter_html/flutter_html.dart';

import '../viewmodels/landing_viewmodel.dart';
import '../widgets/media_image.dart';
import '../widgets/acil_page_shell.dart';
import 'testing_page.dart'; // FullPostPage
import '../models/sponsor.dart';
import '../services/post_service.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isCompact = MediaQuery.of(context).size.width < 1250;

    return ChangeNotifierProvider(
      create: (_) => LandingViewModel()..loadData(),
      child: Consumer<LandingViewModel>(
        builder: (context, vm, _) {
          Widget content;

          if (vm.isLoading && vm.featuredPosts.isEmpty && vm.latestPosts.isEmpty) {
            content = const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: GFLoader(type: GFLoaderType.circle)),
            );
          } else if (vm.error != null) {
            content = Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Erro: ${vm.error}'),
                  const SizedBox(height: 12),
                  GFButton(onPressed: vm.refresh, text: 'Tentar novamente'),
                ],
              ),
            );
          } else {
            content = Column(
              children: [
                const SizedBox(height: 40),

                // =========================
                //        CARROSSEL
                // =========================
                if (vm.featuredPosts.isNotEmpty)
                  GFCarousel(
                    key: ValueKey(isCompact),
                    viewportFraction: isCompact ? 1.0 : (1 / 3),
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 3),
                    enlargeMainPage: true,
                    height: MediaQuery.of(context).size.height / 2.5,
                    items: vm.featuredPosts.map((post) {
                      return Builder(
                        builder: (BuildContext context) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => FullPostPage(post: post)),
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Stack(
                                clipBehavior: Clip.hardEdge,
                                children: [
                                  // IMAGEN — ocupa 100% del slide en cualquier tamaño
                                  if (post.featureMediaIds.isNotEmpty)
                                    Positioned.fill(
                                      child: MediaImage(
                                        mediaId: post.featureMediaIds.first,
                                        fit: BoxFit.cover, // clave para llenar el cuadro
                                      ),
                                    )
                                  else
                                    Positioned.fill(
                                      child: Container(
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.image, size: 96),
                                      ),
                                    ),

                                  // Gradiente para legibilidad del título — también 100%
                                  Positioned.fill(
                                    child: const DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black54,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Título abajo
                                  Positioned(
                                    left: 20,
                                    right: 20,
                                    bottom: 20,
                                    child: Html(
                                      data: '<h2 style="color: white;">${post.title}</h2>',
                                      style: {
                                        "h2": Style(
                                          color: Colors.white,
                                          fontSize: FontSize(22), // ← sin const
                                          fontWeight: FontWeight.bold,
                                          margin: Margins.zero,
                                        ),
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 30),

                // =========================
                //    ÚLTIMAS NOTÍCIAS
                // =========================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Últimas Publicações",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 22, 7, 84),
                        ),
                      ),
                      GFButton(
                        onPressed: () => Navigator.pushNamed(context, '/news'),
                        icon: const Icon(Icons.newspaper, size: 25, color: Colors.white),
                        type: GFButtonType.solid,
                        color: const Color.fromARGB(255, 22, 7, 84),
                        shape: GFButtonShape.pills,
                        text: 'Ver todas',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                ...vm.latestPosts.map((post) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: isCompact ? 10 : 300, vertical: 10),
                    child: GFCard(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      boxFit: BoxFit.cover,
                      content: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (post.featureMediaIds.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: MediaImage(
                                mediaId: post.featureMediaIds.first,
                                fit: BoxFit.cover,
                                width: 150,
                                height: 100,
                              ),
                            ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Html(
                                  data: post.title,
                                  style: {
                                    "body": Style(
                                      fontSize: FontSize(24), // ← sin const
                                      fontWeight: FontWeight.bold,
                                      margin: Margins.zero,
                                    ),
                                  },
                                ),
                                const SizedBox(height: 8),
                                Html(
                                  data: post.excerpt,
                                  style: {
                                    "body": Style(
                                      fontSize: FontSize(18), // ← sin const
                                      margin: Margins.zero,
                                    ),
                                  },
                                ),
                                const SizedBox(height: 10),
                                GFButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => FullPostPage(post: post)),
                                    );
                                  },
                                  text: " Leia Mais ",
                                  color: const Color.fromARGB(255, 22, 7, 84),
                                  textStyle: const TextStyle(
                                    fontSize: 24,
                                    color: Colors.white,
                                  ),
                                  size: 50,
                                  shape: GFButtonShape.pills,
                                  type: GFButtonType.solid,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: 30),

                const SponsorsStrip(),
              ],
            );
          }

          return AcilPageShell(
            currentRoute: '/landing',
            child: content,
          );
        },
      ),
    );
  }
}
