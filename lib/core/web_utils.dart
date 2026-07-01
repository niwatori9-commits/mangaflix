class WebUtils {
  static String? corsProxyUrl;

  static String applyProxy(String url) {
    if (corsProxyUrl != null && corsProxyUrl!.isNotEmpty) {
      return '$corsProxyUrl${Uri.encodeComponent(url)}';
    }
    return url;
  }
}
