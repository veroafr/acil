// lib/views/news_page.dart
import 'package:acil_webpage/views/full_new_page.dart';
import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';


import 'package:acil_webpage/viewmodels/post_viewmodel.dart';
import 'package:acil_webpage/widgets/news_card.dart';
import 'package:acil_webpage/widgets/acil_header.dart';
import 'package:acil_webpage/widgets/sponsors_strip.dart';
import 'package:acil_webpage/widgets/acil_footer.dart';

const int kNewsCategoryId = 3;

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final PageController _pageCtrl = PageController(viewportFraction: 1.0);
  int _page = 0;

  void _next(int len) {
    if (_page < len - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _prev() {
    if (_page > 0) {
      _pageCtrl.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  String _plain(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFFAFAFA);
    final bool isCompact = MediaQuery.of(context).size.width < 1250;

    return ChangeNotifierProvider(
      create: (_) => PostViewModel()..loadPosts(categoryId: kNewsCategoryId),
      child: Scaffold(
        backgroundColor: bg,
        drawer: isCompact ? const AcilDrawer(currentRoute: "/news") : null,
        appBar: AcilHeader(currentRoute: '/news'),
        body: Column(
          children: [
            Expanded(
              child: Consumer<PostViewModel>(
                builder: (context, vm, _) {
                  final posts = vm.posts;

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        // ========================= HERO =========================
                        if (vm.isLoading && posts.isEmpty)
                          SizedBox(
                            height: isCompact ? 260 : 340,
                            child: const Center(
                              child: GFLoader(type: GFLoaderType.circle),
                            ),
                          )
                        else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isMobile = constraints.maxWidth < 600;
                              final isLargeScreen =
                                  constraints.maxWidth >= 1024;

                              return Column(
                                children: [
                                  SizedBox(
                                    height: isCompact ? 260 : 340,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        PageView.builder(
                                          controller: _pageCtrl,
                                          onPageChanged: (i) =>
                                              setState(() => _page = i),
                                          itemCount:
                                              posts.isEmpty ? 1 : posts.length,
                                          itemBuilder: (_, i) {
                                            if (posts.isEmpty) {
                                              return Container(
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 8,
                                                ),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  color: Colors.black12,
                                                ),
                                              );
                                            }

                                            final p = posts[i];

                                            return Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                color: Colors.black12,
                                                image: p.featuredImageUrl != null
                                                    ? DecorationImage(
                                                        image: NetworkImage(
                                                            p.featuredImageUrl!),
                                                        fit: BoxFit.fitWidth,
                                                        alignment:
                                                            isLargeScreen
                                                                ? const Alignment(
                                                                    0, -0.4)
                                                                : Alignment
                                                                    .center,
                                                      )
                                                    : null,
                                              ),
                                              clipBehavior: Clip.antiAlias,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 32,
                                                  vertical: 24,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment
                                                        .bottomCenter,
                                                    end: Alignment.topCenter,
                                                    colors: [
                                                      Colors.black
                                                          .withOpacity(0.6),
                                                      Colors.black
                                                          .withOpacity(0.0),
                                                    ],
                                                  ),
                                                ),
                                                child: Align(
                                                  alignment:
                                                      Alignment.bottomLeft,
                                                  child: ConstrainedBox(
                                                    constraints:
                                                        const BoxConstraints(
                                                      maxWidth: 520,
                                                    ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          p.title,
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 22,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        if (p.excerpt != null)
                                                          Text(
                                                            _plain(p.excerpt!),
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              color: Colors
                                                                  .white70,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                        const SizedBox(
                                                            height: 20),
                                                        FilledButton(
                                                          style: FilledButton
                                                              .styleFrom(
                                                            backgroundColor:
                                                                const Color(
                                                                    0xFF1C0F67),
                                                          ),
                                                          onPressed: () {
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder: (_) =>
                                                                    FullPostPage(
                                                                        post: p),
                                                              ),
                                                            );
                                                          },
                                                          child: const Text(
                                                            'Ler matéria completa',
                                                            style: TextStyle(
                                                                fontSize: 14),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),

                                        if (!isMobile) ...[
                                          Positioned(
                                            left: 16,
                                            child: CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: IconButton(
                                                icon: const Icon(
                                                    Icons.chevron_left),
                                                onPressed: _prev,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            right: 16,
                                            child: CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: IconButton(
                                                icon: const Icon(
                                                    Icons.chevron_right),
                                                onPressed: () =>
                                                    _next(posts.length),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                  if (isMobile)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          icon:
                                              const Icon(Icons.chevron_left),
                                          onPressed: _prev,
                                        ),
                                        IconButton(
                                          icon:
                                              const Icon(Icons.chevron_right),
                                          onPressed: () =>
                                              _next(posts.length),
                                        ),
                                      ],
                                    ),
                                ],
                              );
                            },
                          ),

                        const SizedBox(height: 8),
                        const Text(
                          'Noticias',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // ========================= GRID =========================
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;

                              int crossAxisCount;
                              if (width < 600) {
                                crossAxisCount = 1;
                              } else if (width < 900) {
                                crossAxisCount = 2;
                              } else if (width < 1300) {
                                crossAxisCount = 3;
                              } else {
                                crossAxisCount = 4;
                              }

                              if (vm.isLoading && posts.isEmpty) {
                                return GridView.builder(
                                  itemCount: 4,
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio: 3 / 2,
                                  ),
                                  itemBuilder: (_, __) => Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black12,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }

                              return MasonryGridView.count(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                shrinkWrap: true,
                                physics:
                                    const NeverScrollableScrollPhysics(),
                                itemCount: posts.length,
                                itemBuilder: (_, i) {
                                  final post = posts[i];
                                  return NewsCard(
                                    post: post,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              FullPostPage(post: post),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        if (vm.isLoading && posts.isNotEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: GFLoader(type: GFLoaderType.circle),
                          ),

                        const SizedBox(height: 16),
                        const SponsorsStrip(),
                        const SizedBox(height: 24),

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
