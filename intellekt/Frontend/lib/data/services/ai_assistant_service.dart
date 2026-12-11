import '../../core/errors/app_exception.dart';
import '../models/assistant_models.dart';

/// Integration boundary for the AI Mathematics Assistant.
///
/// The Phase-I report describes an LLM + SymPy pipeline (Sections 3.2-3.3),
/// but IntelleKt_backend_V1.ipynb exposes no AI route. The whole chat UI is
/// built against this interface; when the backend team adds an endpoint,
/// implement [AiAssistantService] (e.g. `RemoteAiAssistantService` using
/// `ApiClient.post`) and change the provider in `app/providers.dart`.
abstract interface class AiAssistantService {
  /// Whether a real backend is connected. The UI shows an "awaiting backend
  /// integration" banner when false.
  bool get isAvailable;

  Future<AssistantReply> ask(AssistantRequest request);
}

/// Default implementation until the backend exposes an AI endpoint.
///
/// It never fabricates an answer: every call fails with
/// [FeatureNotAvailableException], which the chat renders as a clear notice.
class PendingAiAssistantService implements AiAssistantService {
  const PendingAiAssistantService();

  @override
  bool get isAvailable => false;

  @override
  Future<AssistantReply> ask(AssistantRequest request) async {
    throw const FeatureNotAvailableException(
      'AI Assistant',
      'The IntelleKt backend does not have an AI endpoint yet, so this '
          'question could not be answered. Your question and its context '
          'are ready to send as soon as the endpoint is connected.',
    );
  }
}
