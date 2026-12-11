import '../../core/utils/json_parsing.dart';

/// Interaction modes from the Phase-I report (Section 3.4 B, D, F).
enum AssistantMode {
  hint('Hint', 'One nudge at a time, so you do the reasoning.'),
  stepByStep('Step-by-step', 'Ordered steps, each with the rule applied.'),
  concept('Concept', 'Definitions, intuition and an example.');

  const AssistantMode(this.label, this.description);

  final String label;
  final String description;

  /// Wire value for the (future) backend request.
  String get apiValue => switch (this) {
        AssistantMode.hint => 'hint',
        AssistantMode.stepByStep => 'step_by_step',
        AssistantMode.concept => 'concept',
      };
}

/// The curriculum context sent with every question (report Section 3.3).
class AssistantContext {
  const AssistantContext({
    this.subjectId,
    this.subjectName,
    this.topicId,
    this.topicName,
  });

  final int? subjectId;
  final String? subjectName;
  final int? topicId;
  final String? topicName;

  bool get isEmpty => subjectId == null && topicId == null;

  String get label {
    if (topicName != null && subjectName != null) return '$subjectName · $topicName';
    return topicName ?? subjectName ?? 'General';
  }
}

/// One step of a structured solution.
class SolutionStep {
  const SolutionStep({
    required this.explanation,
    this.title,
    this.rule,
    this.expression,
  });

  /// Short label, e.g. "Apply the first shifting theorem".
  final String? title;

  /// Formula, rule or theorem applied, as LaTeX or text with $...$.
  final String? rule;

  /// The working for this step, as LaTeX.
  final String? expression;

  /// Why this step is taken. May contain inline $...$ maths.
  final String explanation;

  factory SolutionStep.fromJson(Map<String, dynamic> json) => SolutionStep(
        title: Json.stringOrNull(json, 'title'),
        rule: Json.stringOrNull(json, 'rule'),
        expression: Json.stringOrNull(json, 'expression'),
        explanation: Json.stringOrNull(json, 'explanation') ?? '',
      );
}

/// The five-part solution structure required by the report:
/// problem statement, steps, rule per step, explanation per step, final answer.
class StructuredSolution {
  const StructuredSolution({
    required this.problemStatement,
    required this.steps,
    this.finalAnswer,
  });

  final String problemStatement;
  final List<SolutionStep> steps;

  /// LaTeX. In hint mode the backend may omit it until all steps are revealed.
  final String? finalAnswer;

  factory StructuredSolution.fromJson(Map<String, dynamic> json) =>
      StructuredSolution(
        problemStatement: Json.stringOrNull(json, 'problem_statement') ?? '',
        steps: json['steps'] == null
            ? const []
            : Json.mapList(json['steps'], SolutionStep.fromJson),
        finalAnswer: Json.stringOrNull(json, 'final_answer'),
      );
}

/// A request to the AI assistant.
class AssistantRequest {
  const AssistantRequest({
    required this.message,
    required this.mode,
    required this.context,
    this.conversationId,
  });

  final String message;
  final AssistantMode mode;
  final AssistantContext context;

  /// Lets the backend link follow-ups to earlier turns (report 3.4 E).
  final String? conversationId;

  /// PROPOSED wire format - see docs/BACKEND_INTEGRATION.md. Not yet
  /// implemented by the backend.
  Map<String, dynamic> toJson() => {
        'message': message,
        'mode': mode.apiValue,
        if (context.subjectId != null) 'subject_id': context.subjectId,
        if (context.topicId != null) 'topic_id': context.topicId,
        if (conversationId != null) 'conversation_id': conversationId,
      };
}

/// A reply from the AI assistant.
class AssistantReply {
  const AssistantReply({
    required this.text,
    this.solution,
    this.followUps = const [],
    this.conversationId,
    this.verified,
  });

  /// Explanation text; inline maths as $...$, display maths as $$...$$.
  final String text;
  final StructuredSolution? solution;
  final List<String> followUps;
  final String? conversationId;

  /// Whether the symbolic engine verified the result (report 3.1, "verify
  /// before display"). Null when the backend doesn't say.
  final bool? verified;

  /// PROPOSED wire format - see docs/BACKEND_INTEGRATION.md.
  factory AssistantReply.fromJson(Map<String, dynamic> json) => AssistantReply(
        text: Json.stringOrNull(json, 'text') ?? '',
        solution: json['solution'] is Map
            ? StructuredSolution.fromJson(Json.asMap(json['solution']))
            : null,
        followUps: json['follow_ups'] is List
            ? (json['follow_ups'] as List).map((e) => e.toString()).toList()
            : const [],
        conversationId: Json.stringOrNull(json, 'conversation_id'),
        verified: json['verified'] is bool ? json['verified'] as bool : null,
      );
}

enum ChatRole { student, assistant }

enum ChatMessageStatus { sending, delivered, failed }

/// A message in the assistant conversation (kept in memory for the session).
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
    this.mode,
    this.status = ChatMessageStatus.delivered,
    this.reply,
    this.errorTitle,
    this.errorMessage,
  });

  final String id;
  final ChatRole role;
  final String text;
  final DateTime createdAt;
  final AssistantMode? mode;
  final ChatMessageStatus status;
  final AssistantReply? reply;
  final String? errorTitle;
  final String? errorMessage;

  bool get isStudent => role == ChatRole.student;

  ChatMessage copyWith({
    ChatMessageStatus? status,
    AssistantReply? reply,
    String? errorTitle,
    String? errorMessage,
  }) =>
      ChatMessage(
        id: id,
        role: role,
        text: text,
        createdAt: createdAt,
        mode: mode,
        status: status ?? this.status,
        reply: reply ?? this.reply,
        errorTitle: errorTitle ?? this.errorTitle,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}
