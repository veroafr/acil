import 'package:flutter/material.dart';
import 'package:acil_webpage/models/post.dart';

class NewsCard extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;

  const NewsCard({
    super.key,
    required this.post,
    required this.onTap,
  });

  // Remove tags HTML simples
  String _plain(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =========================
            //       IMAGEM
            // =========================
            AspectRatio(
              aspectRatio: 16 / 9,
              child: post.featuredImageUrl != null
                  ? Image.network(
                      post.featuredImageUrl!,
                      fit: BoxFit.cover,
                    )
                  : Container(color: Colors.black12),
            ),

            // =========================
            //   CONTEÚDO CONTROLADO
            // =========================
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // =========================
                  //   TÍTULO COM ALTURA FIXA
                  // =========================
                  SizedBox(
                    height: 42, // 🔥 altura exata pra 2 linhas a 15px
                    child: Text(
                      post.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // =========================
                  //   EXCERPT COM ALTURA FIXA
                  // =========================
                  if (post.excerpt != null && post.excerpt!.isNotEmpty)
                    SizedBox(
                      height: 36, // 🔥 altura para exatamente 2 linhas do excerpt
                      child: Text(
                        _plain(post.excerpt!),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  // =========================
                  //       BOTÃO
                  // =========================
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1C0F67),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    onPressed: onTap,
                    child: const Text("Ler mais"),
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
