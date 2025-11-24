import 'package:flutter/material.dart';
import 'package:acil_webpage/models/post.dart';
import 'package:acil_webpage/widgets/media_image.dart';

class NewsThumb extends StatelessWidget {
  const NewsThumb({super.key, required this.post, this.onTap});

  final Post post;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final int? mediaId = post.featureMediaIds.isNotEmpty ? post.featureMediaIds.first : null;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: mediaId != null
                    ? MediaImage(mediaId: mediaId, fit: BoxFit.cover)
                    : Container(color: Colors.grey.shade200),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              post.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
