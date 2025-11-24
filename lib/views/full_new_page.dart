import 'package:acil_webpage/models/post.dart';
import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:acil_webpage/widgets/acil_header.dart';
import 'package:acil_webpage/widgets/acil_footer.dart';
import 'package:acil_webpage/widgets/media_image.dart';
import 'package:acil_webpage/widgets/post_content.dart';
import 'package:acil_webpage/widgets/sponsors_strip.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FullPostPage extends StatelessWidget {
  final Post post;
  const FullPostPage({required this.post, super.key});

  @override
  Widget build(BuildContext context) {
    // Add debugging
    debugPrint("🎨 Building FullPostPage for: ${post.title}");
    debugPrint("   - Featured URL: ${post.featuredImageUrl}");
    debugPrint("   - Media IDs: ${post.featureMediaIds}");
    debugPrint("   - Content length: ${post.content?.length ?? 0}");
    
    const bg = Color(0xFFFAFAFA);
    const roxo = Color(0xFF160754);
    bool isCompact = MediaQuery.of(context).size.width < 1250;
    bool isTablet = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: bg,
      drawer: isCompact ? const AcilDrawer(currentRoute: "/news") : null,
      appBar: const AcilHeader(currentRoute: '/news'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===============================
            //       HERO IMAGE SECTION
            // ===============================
            _buildHeroImage(isCompact, isTablet),

            // ===============================
            //       CONTENT SECTION
            // ===============================
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 24 : isTablet ? 60 : 120,
                vertical: isCompact ? 32 : 48,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title with null safety
                      Text(
                        post.title ?? 'Sem título',
                        style: TextStyle(
                          fontSize: isCompact ? 26 : 36,
                          fontWeight: FontWeight.bold,
                          color: roxo,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Metadata row with date and author
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          if (post.date != null && post.date!.isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _formatDate(post.date!),
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          if (post.authorName != null && post.authorName!.isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  post.authorName!,
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Decorative divider
                      Container(
                        height: 4,
                        width: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              roxo,
                              roxo.withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Post content with error handling
                      Builder(
                        builder: (context) {
                          try {
                            return PostContent(
                              post: post,
                              isCompact: isCompact,
                              roxo: roxo,
                            );
                          } catch (e, stackTrace) {
                            debugPrint("❌ Error rendering PostContent: $e");
                            debugPrint("Stack: $stackTrace");
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red[200]!),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.error_outline, color: Colors.red[700]),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Erro ao carregar conteúdo',
                                        style: TextStyle(
                                          color: Colors.red[700],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Erro: $e',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.red[900],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                      ),

                      const SizedBox(height: 48),

                      // Back button with improved styling
                      Row(
                        children: [
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.pop(context),
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: roxo, width: 2),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.arrow_back,
                                      color: roxo,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Voltar',
                                      style: TextStyle(
                                        color: roxo,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ===============================
            //       SPONSORS STRIP
            // ===============================
            const SizedBox(height: 40),
            const SponsorsStrip(),

            // ===============================
            //           FOOTER
            // ===============================
            const SizedBox(height: 48),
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

  Widget _buildHeroImage(bool isCompact, bool isTablet) {
    debugPrint("🖼️ Building hero image...");
    
    try {
      if (post.featuredImageUrl != null && post.featuredImageUrl!.isNotEmpty) {
        debugPrint("   Using featuredImageUrl: ${post.featuredImageUrl}");
        return Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 20 : isTablet ? 60 : 120,
            vertical: isCompact ? 24 : 40,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    post.featuredImageUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) {
                      debugPrint("   ❌ Failed to load image");
                      return Container(
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                      );
                    },
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else if (post.featureMediaIds.isNotEmpty) {
        debugPrint("   Using MediaImage with ID: ${post.featureMediaIds.first}");
        return Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 20 : isTablet ? 60 : 120,
            vertical: isCompact ? 24 : 40,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MediaImage(
                    mediaId: post.featureMediaIds.first,
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        debugPrint("   No image available, showing placeholder");
        return Container(
          margin: EdgeInsets.symmetric(
            horizontal: isCompact ? 20 : isTablet ? 60 : 120,
            vertical: isCompact ? 24 : 40,
          ),
          height: isCompact ? 200 : 300,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.image_outlined,
            size: isCompact ? 64 : 96,
            color: Colors.grey[400],
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Error in _buildHeroImage: $e");
      debugPrint("Stack: $stackTrace");
      return Container(
        margin: EdgeInsets.symmetric(
          horizontal: isCompact ? 20 : isTablet ? 60 : 120,
          vertical: isCompact ? 24 : 40,
        ),
        height: isCompact ? 200 : 300,
        decoration: BoxDecoration(
          color: Colors.red[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.red[300]!),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isCompact ? 48 : 64,
              color: Colors.red[700],
            ),
            const SizedBox(height: 8),
            Text(
              'Erro ao carregar imagem',
              style: TextStyle(color: Colors.red[700]),
            ),
          ],
        ),
      );
    }
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      debugPrint("⚠️ Failed to parse date: $isoDate");
      return isoDate;
    }
  }
}