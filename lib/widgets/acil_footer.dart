import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class AcilFooter extends StatelessWidget {
  const AcilFooter({
    super.key,
    required this.logoAsset,
    this.bgColor = const Color.fromARGB(255, 22, 7, 84),
    this.textColor = Colors.white,
    this.secondaryTextColor,
    required this.address,
    required this.phone,
    this.padding = const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
    this.breakpoint = 600,
    this.maxContentWidth = 1100,
    this.showTopDivider = false,
    this.topDividerColor,
  });

  final String logoAsset;
  final Color bgColor;
  final Color textColor;
  final Color? secondaryTextColor;
  final String address;
  final String phone;
  final EdgeInsetsGeometry padding;
  final double breakpoint;
  final double maxContentWidth;
  final bool showTopDivider;
  final Color? topDividerColor;

  // 🔗 URLs de redes sociales
  static const String facebookUrl = 'https://www.facebook.com/acilivramento/';
  static const String instagramUrl = 'https://www.instagram.com/acil.livramento/';

  // Método para abrir enlaces externos
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir: $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color secondary = secondaryTextColor ?? textColor.withOpacity(0.7);

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final bool wide = constraints.maxWidth > breakpoint;

        final logo = Semantics(
          label: 'Logo ACIL',
          image: true,
          child: Image.asset(
            logoAsset,
            height: 60,
            errorBuilder: (_, __, ___) => Text(
              'ACIL',
              style: TextStyle(
                color: textColor,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );

        final contact = Text(
          '$address\nTelefone: $phone',
          textAlign: TextAlign.center,
          style: TextStyle(color: secondary, fontSize: 14),
        );

        final socials = Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Facebook',
              icon: Icon(Icons.facebook, color: textColor, size: 30),
              onPressed: () => _launchURL(facebookUrl),
            ),
            const SizedBox(width: 16),
            IconButton(
              tooltip: 'Instagram',
              icon: const Icon(
                FontAwesomeIcons.instagram,
                color: Colors.white,
                size: 28,
              ),
              onPressed: () => _launchURL(instagramUrl),
            ),
          ],
        );

        if (wide) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(),
                  logo,
                  const Spacer(),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [contact, const SizedBox(height: 10), socials],
                  ),
                  const Spacer(),
                ],
              ),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            logo,
            const SizedBox(height: 10),
            contact,
            const SizedBox(height: 12),
            socials,
          ],
        );
      },
    );

    return Container(
      color: bgColor,
      width: double.infinity,
      child: Column(
        children: [
          if (showTopDivider)
            Divider(
              height: 0,
              thickness: 1,
              color: topDividerColor ?? Colors.white.withOpacity(.12),
            ),
          Padding(
            padding: padding,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: content,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
