import 'package:acil_webpage/models/post.dart';
import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:acil_webpage/widgets/acil_header.dart';
import 'package:acil_webpage/widgets/acil_footer.dart';
import 'package:acil_webpage/widgets/media_image.dart';
import 'package:acil_webpage/widgets/sponsors_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:getwidget/getwidget.dart';

class FullPostPage extends StatelessWidget {
  final Post post;
  const FullPostPage({required this.post, super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFFAFAFA);
    bool isCompact = MediaQuery.of(context).size.width < 900;

    return Builder(
      builder: (context) {
      return Scaffold(
        backgroundColor: bg,
        drawer: isCompact ? const AcilDrawer(currentRoute: "/news") : null,
        appBar: const AcilHeader(currentRoute: '/post'),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox.fromSize(size: Size.fromHeight(20),),
              // ===============================
              //           HERO IMAGE
              // ===============================
              if (post.featureMediaIds.isNotEmpty)
                Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: isCompact? 20 : 200,
                    right: isCompact? 20 : 200,
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(15)),
                      child: MediaImage(
                        mediaId: post.featureMediaIds.first,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                )
              else
                Container(
                  height: MediaQuery.of(context).size.height / 3,
                  color: Colors.grey[300],
                  alignment: Alignment.center,
                  child: const Icon(Icons.image, size: 96, color: Colors.grey),
                ),
      
              // ===============================
              //          POST CONTENT
              // ===============================
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 20 : MediaQuery.of(context).size.width * 0.15,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      post.title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF160754),
                      ),
                    ),
                    const SizedBox(height: 16),
      
                    // Separator line
                    Container(
                      height: 3,
                      width: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF160754),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 24),
      
                    // Post content
                    Html(
                      data: post.content,
                      style: {
                        "body": Style(
                          fontSize: FontSize(17),
                          lineHeight: LineHeight.em(1.6),
                          color: Colors.black87,
                        ),
                        "p": Style(margin: Margins.symmetric(vertical: 10)),
                        "h1": Style(fontSize: FontSize(26), fontWeight: FontWeight.bold),
                        "h2": Style(fontSize: FontSize(22), fontWeight: FontWeight.w600),
                        "img": Style(margin: Margins.symmetric(vertical: 10)),
                      },
                      extensions: [
                        TagExtension(
                          tagsToExtend: {"img"},
                          builder: (ctx) {
                            final src = ctx.attributes['src'] ?? '';
                            if (src.isEmpty) {
                              return const Icon(Icons.broken_image, size: 40);
                            }
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Image.network(
                                src,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.broken_image, size: 40),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
      
                    const SizedBox(height: 32),
      
                    // Back button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GFButton(
                        onPressed: () => Navigator.pop(context),
                        text: '← Voltar às notícias',
                        color: const Color(0xFF160754),
                        shape: GFButtonShape.pills,
                        type: GFButtonType.solid,
                      ),
                    ),
                  ],
                ),
              ),
      
              // ===============================
              //         SPONSORS STRIP
              // ===============================
              const SizedBox(height: 24),
              const SponsorsStrip(),
              const SizedBox(height: 32),
      
              // ===============================
              //             FOOTER
              // ===============================
              const AcilFooter(
                logoAsset: 'assets/img/logo.png',
                address: 'Av. Tamandaré nº 2101 - Centro',
                phone: '(55) 3242-3200',
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
      }
    );
  }
}
