import '../../core/utils/json_parsing.dart';

/// A titled block of learning content. [body] may contain inline $...$ maths;
/// [latex] is an optional display equation.
class ContentBlock {
  const ContentBlock({required this.title, this.body, this.latex});

  final String title;
  final String? body;
  final String? latex;

  factory ContentBlock.fromJson(Map<String, dynamic> json) => ContentBlock(
        title: Json.stringOrNull(json, 'title') ?? '',
        body: Json.stringOrNull(json, 'body'),
        latex: Json.stringOrNull(json, 'latex'),
      );
}

/// Rich topic content for the Topic Learning screen (report Section 3.2,
/// component 3: "definitions, theorems, formulae and worked examples").
///
/// The current backend `topics` table only has name/description/difficulty,
/// so this model has no live source yet. The JSON shape below is PROPOSED -
/// see docs/BACKEND_INTEGRATION.md.
class TopicContent {
  const TopicContent({
    this.definitions = const [],
    this.formulas = const [],
    this.theorems = const [],
    this.examples = const [],
  });

  final List<ContentBlock> definitions;
  final List<ContentBlock> formulas;
  final List<ContentBlock> theorems;
  final List<ContentBlock> examples;

  bool get isEmpty =>
      definitions.isEmpty && formulas.isEmpty && theorems.isEmpty && examples.isEmpty;

  factory TopicContent.fromJson(Map<String, dynamic> json) {
    List<ContentBlock> list(String key) => json[key] == null
        ? const []
        : Json.mapList(json[key], ContentBlock.fromJson);
    return TopicContent(
      definitions: list('definitions'),
      formulas: list('formulas'),
      theorems: list('theorems'),
      examples: list('examples'),
    );
  }
}
