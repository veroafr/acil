import 'package:acil_webpage/models/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

class PostContent extends StatelessWidget {
  const PostContent({
    super.key,
    required this.post,
    required this.isCompact,
    required this.roxo,
  });

  final Post post;
  final bool isCompact;
  final Color roxo;

  @override
  Widget build(BuildContext context) {
    return Html(
      data: post.content,
      style: {
        "body": Style(
          fontSize: FontSize(isCompact ? 16 : 18),
          lineHeight: LineHeight.em(1.7),
          color: const Color(0xFF2D3748),
          margin: Margins.zero,
        ),
        "p": Style(
          margin: Margins.only(bottom: 20),
          textAlign: TextAlign.justify,
        ),
        "h1": Style(
          fontSize: FontSize(isCompact ? 24 : 28),
          fontWeight: FontWeight.bold,
          color: roxo,
          margin: Margins.only(top: 32, bottom: 16),
        ),
        "h2": Style(
          fontSize: FontSize(isCompact ? 20 : 24),
          fontWeight: FontWeight.w600,
          color: roxo,
          margin: Margins.only(top: 28, bottom: 14),
        ),
        "h3": Style(
          fontSize: FontSize(isCompact ? 18 : 20),
          fontWeight: FontWeight.w600,
          color: roxo,
          margin: Margins.only(top: 24, bottom: 12),
        ),
        "ul": Style(
          margin: Margins.only(bottom: 16, left: 20),
        ),
        "ol": Style(
          margin: Margins.only(bottom: 16, left: 20),
        ),
        "li": Style(
          margin: Margins.only(bottom: 8),
        ),
        "blockquote": Style(
          border: Border(
            left: BorderSide(color: roxo, width: 4),
          ),
          margin: Margins.symmetric(vertical: 20),
          padding: HtmlPaddings.only(left: 20, top: 10, bottom: 10),
          backgroundColor: Colors.grey[50],
        ),
        "a": Style(
          color: roxo,
          textDecoration: TextDecoration.underline,
        ),
      },
      extensions: [
        TagExtension(
          tagsToExtend: {"img"},
          builder: (ctx) {
            final src = ctx.attributes['src'] ?? '';
            if (src.isEmpty) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
              );
            }
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  src,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) => Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 48,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}