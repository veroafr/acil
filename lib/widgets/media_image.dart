import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import '../models/media.dart';
import '../viewmodels/media_viewmodel.dart';

class MediaImage extends StatelessWidget {
  final int mediaId;
  final BoxFit fit;
  final double? width;
  final double? height;

  const MediaImage({
    super.key,
    required this.mediaId,
    this.fit = BoxFit.fitWidth,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Media?>(
      future: MediaViewModel().fetchMedia(mediaId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const GFLoader(type: GFLoaderType.circle);
        }

        print('-------------------- MediaImage: snapshot data for mediaId $mediaId: ${snapshot.data}');

        if (snapshot.hasData && snapshot.data != null) {
          return Image.network(
            snapshot.data!.url,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image, size: 40),
          );
        }

        return const Icon(Icons.broken_image, size: 40);
      },
    );
  }
}
