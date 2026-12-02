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
    this.useFor = const [],
    this.useElse = const [],
    this.figmaMap = const [],
    this.edgeCases = const [],
    this.inCode = const [],
  });

  final String name;
  final String? level, purpose, notFor, status, widget, figmaUrl;
  final String? ios, android, web, brand, textScaling, snippet;
  final List<DocProp> props;
  final Map<String, List<String>> tokens;

  /// From design-system/docs/component-docs.json, shared with the Figma doc pages.
  final List<String> useFor, useElse;

  /// Figma property, its options, and the Flutter parameter it becomes.
  final List<(String, String?, String)> figmaMap;
  final List<(String, String)> edgeCases, inCode;
}

class DocProp {
  const DocProp(this.name, this.type, this.defaultValue, this.options);
  final String name;
  final String? type, defaultValue, options;
}
