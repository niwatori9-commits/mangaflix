import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manga_kuru/data/provider/favorite_provider.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:manga_kuru/ui/widgets/netflix_card.dart';

/// 横スクロールのカード一覧を表示する共通Widget。
/// 左右矢印ボタン・スクロールバー・スムーズアニメーションを内包。
/// すべての横並びリストはこのWidgetを使用すること。
class HorizontalMangaSection extends ConsumerStatefulWidget {
  final List<Manga> mangas;
  final double height;
  final double cardWidth;
  final bool showNewBadge;
  final void Function(Manga)? onMangaTap;

  const HorizontalMangaSection({
    super.key,
    required this.mangas,
    this.height = 240,
    this.cardWidth = 140,
    this.showNewBadge = false,
    this.onMangaTap,
  });

  @override
  ConsumerState<HorizontalMangaSection> createState() => _HorizontalMangaSectionState();
}

class _HorizontalMangaSectionState extends ConsumerState<HorizontalMangaSection> {
  final ScrollController _scrollController = ScrollController();
  bool _showLeftArrow = false;
  bool _showRightArrow = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    setState(() {
      _showLeftArrow = _scrollController.offset > 0;
      _showRightArrow = _scrollController.offset < _scrollController.position.maxScrollExtent;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scroll(double delta) {
    final target = (_scrollController.offset + delta)
        .clamp(0.0, _scrollController.position.maxScrollExtent);
    _scrollController.animateTo(target, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mangas.isEmpty) return const SizedBox.shrink();
    final favoriteIds = ref.watch(favoriteIdsProvider);
    final scrollAmount = MediaQuery.of(context).size.width * 0.8;

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          Scrollbar(
            thumbVisibility: true,
            controller: _scrollController,
            scrollbarOrientation: ScrollbarOrientation.bottom,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.mangas.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final manga = widget.mangas[index];
                return NetflixCard(
                  manga: manga,
                  width: widget.cardWidth,
                  showNewBadge: widget.showNewBadge,
                  isFavorite: favoriteIds.contains(manga.id),
                  onToggleFavorite: () => ref.read(favoriteProvider.notifier).toggleFavorite(manga),
                  onTap: widget.onMangaTap != null ? () => widget.onMangaTap!(manga) : null,
                );
              },
            ),
          ),
          if (_showLeftArrow)
            Positioned(
              left: 4,
              top: 0,
              bottom: 0,
              child: Center(
                child: AnimatedOpacity(
                  opacity: _showLeftArrow ? 1.0 : 0.3,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !_showLeftArrow,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _scroll(-scrollAmount),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                        child: const Icon(Icons.chevron_left, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (_showRightArrow)
            Positioned(
              right: 4,
              top: 0,
              bottom: 0,
              child: Center(
                child: AnimatedOpacity(
                  opacity: _showRightArrow ? 1.0 : 0.3,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !_showRightArrow,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _scroll(scrollAmount),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                        child: const Icon(Icons.chevron_right, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
