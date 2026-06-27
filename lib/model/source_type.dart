enum SourceType {
  api('API'),
  rss('RSS'),
  html('HTML'),
  reverseApi('内部API');

  final String label;
  const SourceType(this.label);
}
