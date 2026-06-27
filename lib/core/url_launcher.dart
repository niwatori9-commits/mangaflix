import 'package:flutter/material.dart';
import 'package:manga_kuru/model/manga.dart';
import 'package:url_launcher/url_launcher.dart';

/// 作品のURLを開く（外部ブラウザ）
Future<void> openMangaUrl(BuildContext context, Manga manga) async {
  final url = manga.url;
  if (url == null || url.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('この作品のURLが設定されていません')),
      );
    }
    return;
  }

  final uri = Uri.tryParse(url);
  if (uri == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('不正なURLです')),
      );
    }
    return;
  }

  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ブラウザを開けませんでした: $url')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('エラー: $e')),
      );
    }
  }
}
