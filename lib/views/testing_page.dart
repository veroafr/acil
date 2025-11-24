import 'package:acil_webpage/views/full_new_page.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:provider/provider.dart';
import 'package:flutter_html/flutter_html.dart';
import '../viewmodels/post_viewmodel.dart';
import '../models/post.dart';
import '../widgets/media_image.dart'; // <-- new widget


class PostPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PostViewModel()..loadPosts(),
      child: Consumer<PostViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading) {
            return const Center(child: GFLoader(type: GFLoaderType.circle));
          }

          return ListView.builder(
            itemCount: vm.posts.length,
            itemBuilder: (context, index) {
              final post = vm.posts[index];
              return Column(
                children: [
                  if (post.featureMediaIds.isNotEmpty)
                    MediaImage(
                      mediaId: post.featureMediaIds.first,
                      fit: BoxFit.cover,
                    ),
                  GFCard(
                    title: GFListTile(
                      title: Html(
                        data: post.title,
                        style: {
                          "body": Style(
                            fontSize: FontSize(18),
                            fontWeight: FontWeight.bold,
                          ),
                        },
                      ),
                    ),
                    content: Html(
                      data: post.excerpt,
                      style: {
                        "body": Style(
                          fontSize: FontSize(14),
                          color: Colors.black87,
                        ),
                      },
                    ),
                    buttonBar: GFButtonBar(
                      children: [
                        GFButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FullPostPage(post: post),
                              ),
                            );
                          },
                          text: "Read More",
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}