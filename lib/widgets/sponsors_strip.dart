import 'package:flutter/material.dart';
import '../models/sponsor.dart';
import '../services/post_service.dart';

class SponsorsStrip extends StatelessWidget {
  final int categoryId;

  const SponsorsStrip({super.key, this.categoryId = 5}); // Default category

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Sponsor>>(
      future: WordpressService().fetchSponsorsCPT(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Erro ao carregar patrocinadores: ${snap.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final sponsors = snap.data ?? [];

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          color: Colors.grey[100],
          child: Column(
            children: [
              const Text(
                'Patrocinadores',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 22, 7, 84),
                ),
              ),
              const SizedBox(height: 30),
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: sponsors.isEmpty
                    ? List.generate(6, (_) => const _SponsorPlaceholder())
                    : sponsors.map((s) => _SponsorCircle(s)).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SponsorCircle extends StatelessWidget {
  final Sponsor sponsor;

  const _SponsorCircle(this.sponsor);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: (sponsor.imageUrl != null && sponsor.imageUrl!.isNotEmpty)
            ? Image.network(
                sponsor.imageUrl!,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.business, size: 40, color: Color(0xFF160754)),
              )
            : const Icon(Icons.business, size: 40, color: Color(0xFF160754)),
      ),
    );
  }
}

class _SponsorPlaceholder extends StatelessWidget {
  const _SponsorPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.business, size: 40, color: Color(0xFF160754)),
      ),
    );
  }
}
