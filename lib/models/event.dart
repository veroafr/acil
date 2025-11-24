import 'package:acil_webpage/models/post.dart';

class Event extends Post {
  final String? dataInicio;
  final String? dataFin;
  final String? horario;
  final String? local;
  final String? endereco;
  final String? organizador;
  final String? contato;
  final String? linkInscricao;
  final bool? destaque;
  final List<String>? categorias;

  Event({
    required super.id,
    required super.slug,           // 👈 added to match Post
    required super.title,
    required super.excerpt,
    required super.content,
    required super.featureMediaIds,
    super.featuredImageUrl,
    super.authorName,
    super.date,
    super.link,                    // 👈 also forwarded
    this.dataInicio,
    this.dataFin,
    this.horario,
    this.local,
    this.endereco,
    this.organizador,
    this.contato,
    this.linkInscricao,
    this.destaque,
    this.categorias,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    final post = Post.fromJson(json);
    final acf = json['acf'] ?? {};

    return Event(
      id: post.id,
      slug: post.slug,                     // 👈 added slug here
      title: post.title,
      excerpt: post.excerpt,
      content: post.content,
      featureMediaIds: post.featureMediaIds,
      featuredImageUrl: post.featuredImageUrl,
      authorName: post.authorName,
      date: post.date,
      link: post.link,                     // 👈 and link here
      dataInicio: acf['datainicio'] as String?,
      dataFin: acf['datafin'] as String?,
      horario: acf['horario'] as String?,
      local: acf['local'] as String?,
      endereco: acf['endereco'] as String?,
      organizador: acf['organizador'] as String?,
      contato: acf['contato'] as String?,
      linkInscricao: acf['linkinscricao'] as String?,
      destaque: acf['destaque'] == true || acf['destaque'] == '1',
      categorias: (acf['categorias'] as List?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }
}
