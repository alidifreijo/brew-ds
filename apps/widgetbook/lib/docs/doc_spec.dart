/// What the catalog (from Figma) and the dartdoc (from code) know about a component.
/// Filled by `tools/widgetbook/build_docs_data.py` into `catalog.g.dart`.
class DocSpec {
  const DocSpec({
    required this.name,
    this.level,
    this.purpose,
    this.notFor,
    this.status,
    this.widget,
    this.figmaUrl,
    this.ios,
    this.android,
    this.web,
    this.brand,
    this.textScaling,
    this.props = const [],
    this.tokens = const {},
    this.snippet,
  });

  final String name;
  final String? level, purpose, notFor, status, widget, figmaUrl;
  final String? ios, android, web, brand, textScaling, snippet;
  final List<DocProp> props;
  final Map<String, List<String>> tokens;
}

class DocProp {
  const DocProp(this.name, this.type, this.defaultValue, this.options);
  final String name;
  final String? type, defaultValue, options;
}
