import 'services/socios_page.dart';
import 'package:acil_webpage/models/post.dart';
import 'package:acil_webpage/services/post_service.dart';
import 'package:acil_webpage/views/full_new_page.dart';
import 'package:acil_webpage/views/register_page.dart';
import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:acil_webpage/widgets/acil_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'views/landing_page.dart';
import 'views/news_page.dart';
import 'views/login_page.dart';
import 'views/events_page.dart';
import 'views/about_page.dart';

import 'services/auth_service.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: 'assets/.env');
  final baseUrl = dotenv.env['WP_BASE_URL'];
  if (baseUrl == null || baseUrl.isEmpty) {
    throw Exception('WP_BASE_URL não definido no .env');
  }
  runApp(MyApp(baseUrl: baseUrl));
}

class MyApp extends StatelessWidget {
  final String baseUrl;
  const MyApp({super.key, required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(baseUrl))..bootstrap(),
        ),
        // ✅ Add WordpressService provider
        Provider<WordpressService>(
          create: (_) => WordpressService(
            sponsorCategoryIds: const [], // Add your sponsor category IDs if needed
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ACIL - Associação Comercial Industrial de Santana do Livramento.',
        theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: false),

        onGenerateRoute: (settings) {
          final uri = Uri.parse(settings.name ?? '/');
          
          // 🏠 Root path
          if (uri.pathSegments.isEmpty) {
            return PageRouteBuilder(
              settings: settings,
              pageBuilder: (_, __, ___) => const LandingPage(),
              transitionsBuilder: (_, animation, __, child) =>
                  FadeTransition(opacity: animation, child: child),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            );
          }

          // ---------------------------
          // /post/{slug...}
          // ---------------------------
          else if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'post') {
            final slug = uri.pathSegments.skip(1).join('/');
            
            debugPrint("🔗 Routing to post with slug: '$slug'");

            return PageRouteBuilder(
              settings: settings,
              pageBuilder: (context, __, ___) {
                // Get the service from the context passed to pageBuilder
                final service = Provider.of<WordpressService>(context, listen: false);
                
                return FutureBuilder<Post?>(
                  future: service.fetchPostBySlug(slug),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      debugPrint("⏳ Loading post...");
                      return Scaffold(
                        appBar: const AcilHeader(currentRoute: '/news'),
                        body: const Center(child: CircularProgressIndicator()),
                      );
                    }
                    
                    if (snapshot.hasError) {
                      debugPrint("❌ Error loading post: ${snapshot.error}");
                      return Scaffold(
                        appBar: const AcilHeader(currentRoute: '/news'),
                        body: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                                const SizedBox(height: 16),
                                Text(
                                  'Erro ao carregar post',
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${snapshot.error}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.red),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Voltar'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    
                    if (!snapshot.hasData || snapshot.data == null) {
                      debugPrint("❌ Post not found for slug: '$slug'");
                      return Scaffold(
                        appBar: const AcilHeader(currentRoute: '/news'),
                        body: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.article_outlined, size: 48),
                              const SizedBox(height: 16),
                              const Text('Post não encontrado'),
                              const SizedBox(height: 8),
                              Text('Slug: $slug', style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Voltar'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    
                    debugPrint("✅ Post loaded successfully: ${snapshot.data!.title}");
                    return FullPostPage(post: snapshot.data!);
                  },
                );
              },
              transitionsBuilder: (_, animation, __, child) =>
                  FadeTransition(opacity: animation, child: child),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            );
          }

          // ---------------------------
          // Static routes
          // ---------------------------
          else {
            Widget page;
            switch (uri.path) {
              case '/landing':
                page = const LandingPage();
                break;
              case '/news':
                page = const NewsPage();
                break;
              case '/login':
                page = const LoginPage();
                break;
              case '/register':
                page = const RegisterPage();
                break;
              case '/events':
                page = const EventsPage();
 
              case '/socios':
                page = const SociosPage();
                break;
                   break;
              case '/about':
                page = const AboutPage();
                break;
              case '/media':
                page = const _MediaPageStub();
                break;
              default:
                page = const LandingPage();
            }
            
            return PageRouteBuilder(
              settings: settings,
              pageBuilder: (_, __, ___) => page,
              transitionsBuilder: (_, animation, __, child) =>
                  FadeTransition(opacity: animation, child: child),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            );
          }
        },

        // Optional: handle unknown routes
        onUnknownRoute: (settings) => 
            MaterialPageRoute(builder: (_) => const LandingPage()),
      ),
    );
  }
}

/// Stub temporal para la pestaña "Multimídia" hasta que implementemos la vista real
class _MediaPageStub extends StatelessWidget {
  const _MediaPageStub();
  
  @override
  Widget build(BuildContext context) {
    bool isCompact = MediaQuery.of(context).size.width < 900;
    return Scaffold(
      drawer: isCompact ? const AcilDrawer(currentRoute: "/media") : null,
      appBar: const AcilHeader(currentRoute: "/media"),
      body: const Center(child: Text('Multimídia — em breve')),
    );
  }
}