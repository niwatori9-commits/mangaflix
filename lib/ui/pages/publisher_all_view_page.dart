import 'package:flutter/material.dart';
import 'package:manga_kuru/core/url_launcher.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/publisher.dart';

class PublisherAllViewPage extends StatelessWidget {
  final Publisher publisher;
  final List<Manga> mangas;

  const PublisherAllViewPage({
    super.key,
    required this.publisher,
    required this.mangas,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(publisher.displayName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('${mangas.length}件',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            ),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.65,
        ),
        itemCount: mangas.length,
        itemBuilder: (context, index) {
          final manga = mangas[index];
          return _WorkTile(manga: manga, onTap: () => openMangaUrl(context, manga));
        },
      ),
    );
  }
}

class _WorkTile extends StatelessWidget {
  final Manga manga;
  final VoidCallback? onTap;

  const _WorkTile({required this.manga, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _buildThumbnail(),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            manga.displayTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, height: 1.2),
          ),
          if (manga.episodeTitle != null && manga.episodeTitle!.isNotEmpty)
            Text(
              manga.episodeTitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    final imageUrl = manga.displayImageUrl;
    if (imageUrl != null) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: Colors.grey.shade200,
      child: Center(child: Icon(Icons.image_outlined, color: Colors.grey.shade400, size: 28)),
    );
  }
}
