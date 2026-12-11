import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/assistant_models.dart';
import '../../auth/providers/auth_controller.dart';

/// Current curriculum context (subject / topic) attached to every question.
class AssistantContextNotifier extends Notifier<AssistantContext> {
  @override
  AssistantContext build() {
    ref.watch(sessionScopeProvider);
    return const AssistantContext();
  }

  void setContext(AssistantContext context) => state = context;

  void clear() => state = const AssistantContext();
}

final assistantContextProvider =
    NotifierProvider<AssistantContextNotifier, AssistantContext>(
        AssistantContextNotifier.new);

/// Selected interaction mode. Hint is the default, in line with the report's
/// "hints before answers" guardrail.
final assistantModeProvider =
    StateProvider<AssistantMode>((ref) => AssistantMode.hint);

/// Whether a real AI backend is connected.
final assistantAvailableProvider = Provider<bool>(
  (ref) => ref.watch(aiAssistantServiceProvider).isAvailable,
);

/// The in-memory conversation for this session.
class AssistantChatController extends Notifier<List<ChatMessage>> {
  String? _conversationId;
  int _counter = 0;

  @override
  List<ChatMessage> build() {
    ref.watch(sessionScopeProvider);
    _conversationId = null;
    return const [];
  }

  bool get isBusy =>
      state.any((m) => m.status == ChatMessageStatus.sending);

  String _nextId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_counter++}';

  /// Sends a question with the current mode and context.
  Future<void> send(String text, {AssistantMode? modeOverride}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || isBusy) return;

    final AssistantMode mode =
        modeOverride ?? ref.read(assistantModeProvider);
    final context = ref.read(assistantContextProvider);

    final question = ChatMessage(
      id: _nextId(),
      role: ChatRole.student,
      text: trimmed,
      mode: mode,
      createdAt: DateTime.now(),
    );
    final pending = ChatMessage(
      id: _nextId(),
      role: ChatRole.assistant,
      text: '',
      mode: mode,
      createdAt: DateTime.now(),
      status: ChatMessageStatus.sending,
    );
    state = [...state, question, pending];

    await _request(
      pendingId: pending.id,
      request: AssistantRequest(
        message: trimmed,
        mode: mode,
        context: context,
        conversationId: _conversationId,
      ),
    );
  }

  /// Retries a failed assistant reply using the student message before it.
  Future<void> retry(String assistantMessageId) async {
    final index = state.indexWhere((m) => m.id == assistantMessageId);
    if (index <= 0 || isBusy) return;
    final question = state[index - 1];
    if (!question.isStudent) return;

    final failed = state[index];
    state = [
      for (final m in state)
        if (m.id == assistantMessageId)
          ChatMessage(
            id: failed.id,
            role: ChatRole.assistant,
            text: '',
            mode: failed.mode,
            createdAt: DateTime.now(),
            status: ChatMessageStatus.sending,
          )
        else
          m,
    ];

    await _request(
      pendingId: assistantMessageId,
      request: AssistantRequest(
        message: question.text,
        mode: question.mode ?? ref.read(assistantModeProvider),
        context: ref.read(assistantContextProvider),
        conversationId: _conversationId,
      ),
    );
  }

  Future<void> _request({
    required String pendingId,
    required AssistantRequest request,
  }) async {
    try {
      final reply = await ref.read(aiAssistantServiceProvider).ask(request);
      _conversationId = reply.conversationId ?? _conversationId;
      _replace(pendingId,
          (m) => m.copyWith(status: ChatMessageStatus.delivered, reply: reply));
    } catch (error) {
      final appError = asAppException(error);
      _replace(
        pendingId,
        (m) => m.copyWith(
          status: ChatMessageStatus.failed,
          errorTitle: appError.title,
          errorMessage: appError.message,
        ),
      );
    }
  }

  void _replace(String id, ChatMessage Function(ChatMessage) update) {
    state = [for (final m in state) m.id == id ? update(m) : m];
  }

  void clear() {
    _conversationId = null;
    state = const [];
  }
}

final assistantChatProvider =
    NotifierProvider<AssistantChatController, List<ChatMessage>>(
        AssistantChatController.new);
