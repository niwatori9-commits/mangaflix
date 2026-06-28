import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/model/update_status.dart';

class MangaCard extends StatelessWidget {
  final Manga manga;
  final bool showPublisher;
  final Widget? trailing;
  final VoidCallback? onTap;

  const MangaCard({
    super.key,
    required this.manga,
    this.showPublisher = true,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = _buildBadge(theme);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              _buildThumbnail(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      manga.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    if (manga.episodeTitle != null && manga.episodeTitle!.isNotEmpty)
                      Text(
                        manga.episodeTitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade500),
                      ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (showPublisher)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              manga.publisher.displayName,
                              style: TextStyle(
                                fontSize: 10,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        if (showPublisher && manga.latestUpdate != null)
                          const SizedBox(width: 8),
                        if (manga.latestUpdate != null)
                          Text(
                            _formatRelative(manga.latestUpdate!),
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
              if (trailing == null && badge != null) badge,
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    final imageUrl = manga.displayImageUrl;
    if (imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          imageUrl,
          width: 56,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (_, a, b) => _placeholderIcon(),
        ),
      );
    }
    return _placeholderIcon();
  }

  Widget _placeholderIcon() {
    return Container(
      width: 56,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(Icons.book_outlined, color: Colors.grey.shade500, size: 28),
    );
  }

  Widget? _buildBadge(ThemeData theme) => null;

  String _formatRelative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'たった今';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分前';
    if (diff.inHours < 24) return '${diff.inHours}時間前';
    if (diff.inDays < 7) return '${diff.inDays}日前';
    return DateFormat('M/d').format(date);
  }
}
